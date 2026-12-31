// tools/editors/vscode/extension.js
// Semantic tokens for Ridgun (FR-TOOL-004, ADR-0023): the scanner of ridgun-scan.js tells a
// function, an operator and a variable apart; the TextMate grammar colours the rest.
// This file calls the VS Code API and is not run by any test of the repository (VS Code is not
// installed where it was written); ridgun-scan.js and ridgun-resolve.js are.
// @implements FR-TOOL-004
'use strict';
const vscode = require('vscode');
const fs = require('fs');
const path = require('path');
const cp = require('child_process');
const { scan } = require('./ridgun-scan.js');
const { resolveExtras } = require('./ridgun-resolve.js');

const TYPES = ['function', 'operator', 'variable', 'type', 'typeParameter', 'enumMember', 'namespace'];
const MODS = ['declaration', 'defaultLibrary'];
const legend = new vscode.SemanticTokensLegend(TYPES, MODS);

// class of the scanner -> [type, modifiers]
const MAP = {
  'function-def': ['function', ['declaration']],
  function: ['function', []],
  'operator-def': ['operator', ['declaration']],
  operator: ['operator', []],
  opword: ['operator', []],
  opsym: ['operator', []],
  builtin: ['function', ['defaultLibrary']],
  variable: ['variable', []],
  type: ['type', []],
  typevar: ['typeParameter', []],
  constructor: ['enumMember', []],
  module: ['namespace', []],
};

let preludeText = null;
function prelude() {
  if (preludeText !== null) return preludeText;
  const cmd = vscode.workspace.getConfiguration('ridgun').get('compilerPath') || 'ridgunc';
  try {
    preludeText = cp.execFileSync(cmd, ['prelude'], { encoding: 'utf8', timeout: 10000, maxBuffer: 16 << 20 });
  } catch (e) {
    preludeText = '';
  }
  return preludeText;
}

function projectRoot(dir) {
  for (let d = dir; ; d = path.dirname(d)) {
    if (fs.existsSync(path.join(d, 'build.ridgun')) || fs.existsSync(path.join(d, '.git'))) return d;
    if (path.dirname(d) === d) return dir;
  }
}

const io = {
  prelude,
  readFile(f) { try { return fs.readFileSync(f, 'utf8'); } catch (e) { return null; } },
};

const provider = {
  provideDocumentSemanticTokens(document) {
    const text = document.getText();
    const dir = document.isUntitled ? process.cwd() : path.dirname(document.uri.fsPath);
    const extras = resolveExtras(text, dir, projectRoot(dir), io);
    const builder = new vscode.SemanticTokensBuilder(legend);
    for (const t of scan(text, extras)) {
      const m = MAP[t.cls];
      if (!m) continue;
      let bits = 0;
      for (const mod of m[1]) bits |= 1 << MODS.indexOf(mod);
      builder.push(t.line, t.col, t.len, TYPES.indexOf(m[0]), bits);
    }
    return builder.build();
  },
};

function activate(context) {
  context.subscriptions.push(
    vscode.languages.registerDocumentSemanticTokensProvider({ language: 'ridgun' }, provider, legend));
}
function deactivate() {}
module.exports = { activate, deactivate, MAP, TYPES };
