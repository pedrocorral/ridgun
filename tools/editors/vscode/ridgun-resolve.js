// tools/editors/vscode/ridgun-resolve.js
// The files whose signatures a Ridgun file can use: the files it imports and the prelude.
// Same places as ridgun--find-module of tools/editors/emacs/ridgun-mode.el. No dependency on VS Code or
// node: `io` gives readFile(path) -> text | null, and prelude() -> text.
// @implements FR-TOOL-004
(function (root) {
  'use strict';

  function importNames(text) {
    const names = [];
    const re = /^import[ \t]+([A-Za-z_][A-Za-z0-9_]*)/gm;
    let m;
    while ((m = re.exec(text))) names.push(m[1]);
    return names;
  }

  // dir: the folder of the file; projectRoot: the folder with build.ridgun (or .git), or dir
  function moduleCandidates(name, dir, projectRoot) {
    return [
      `${dir}/${name}.ridgun`,
      `${projectRoot}/src/main/ridgun/lib/${name}.ridgun`,
      `${projectRoot}/src/main/ridgun/${name}.ridgun`,
      `${projectRoot}/lib/${name}.ridgun`,
      `${projectRoot}/src/${name}.ridgun`,
      `${projectRoot}/.stable/deps/${name}.ridgunlib`,
    ];
  }

  function resolveExtras(text, dir, projectRoot, io) {
    const extras = [io.prelude() || ''];
    for (const name of importNames(text)) {
      for (const f of moduleCandidates(name, dir, projectRoot)) {
        const src = io.readFile(f);
        if (src !== null && src !== undefined) { extras.push(src); break; }
      }
    }
    return extras;
  }

  const api = { importNames, moduleCandidates, resolveExtras };
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  else root.RidgunResolve = api;
})(typeof globalThis !== 'undefined' ? globalThis : this);
