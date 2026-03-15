# ESP32 CareSense Fix And Flash Skill

Reusable skill repository for repairing CareSense ESP32-S3 runtime firmware bugs, rebuilding the firmware with Docker on Windows, flashing boards safely, and validating the result over serial.

## What this repo assumes

- Windows host with PowerShell
- Docker Desktop available
- Python available with `esptool` and `pyserial`
- A local CareSense checkout, usually `D:/BaiduNetdiskDownload/Git/CareSense`

## What the wrappers protect against

- Rebuilding with `idf.py build` instead of `idf.py set-target ... build`, which can reset `sdkconfig`
- Flashing a repaired app image without overwriting the board's NVS provisioning at `0x9000`
- Forgetting to verify that the flashed board still reports the expected `node_id`, `tdm_slot_index`, and UDP target

## Quick start

Print the Docker build command:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-firmware.ps1 `
  -CareSenseRoot D:\BaiduNetdiskDownload\Git\CareSense `
  -DryRun
```

Print the full flash command for one board:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\flash-fixed-node.ps1 `
  -CareSenseRoot D:\BaiduNetdiskDownload\Git\CareSense `
  -Port COM8 `
  -DryRun
```

Verify a flashed board on serial:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\verify-node-log.ps1 `
  -Port COM8 `
  -ExpectedNodeId 3 `
  -ExpectedTdmSlot 2 `
  -ExpectedTargetIp 10.136.82.209 `
  -ExpectedTargetPort 5005 `
  -Execute
```

## Validation

```powershell
node --test tests/fix-and-flash.node.test.cjs
python C:\Users\black\.codex\skills\.system\skill-creator\scripts\quick_validate.py .
```
