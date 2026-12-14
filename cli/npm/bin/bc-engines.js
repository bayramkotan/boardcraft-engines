#!/usr/bin/env node
// npm install -g bc-engines: the package carries the bc-engines program
// of each platform (built by the release workflow); this starts the one
// of this computer with the same arguments.
'use strict';
const { spawnSync } = require('child_process');
const path = require('path');
const fs = require('fs');

const names = {
  'linux-x64': 'bc-engines-linux-x64',
  'win32-x64': 'bc-engines-windows-x64.exe',
  'darwin-arm64': 'bc-engines-macos-arm64',
};
const key = `${process.platform}-${process.arch}`;
const exe = names[key] && path.join(__dirname, names[key]);
if (!exe || !fs.existsSync(exe)) {
  console.error(`bc-engines: no build for ${key} (Windows x64, Linux x64, macOS Apple silicon)`);
  process.exit(1);
}
if (process.platform !== 'win32') {
  try { fs.chmodSync(exe, 0o755); } catch (_) {}
}
const r = spawnSync(exe, process.argv.slice(2), { stdio: 'inherit' });
if (r.error) {
  console.error(`bc-engines: ${r.error.message}`);
  process.exit(1);
}
process.exit(r.status === null ? 1 : r.status);
