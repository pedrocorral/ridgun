// tests/editors/scan.gjs.js — prints the classes the scanner of VS Code gives to a file.
// usage: gjs tests/editors/scan.gjs.js [--tokens] <prelude-file> <file>
//   the imports of the file are resolved as the extension does (ridgun-resolve.js)
//   default: the source with each classed token written `text{tag}` (readable, for review)
//   --tokens: one `line:col:len:class` row per token (the form Emacs prints too)
// aspect: result
const { GLib } = imports.gi;
const dir = GLib.path_get_dirname(imports.system.programInvocationName);
const read = (p) => { try { return new TextDecoder().decode(GLib.file_get_contents(p)[1]); } catch (e) { return null; } };
const root = GLib.path_get_dirname(GLib.path_get_dirname(dir));
(0, eval)(read(root + '/tools/editors/vscode/ridgun-scan.js'));
(0, eval)(read(root + '/tools/editors/vscode/ridgun-resolve.js'));
const args = ARGV.slice();
const rows = args[0] === '--tokens' ? (args.shift(), true) : false;
const [preludeFile, file] = args;
const text = read(file);
const fileDir = GLib.path_get_dirname(GLib.canonicalize_filename(file, null));
const extras = globalThis.RidgunResolve.resolveExtras(text, fileDir, root, { prelude: () => read(preludeFile), readFile: read });
const toks = globalThis.RidgunScan.scan(text, extras);
if (rows) {
  print(toks.map((t) => `${t.line + 1}:${t.col}:${t.len}:${t.cls}`).join('\n'));
} else {
  const TAG = { 'function-def': 'FD', function: 'F', 'operator-def': 'OD', operator: 'O', variable: 'v',
    type: 'T', constructor: 'C', typevar: 'TV', keyword: 'K', punct: 'P', opsym: 'S', opword: 'W',
    number: 'N', builtin: 'B', module: 'M', constant: 'K2' };
  const skip = new Set(['comment', 'string', 'marker']);
  text.split('\n').forEach((line, ln) => {
    let out = '', pos = 0;
    for (const t of toks.filter((x) => x.line === ln)) {
      if (skip.has(t.cls) || t.cls === 'escape' || t.cls === 'interp' || !TAG[t.cls]) continue;
      out += line.slice(pos, t.col + t.len) + '{' + TAG[t.cls] + '}';
      pos = t.col + t.len;
    }
    print(out + line.slice(pos));
  });
}
