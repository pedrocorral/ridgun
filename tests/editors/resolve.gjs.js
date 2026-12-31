// tests/editors/resolve.gjs.js — resolver of the imports (tools/editors/vscode/ridgun-resolve.js) with the real files.
// usage: gjs tests/editors/resolve.gjs.js <file>   prints the number of extra sources and their first lines
// aspect: result, context
const { GLib } = imports.gi;
const read = (p) => { try { return new TextDecoder().decode(GLib.file_get_contents(p)[1]); } catch (e) { return null; } };
const dir = GLib.path_get_dirname(imports.system.programInvocationName);
const root = GLib.path_get_dirname(GLib.path_get_dirname(dir));
(0, eval)(read(root + '/tools/editors/vscode/ridgun-resolve.js'));
const f = ARGV[0];
const text = read(f);
const extras = globalThis.RidgunResolve.resolveExtras(text, GLib.path_get_dirname(f), root, { prelude: () => 'PRELUDE', readFile: read });
print(extras.map((e) => e.split('\n')[0].slice(0, 60)).join('\n'));
