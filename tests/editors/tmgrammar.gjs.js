// tests/editors/tmgrammar.gjs.js — the scopes the TextMate grammar of VS Code gives to a file.
// usage: gjs tests/editors/tmgrammar.gjs.js <file>   prints `line:col:len:scope`
// A small reader of the TextMate rules this grammar uses (match, begin/end, include, captures),
// with the regular expressions of JavaScript. It is not VS Code (which reads them with
// Oniguruma): it checks the grammar, not the editor.
// aspect: result
const { GLib } = imports.gi;
const read = (p) => new TextDecoder().decode(GLib.file_get_contents(p)[1]);
const dir = GLib.path_get_dirname(imports.system.programInvocationName);
const root = GLib.path_get_dirname(GLib.path_get_dirname(dir));
const g = JSON.parse(read(root + '/tools/editors/vscode/syntaxes/ridgun.tmLanguage.json'));
const re = (s) => new RegExp(s, 'dg');
const expand = (list) => list.flatMap((p) => p.include ? expand([g.repository[p.include.slice(1)]]) : [p]);
const stack = [];
read(ARGV[0]).split('\n').forEach((line, ln) => {
  let pos = 0;
  const emit = (a, b, scope) => { if (b > a && scope) print(`${ln + 1}:${a}:${b - a}:${scope}`); };
  const captures = (m, caps, whole) => {
    if (whole) emit(m.index, m.index + m[0].length, whole);
    for (const [k, v] of Object.entries(caps || {})) if (m.indices[k]) emit(...m.indices[k], v.name);
  };
  for (let guard = 0; guard < 2000; guard++) {
    const top = stack[stack.length - 1];
    let best = null;
    const consider = (rx, rule, end) => {
      rx.lastIndex = pos;
      const m = rx.exec(line);
      if (m && (!best || m.index < best.m.index)) best = { m, rule, end };
    };
    if (top) consider(re(top.end), top, true);
    for (const p of expand(top ? (top.patterns || []) : g.patterns)) consider(re(p.begin || p.match), p, false);
    const upto = best ? best.m.index : line.length;
    if (top) emit(pos, upto, top.name);
    if (!best) break;
    const { m, rule, end } = best;
    if (end) { captures(m, rule.endCaptures, null); stack.pop(); }
    else if (rule.begin) { captures(m, rule.beginCaptures, null); stack.push(rule); }
    else captures(m, rule.captures, rule.name);
    const next = m.index + m[0].length;
    if (next === pos && !end && !rule.begin) break;
    if (next === pos && end && next >= line.length) { if (!stack.length) break; }
    pos = next;
  }
});
