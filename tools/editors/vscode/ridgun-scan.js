// tools/editors/vscode/ridgun-scan.js
// The scanner of FR-TOOL-004 / ADR-0023: gives a class to every token of a Ridgun source.
// No dependency on VS Code: it is loaded by the extension and by tests/editors (gjs).
// The same rule is written in Emacs Lisp in tools/editors/emacs/ridgun-mode.el; the test
// tests/editors/run-editors.sh compares the two.
// @implements FR-TOOL-004
(function (root) {
  'use strict';

  // Classes: comment marker string escape interp number keyword type constructor typevar
  // constant opsym opword punct function function-def operator operator-def builtin
  // variable module

  const DECL = new Set(['fn', 'op', 'arch', 'idem', 'module', 'agent', 'hardware', 'global',
    'type', 'opaque', 'expand', 'import']);
  const SIG_DECL = new Set(['fn', 'op', 'arch', 'idem']);
  const KEYWORDS = new Set(['fn', 'op', 'arch', 'idem', 'module', 'agent', 'hardware', 'global',
    'context', 'shared', 'atomic', 'type', 'opaque', 'expand', 'import', 'as', 'with', 'do',
    'otherwise', 'mut', 'where', 'sink', 'region', 'limit']);
  const OPWORDS = new Set(['and', 'or', 'xor', 'not', 'shl', 'shr', 'rotl', 'rotr']);
  const PRIMS = new Set(['Int', 'Real', 'Bool', 'String', 'Char', 'Unit', 'Tensor',
    'Agent', 'Reply', 'Seq', 'U8', 'U16', 'U32', 'U64', 'I8', 'I16', 'I32', 'I64', 'USize', 'Maybe',
    'SysOs', 'SysArch']);
  // The names the compiler gives without a signature in a file (the rows of `builtin fn rows` in
  // src/main/ridgun/lib/common/builtins.ridgun, `_` is a space) and the words the parser reads as syntax.
  const BUILTINS = ('block_as_list block_made file_put group_pick group_pick_two asked_word free_word may_wait map_in_place part_end part_first part_taken range_ended range_offered rest_given_back told page_opened pages_spanned place_written start ask pra_crossed region_part_at region_part_written_at region_places region_read_at region_stacked region_tensor region_written_at reply_closed reply_made reply_put reply_taken pra_close pra_fault pra_queue_made pra_queue_put pra_queue_taken pra_queue_tried tensor_from_list tensor_to_list thread_here cli_args stop agent_alive agent_dropped agent_flush ' +
    'agent_state send_to ask_to receive_from ' +
    'try_receive_from receive_from_timeout str_len list_len list_nth_or list_last_or list_drop sort_by_ints sort_by_texts ' +
    'str_char_at str_slice char_from_code str_concat int_to_str str_to_int int_to_real real_to_bits ' +
    'real_from_bits real_to_int real_round real_floor tensor_sum tensor_bytes tensor_put_le16 ' +
    'tensor_put_le32 tensor_put_le64 tensor_put_be16 tensor_put_be32 tensor_put_be64 tensor_get_le16 ' +
    'tensor_get_le32 tensor_get_le64 tensor_get_be16 tensor_get_be32 tensor_get_be64 ' +
    'tensor_u16_from_bytes tensor_u32_from_bytes tensor_interleave tensor_min tensor_max real_ceil ' +
    'str_starts_with str_contains read_file load_rg_source read_bytes write_bytes write_file ' +
    'shell_exec map seq_map par_map filter seq_filter par_filter fold list_dir file_lstat sys_os ' +
    'sys_arch sys_mkdir sys_chmod sys_exec sys_chdir sys_getcwd sys_getenv sys_hasenv sys_setenv sys_exit ' +
    'sys_getuid sys_getgid sys_getpid sys_time_ms sys_time_ns sys_wall_time_ms crc32_range ' +
    'siphash13_range siphash13_range_low tensor_from_str tensor_u8_from_list tensor_to_str ' +
    'sys_read_into sys_write_from sys_deadline_ms sys_remaining_ms sys_sleep_ms sys_open_mode ' +
    'sys_open sys_close sys_read_fd sys_write_fd sys_poll sys_terminate sys_kill sys_call sys_pipe ' +
    'sys_waitpid sys_username sys_user_groups sys_lookup_uid_gid sys_setresgid sys_setgroups ' +
    'sys_setresuid sys_execve remove_file remove_dir rename_path net_connect net_listen net_accept ' +
    'net_send net_recv_into net_recv net_shutdown net_option net_local_port net_peer_ip net_resolve ' +
    'sys_read_pass cmm_live_blocks cmm_cond_spared cmm_cond_freed cmm_same_ptr ' +
    'cpu_aesd cpu_aesdec cpu_aesdeclast cpu_aese cpu_aesenc cpu_aesenclast cpu_aesimc ' +
    'cpu_aesmc cpu_pclmulqdq cpu_pmull cpu_sha256h cpu_sha256h2 cpu_sha256msg1 cpu_sha256msg2 ' +
    'cpu_sha256rnds2 cpu_sha256su0 cpu_sha256su1 group_as_u16 group_as_u32 group_as_u64 ' +
    'group_as_u8 group_u16 group_u32 group_u64 group_u8 clmul clmulhi mulhi ' +
    // syntax of the parser: statements and agents
    'echo out send to receive try_receive agent_of').split(' ');

  const SYM3 = ['||.', '...'];
  const SYM2 = ['=>', '->', '::', '==', '!=', '<=', '>=', '||', '|.'];
  const SYM1 = '=|+-*/%@^<>:';

  // ---- lexer: one array of tokens per line ------------------------------------------
  // token: {col, len, kind, text, cls?, sid?}
  // kind: word wild up num sym open close comma str comment qual
  function lex(text) {
    const lines = text.split('\n');
    const out = [];
    let inStr = null;   // '"' or "'" while a string goes on in the next line
    let sid = 0;
    for (const raw of lines) {
      const toks = [];
      let i = 0;
      const n = raw.length;
      const push = (col, len, kind, extra) => {
        const t = { col, len, kind, text: raw.substr(col, len) };
        if (extra) Object.assign(t, extra);
        toks.push(t);
        return t;
      };
      // The `}` that ends the code a `{` at k opens in a text, as the compiler reads it: braces inside
      // it nest, and a text inside it (with code of its own) or a text in single quotes is passed
      // whole; -1 when the line ends first.
      const codeEnd = (k) => {
        let depth = 0;
        while (k < n) {
          const c = raw[k];
          if (c === '{') depth++;
          else if (c === '}') { depth--; if (depth === 0) return k; }
          else if (c === '"') { k = textEnd(k + 1); if (k < 0) return -1; }
          else if (c === "'") { k = raw.indexOf("'", k + 1); if (k < 0) return -1; }
          k++;
        }
        return -1;
      };
      // The `"` that closes a text whose body starts at k; -1 when the line ends first.
      const textEnd = (k) => {
        while (k < n) {
          const c = raw[k];
          if (c === '\\') { k += 2; continue; }
          if (raw.startsWith('{{', k) || raw.startsWith('}}', k)) { k += 2; continue; }
          if (c === '{') { const e = codeEnd(k); if (e < 0) return -1; k = e + 1; continue; }
          if (c === '"') return k;
          k++;
        }
        return -1;
      };
      const strBody = (q) => {
        // from i, inside a string of quote q; stops after the closing quote or at the line end
        let start = i;
        const flush = () => { if (i > start) push(start, i - start, 'str', { cls: 'string', sid }); };
        while (i < n) {
          const c = raw[i];
          if (q === '"' && c === '\\' && i + 1 < n) { flush(); push(i, 2, 'str', { cls: 'escape', sid }); i += 2; start = i; continue; }
          if (q === '"' && (raw.startsWith('{{', i) || raw.startsWith('}}', i))) { flush(); push(i, 2, 'str', { cls: 'escape', sid }); i += 2; start = i; continue; }
          if (q === '"' && c === '{') {
            const j = codeEnd(i);
            if (j > 0) { flush(); push(i, j - i + 1, 'str', { cls: 'interp', sid }); i = j + 1; start = i; continue; }
          }
          if (c === q) { i++; flush(); inStr = null; return; }
          i++;
        }
        flush();
      };
      if (inStr) strBody(inStr);
      while (i < n) {
        const c = raw[i];
        if (c === ' ' || c === '\t' || c === '\r') { i++; continue; }
        if (c === '-' && raw[i + 1] === '-') { push(i, n - i, 'comment', { cls: 'comment' }); i = n; break; }
        if (c === '"' || c === "'") { sid++; inStr = c; push(i, 1, 'str', { cls: 'string', sid }); i++; strBody(c); continue; }
        const m = /^(0x[0-9A-Fa-f_]+|[0-9][0-9_]*(?:\.[0-9]+)?(?:KB|MB|GB|ms|min|s)?(?![A-Za-z0-9]))/.exec(raw.slice(i));
        if (m && /[0-9]/.test(c)) { push(i, m[0].length, 'num', { cls: 'number' }); i += m[0].length; continue; }
        if (/[A-Za-z_]/.test(c)) {
          let j = i + 1;
          while (j < n && /[A-Za-z0-9_]/.test(raw[j])) j++;
          // a qualified name `mod.name`: the dot joins a word to a letter that follows
          if (raw[j] === '.' && /[A-Za-z_]/.test(raw[j + 1] || '')) {
            push(i, j - i, 'qual'); i = j + 1; continue;
          }
          const w = raw.slice(i, j);
          push(i, j - i, w === '_' ? 'wild' : (/[A-Z]/.test(c) ? 'up' : 'word'));
          i = j; continue;
        }
        let s = null;
        for (const k of SYM3) if (raw.startsWith(k, i)) { s = k; break; }
        if (!s) for (const k of SYM2) if (raw.startsWith(k, i)) { s = k; break; }
        if (s) { push(i, s.length, 'sym'); i += s.length; continue; }
        if (SYM1.includes(c)) { push(i, 1, 'sym'); i++; continue; }
        if (c === '(' || c === '[' || c === '{') { push(i, 1, 'open'); i++; continue; }
        if (c === ')' || c === ']' || c === '}') { push(i, 1, 'close'); i++; continue; }
        if (c === ',') { push(i, 1, 'comma'); i++; continue; }
        i++; // a character of no class
      }
      out.push(toks);
    }
    return out;
  }

  // the comment marker `@implements FR-X-001` inside a comment
  function markComments(lines) {
    for (const toks of lines) {
      const extra = [];
      for (const t of toks) {
        if (t.kind !== 'comment') continue;
        const re = /@(implements|tests|mitigates)\s+[A-Z]+-[A-Z0-9-]+/g;
        let m;
        while ((m = re.exec(t.text))) extra.push({ col: t.col + m.index, len: m[0].length, kind: 'comment', text: m[0], cls: 'marker' });
      }
      for (const e of extra) toks.push(e);
    }
  }

  // ---- atoms: a list of tokens grouped as the left side of a clause reads them ------
  function groupAtoms(toks) {
    const atoms = [];
    let i = 0;
    while (i < toks.length) {
      const t = toks[i];
      if (t.kind === 'open') {
        let d = 0, j = i;
        for (; j < toks.length; j++) {
          if (toks[j].kind === 'open') d++;
          else if (toks[j].kind === 'close' && --d === 0) break;
        }
        atoms.push({ kind: 'slot', toks: toks.slice(i, j + 1) });
        i = j + 1;
      } else if (t.kind === 'str') {
        let j = i;
        while (j < toks.length && toks[j].kind === 'str' && toks[j].sid === t.sid) j++;
        atoms.push({ kind: 'slot', toks: toks.slice(i, j) });
        i = j;
      } else if (t.kind === 'up' && toks[i + 1] && toks[i + 1].kind === 'sym' && toks[i + 1].text === '...') {
        atoms.push({ kind: 'slot', toks: [t, toks[i + 1]] }); i += 2;
      } else if (t.kind === 'word') {
        atoms.push({ kind: 'word', text: t.text, toks: [t] }); i++;
      } else if (t.kind === 'sym' && t.text !== '=>' && t.text !== '->') {
        atoms.push({ kind: 'sym', text: t.text, toks: [t] }); i++;
      } else {
        atoms.push({ kind: 'slot', toks: [t] }); i++;
      }
    }
    return atoms;
  }

  // ---- the name table ---------------------------------------------------------------
  class Table {
    constructor() {
      this.byKey = new Map();     // `len|idx|text` -> [entry]   (for the clause left side)
      this.runs = new Map();      // first word -> [{words, cls}] (for a use), longest first
      this.types = new Set(PRIMS);
      this.modules = new Set();
      for (const b of BUILTINS) this.addEntry({ items: b.split('_').map((w) => ({ w })), kind: 'builtin' });
      this.addEntry({ items: [{ w: 'receive' }, { w: 'from' }], kind: 'builtin' });
      this.addEntry({ items: [{ w: 'try' }, { w: 'receive' }, { w: 'from' }], kind: 'builtin' });
    }
    addEntry(e) {
      const items = e.items;
      let idx = items.findIndex((x) => !x.slot);
      if (idx >= 0) {
        const key = items.length + '|' + idx + '|' + (items[idx].w || items[idx].s);
        if (!this.byKey.has(key)) this.byKey.set(key, []);
        this.byKey.get(key).push(e);
      }
      // runs of words, for a use
      let run = [];
      const cls = e.kind === 'op' ? 'operator' : (e.kind === 'builtin' ? 'builtin' : 'function');
      const flush = () => {
        if (run.length) {
          const l = this.runs.get(run[0]) || [];
          const same = l.find((r) => r.words.join(' ') === run.join(' '));
          if (!same) l.push({ words: run.slice(), cls });
          else if (same.cls === 'builtin') same.cls = cls;   // a declared name wins over a builtin
          this.runs.set(run[0], l);
        }
        run = [];
      };
      for (const x of items) { if (x.w !== undefined) run.push(x.w); else flush(); }
      flush();
    }
    finish() { for (const l of this.runs.values()) l.sort((a, b) => b.words.length - a.words.length); }
    // the name of a clause: the entry with as many items as atoms, equal where fixed
    matchClause(atoms) {
      let best = null;
      for (let i = 0; i < atoms.length; i++) {
        const a = atoms[i];
        if (a.kind === 'slot') continue;
        const l = this.byKey.get(atoms.length + '|' + i + '|' + a.text);
        if (!l) continue;
        for (const e of l) {
          let ok = true, fixed = 0;
          for (let k = 0; k < e.items.length && ok; k++) {
            const it = e.items[k], at = atoms[k];
            if (it.slot) continue;
            fixed++;
            ok = (it.w !== undefined && at.kind === 'word' && at.text === it.w) ||
                 (it.s !== undefined && at.kind === 'sym' && at.text === it.s);
          }
          if (ok && (!best || fixed > best.fixed || (fixed === best.fixed && e.kind !== 'builtin' && best.e.kind === 'builtin'))) best = { e, fixed };
        }
      }
      return best && best.e;
    }
  }

  // the signature of a line: {items, kind, arrow} or null. `toks` are the tokens of the line.
  function readSignature(toks) {
    if (!toks.length || toks[0].col !== 0) return null;
    let from = 0, decl = null;
    const t0 = toks[0];
    if (t0.kind === 'word' && SIG_DECL.has(t0.text) && toks[1] && toks[1].text === '::') { decl = t0.text; from = 2; }
    else if (t0.kind === 'word' && DECL.has(t0.text)) return null;
    // the top-level => and the top-level = before it
    let d = 0, arrow = -1;
    for (let i = from; i < toks.length; i++) {
      const t = toks[i];
      if (t.kind === 'comment') break;
      if (t.kind === 'open') d++;
      else if (t.kind === 'close') d--;
      else if (d === 0 && t.kind === 'sym') {
        if (t.text === '=>') { arrow = i; break; }
        if (t.text === '=' || t.text === '|') return null;
      }
    }
    if (arrow < 0 || arrow === from && decl === null) return null;
    const atoms = groupAtoms(toks.slice(from, arrow));
    if (!atoms.length) return null;
    const items = atoms.map((a) => a.kind === 'word' ? { w: a.text } : a.kind === 'sym' ? { s: a.text } : { slot: true });
    if (decl === null && !atoms.some((a) => a.kind === 'word' || a.kind === 'sym')) return null;
    let kind;
    if (decl === 'op') kind = 'op';
    else if (decl) kind = 'fn';
    else {
      // prefixless: one run of words at the start, then only types, is a function
      let k = 0;
      while (k < items.length && items[k].w !== undefined) k++;
      const restSlots = items.slice(k).every((x) => x.slot);
      kind = k > 0 && restSlots ? 'fn' : 'op';
    }
    return { items, kind, arrow, from, atoms };
  }

  function collect(lines, table) {
    for (const toks of lines) {
      const t0 = toks[0];
      if (!t0 || t0.col !== 0) continue;
      if (t0.kind === 'word' && (t0.text === 'type' || t0.text === 'opaque' || t0.text === 'expand')) {
        const nm = toks.find((t, i) => i > 0 && t.kind === 'up');
        if (nm && !(t0.text === 'expand')) table.types.add(nm.text);
        continue;
      }
      if (t0.kind === 'word' && t0.text === 'import') {
        for (const t of toks.slice(1)) if (t.kind === 'word' || t.kind === 'up') table.modules.add(t.text);
        continue;
      }
      if (t0.kind === 'word' && t0.text === 'module') {
        for (const t of toks.slice(1)) if (t.kind === 'word' || t.kind === 'up') table.modules.add(t.text);
        continue;
      }
      const sig = readSignature(toks);
      if (sig) table.addEntry({ items: sig.items, kind: sig.kind });
    }
  }

  // ---- classification ---------------------------------------------------------------
  function upClass(t, table) {
    if (t.text === 'True' || t.text === 'False') return 'constant';
    if (t.text.length === 1) return 'typevar';
    return table.types.has(t.text) ? 'type' : 'constructor';
  }

  // the first top-level `=` of a line (not `==`, `=>`), index or -1
  function topEquals(toks, from) {
    let d = 0;
    for (let i = from; i < toks.length; i++) {
      const t = toks[i];
      if (t.kind === 'comment') break;
      if (t.kind === 'open') d++;
      else if (t.kind === 'close') d--;
      else if (d === 0 && t.kind === 'sym' && t.text === '=') return i;
    }
    return -1;
  }

  // classes of a stretch of code: runs of words are matched against the name table
  function classifyCode(toks, table, params) {
    // lambda parameters `(x y => ...)`: variables, for the rest of the clause
    const stack = [];
    for (let i = 0; i < toks.length; i++) {
      const t = toks[i];
      if (t.kind === 'open') stack.push(i);
      else if (t.kind === 'close') stack.pop();
      else if (t.kind === 'sym' && t.text === '=>' && stack.length) {
        for (let k = stack[stack.length - 1] + 1; k < i; k++) {
          if (toks[k].kind === 'word' && !toks[k].cls) { toks[k].cls = 'variable'; params.add(toks[k].text); }
        }
      }
    }
    let i = 0;
    while (i < toks.length) {
      const t = toks[i];
      if (t.cls) { i++; continue; }
      if (t.kind === 'word') {
        let j = i;
        const run = [];
        while (j < toks.length && toks[j].kind === 'word' && !toks[j].cls) { run.push(toks[j].text); j++; }
        let k = 0;
        while (k < run.length) {
          const cands = table.runs.get(run[k]);
          let hit = null;
          if (cands) {
            for (const c of cands) {
              if (k + c.words.length > run.length) continue;
              if (c.words.every((w, q) => run[k + q] === w)) { hit = c; break; }
            }
          }
          if (hit && hit.words.length === 1 && params.has(run[k])) hit = null;
          if (hit) {
            for (let q = 0; q < hit.words.length; q++) toks[i + k + q].cls = hit.cls;
            k += hit.words.length;
          } else {
            const w = run[k], tk = toks[i + k];
            tk.cls = OPWORDS.has(w) ? 'opword' : KEYWORDS.has(w) ? 'keyword' : 'variable';
            k++;
          }
        }
        i = j; continue;
      }
      if (t.kind === 'up') t.cls = upClass(t, table);
      else if (t.kind === 'qual') t.cls = table.modules.has(t.text) ? 'module' : 'variable';
      else if (t.kind === 'sym') {
        t.cls = ['=>', '->', '::', '=', '|', '||', '|.', '||.', '...'].includes(t.text) ? 'punct' : 'opsym';
      }
      i++;
    }
  }

  function setAll(toks, from, to, cls) { for (let i = from; i < to; i++) if (!toks[i].cls) toks[i].cls = cls; }

  function scan(text, extraSources) {
    const lines = lex(text);
    markComments(lines);
    const table = new Table();
    for (const src of extraSources || []) { const l = lex(src); collect(l, table); }
    collect(lines, table);
    table.finish();
    let params = new Set();
    let clauseMax = 7;       // the biggest indent of a clause line in the group
    for (const toks of lines) {
      const code = toks.filter((t) => t.kind !== 'comment');
      if (!code.length) continue;
      const t0 = code[0];
      // declarations at column 0
      if (t0.col === 0 && t0.kind === 'word' && DECL.has(t0.text)) {
        params = new Set();
        const sig = readSignature(code);
        if (SIG_DECL.has(t0.text)) clauseMax = 7;
        if (sig) {
          // the words of the name
          sig.atoms.forEach((a, i) => {
            if (a.kind === 'word') a.toks[0].cls = sig.kind === 'op' ? 'operator-def' : 'function-def';
            else if (a.kind === 'sym') a.toks[0].cls = 'operator-def';
          });
          code[0].cls = 'keyword';
          if (code[1] && code[1].text === '::') code[1].cls = 'punct';
          classifyCode(code, table, new Set());
          continue;
        }
        t0.cls = 'keyword';
        if (t0.text === 'import' || t0.text === 'module') {
          for (const t of code.slice(1)) {
            if (t.kind === 'word' && t.text !== 'as') t.cls = 'module';
            else if (t.kind === 'up') t.cls = 'module';
          }
        }
        if (t0.text === 'type' || t0.text === 'opaque' || t0.text === 'expand') {
          for (const t of code) if (t.kind === 'up' && !t.cls && t === code.find((x) => x.kind === 'up')) t.cls = 'type';
        }
        classifyCode(code, table, new Set());
        continue;
      }
      // a signature without fn ::
      const psig = readSignature(code);
      if (psig) {
        params = new Set();
        clauseMax = 1;
        psig.atoms.forEach((a) => {
          if (a.kind === 'word') a.toks[0].cls = psig.kind === 'op' ? 'operator-def' : 'function-def';
          else if (a.kind === 'sym') a.toks[0].cls = 'operator-def';
        });
        classifyCode(code, table, new Set());
        continue;
      }
      // guards and parallel branches: code, the = is a sign
      const first = code[0];
      const isGuard = first.kind === 'sym' && (first.text === '|' || first.text === '||' || first.text === '|.' || first.text === '||.');
      const eq = isGuard ? -1 : topEquals(code, 0);
      if (eq >= 0) {
        const lhs = code.slice(0, eq);
        const isClause = first.col <= clauseMax;
        const atoms = groupAtoms(lhs);
        const e = isClause ? table.matchClause(atoms) : null;
        if (isClause) params = new Set();
        if (e) {
          e.items.forEach((it, i) => {
            const a = atoms[i];
            if (!it.slot) a.toks[0].cls = e.kind === 'op' ? 'operator-def' : e.kind === 'builtin' ? 'builtin' : 'function-def';
          });
        }
        // what is left of the left side: variables of the clause or of the binding
        for (const tk of lhs) {
          if (tk.kind === 'word' && !tk.cls) { tk.cls = tk.text === 'mut' ? 'keyword' : 'variable'; if (tk.cls === 'variable') params.add(tk.text); }
        }
        classifyCode(lhs, table, new Set());
        classifyCode(code.slice(eq), table, params);
        continue;
      }
      classifyCode(code, table, params);
    }
    // flatten
    const res = [];
    lines.forEach((toks, line) => {
      for (const t of toks) {
        let cls = t.cls;
        if (!cls) continue;
        res.push({ line, col: t.col, len: t.len, cls });
      }
    });
    res.sort((a, b) => a.line - b.line || a.col - b.col);
    return res;
  }

  // the names of two words or more that the signatures of `sources` declare (for gedit)
  function names(sources) {
    const table = new Table();
    for (const src of sources) collect(lex(src), table);
    const res = [];
    for (const l of table.runs.values()) for (const r of l) if (r.cls !== 'builtin' && r.words.length > 1) res.push(r);
    return res;
  }

  const api = { scan, names, lex, BUILTINS };
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  else root.RidgunScan = api;
})(typeof globalThis !== 'undefined' ? globalThis : this);
