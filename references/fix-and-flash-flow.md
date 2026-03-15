# Fix And Flash Flow

## Recommended order

1. Patch the firmware source in the CareSense repo.
2. Add or update a firmware regression test.
3. Run:

```powershell
python -m pytest tests/firmware -q
```

4. Build:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build-firmware.ps1 `
  -CareSenseRoot D:\BaiduNetdiskDownload\Git\CareSense `
  -Execute
```

5. Flash the repaired firmware to the target board:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\flash-fixed-node.ps1 `
  -CareSenseRoot D:\BaiduNetdiskDownload\Git\CareSense `
  -Port COM8 `
  -Execute
```

6. Verify serial output:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\verify-node-log.ps1 `
  -Port COM8 `
  -ExpectedNodeId 3 `
  -ExpectedTdmSlot 2 `
  -ExpectedTargetIp 10.136.82.209 `
  -ExpectedTargetPort 5005 `
  -Execute
```

## Failure handling

- If build fails after `sdkconfig` changed unexpectedly, restore the custom 8MB partition settings and WiFi CSI flags before rebuilding.
- If serial verification fails, do not assume the patch worked. Read the captured log and patch the source or wrappers before concluding.
- If a new failure mode appears, update this skill repo with the fix, then rerun validation.
