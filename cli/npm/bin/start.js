// Starts the program of this computer (bc-engine or bc-db) that the
// package carries, with the same arguments.
'use strict';
const { spawnSync } = require('child_process');
const path = require('path');
const fs = require('fs');

module.exports = function start(name) {
  const names = {
    'linux-x64': 'linux-x64',
    'win32-x64': 'windows-x64.exe',
    'darwin-arm64': 'macos-arm64',
    'darwin-x64': 'macos-x64',
    'linux-arm64': 'linux-arm64',
    'win32-arm64': 'windows-arm64.exe',
    'freebsd-x64': 'freebsd-x64',
  };
  const key = `${process.platform}-${process.arch}`;
  const exe = names[key] && path.join(__dirname, `${name}-${names[key]}`);
  if (!exe || !fs.existsSync(exe)) {
    console.error(`${name}: no build for ${key} (Windows, Linux and macOS on x64 and ARM, FreeBSD on x64)`);
    process.exit(1);
  }
  if (process.platform !== 'win32') {
    try { fs.chmodSync(exe, 0o755); } catch (_) {}
  }
  const r = spawnSync(exe, process.argv.slice(2), { stdio: 'inherit' });
  if (r.error) {
    console.error(`${name}: ${r.error.message}`);
    process.exit(1);
  }
  process.exit(r.status === null ? 1 : r.status);
};
