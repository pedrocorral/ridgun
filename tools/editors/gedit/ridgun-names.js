// tools/editors/gedit/ridgun-names.js — writes ridgun.lang with the names of the .ridgun files of folders.
// usage: gjs ridgun-names.js <ridgun.lang> <output> <folder>...
// GtkSourceView cannot read signatures, so the names of two words or more are written into the
// language file (FR-TOOL-004, ADR-0023). The names are read by the scanner of VS Code.
// @implements FR-TOOL-004
const { Gio, GLib } = imports.gi;
const here = GLib.path_get_dirname(imports.system.programInvocationName);
const read = (p) => new TextDecoder().decode(GLib.file_get_contents(p)[1]);
(0, eval)(read(here + '/../vscode/ridgun-scan.js'));

const [input, output, ...folders] = ARGV;
if (!folders.length) { printerr('usage: gjs ridgun-names.js <ridgun.lang> <output> <folder>...'); imports.system.exit(2); }

const sources = [];
function walk(dir) {
  const e = Gio.File.new_for_path(dir).enumerate_children('standard::name,standard::type', Gio.FileQueryInfoFlags.NOFOLLOW_SYMLINKS, null);
  let info;
  while ((info = e.next_file(null))) {
    const name = info.get_name(), p = `${dir}/${name}`;
    if (info.get_file_type() === Gio.FileType.DIRECTORY) { if (name !== '.git' && name !== 'target') walk(p); }
    else if (/\.(ridgun|ridgunlib)$/.test(name)) sources.push(read(p));
  }
}
folders.forEach(walk);

const names = globalThis.RidgunScan.names(sources);

// the alternatives of a list of word lists, with the words they share written once; the longest first
function trie(lists) {
  const node = () => ({ end: false, next: new Map() });
  const top = node();
  for (const words of lists) {
    let n = top;
    for (const w of words) { if (!n.next.has(w)) n.next.set(w, node()); n = n.next.get(w); }
    n.end = true;
  }
  const write = (n) => {
    const alt = [...n.next.keys()].sort().map((w) => {
      const c = n.next.get(w);
      if (!c.next.size) return w;
      const rest = `[ \\t]+${write(c)}`;
      return c.end ? `${w}(?:${rest})?` : `${w}${rest}`;
    });
    return alt.length === 1 ? alt[0] : `(?:${alt.join('|')})`;
  };
  return write(top);
}

const CHUNK = 250;     // one pattern of GtkSourceView has a limit of size
const contexts = [], refs = [];
for (const cls of ['function', 'operator']) {
  const list = names.filter((r) => r.cls === cls).map((r) => r.words).sort((a, b) => a.join(' ').localeCompare(b.join(' ')));
  // the names that start with one word stay in one pattern, so that the longest wins
  let chunk = [], n = 0;
  const flush = () => {
    if (!chunk.length) return;
    const id = `project-${cls}-${n++}`;
    contexts.push(`    <context id="${id}" style-ref="${cls === 'function' ? 'function' : 'operator-name'}">\n      <match>\\b${trie(chunk)}\\b</match>\n    </context>`);
    refs.push(`        <context ref="${id}"/>`);
    chunk = [];
  };
  list.forEach((w, i) => {
    chunk.push(w);
    if (chunk.length >= CHUNK && (!list[i + 1] || list[i + 1][0] !== w[0])) flush();
  });
  flush();
}

let lang = read(input);
const placeholder = /    <!-- NAMES:[\s\S]*?<context id="project-names">[\s\S]*?<\/context>\n/;
if (!placeholder.test(lang)) { printerr('no place for the names in ' + input); imports.system.exit(1); }
const block = contexts.length
  ? `${contexts.join('\n')}\n    <context id="project-names">\n      <include>\n${refs.join('\n')}\n      </include>\n    </context>\n`
  : null;
if (block) lang = lang.replace(placeholder, () => block);
GLib.file_set_contents(output, lang);
print(`${names.length} names of ${sources.length} files written to ${output}`);
