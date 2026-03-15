const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const skillRoot = 'D:\\BaiduNetdiskDownload\\Git\\esp32-caresense-fix-and-flash-skill';
const careSenseRoot = 'D:\\BaiduNetdiskDownload\\Git\\CareSense';

function runPowerShell(scriptName, args) {
  return spawnSync(
    'powershell',
    ['-ExecutionPolicy', 'Bypass', '-File', path.join(skillRoot, 'scripts', scriptName), ...args],
    { encoding: 'utf8' }
  );
}

function commandLine(stdout) {
  return stdout.trim().split(/\r?\n/).at(-1);
}

test('build-firmware dry-run uses docker idf.py build without set-target', () => {
  const result = runPowerShell('build-firmware.ps1', [
    '-CareSenseRoot', careSenseRoot,
    '-DryRun',
  ]);

  assert.equal(result.status, 0, result.stderr);
  const line = commandLine(result.stdout);
  assert.match(line, /docker run/);
  assert.match(line, /idf\.py build/);
  assert.doesNotMatch(line, /set-target/);
});

test('flash-fixed-node dry-run preserves NVS by not touching 0x9000', () => {
  const result = runPowerShell('flash-fixed-node.ps1', [
    '-CareSenseRoot', careSenseRoot,
    '-Port', 'COM8',
    '-DryRun',
  ]);

  assert.equal(result.status, 0, result.stderr);
  const line = commandLine(result.stdout);
  assert.match(line, /(?:python|py)(?:\.exe)? .*?-m esptool/);
  assert.match(line, /0x20000/);
  assert.doesNotMatch(line, /0x9000/);
});

test('verify-node-log dry-run prints expected runtime checks', () => {
  const result = runPowerShell('verify-node-log.ps1', [
    '-Port', 'COM8',
    '-ExpectedNodeId', '3',
    '-ExpectedTdmSlot', '2',
    '-ExpectedTargetIp', '10.136.82.209',
    '-ExpectedTargetPort', '5005',
    '-DryRun',
  ]);

  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /NVS override: node_id=/);
  assert.match(result.stdout, /CSI collection initialized \(node_id=/);
  assert.match(result.stdout, /UDP sender initialized:/);
});
