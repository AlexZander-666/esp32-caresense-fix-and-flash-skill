---
name: esp32-caresense-fix-and-flash-skill
description: Use when CareSense ESP32-S3 firmware has runtime configuration bugs, packet-header or node-identity mismatches, or when repaired firmware must be rebuilt and flashed to a board without overwriting NVS provisioning. Triggers include `csi_collector` reporting the wrong `node_id`, all boards appearing as the same node, Windows Docker ESP-IDF rebuilds, full firmware reflash on a COM port, and post-flash serial verification.
---

# ESP32 CareSense Fix And Flash

Repair the firmware source first, then rebuild, full-flash the app, and verify the board on serial without touching NVS provisioning.

## Workflow

1. Read `references/runtime-node-id-bug.md` when the symptom is "NVS/main shows the right node, runtime packets/logs do not".
2. Patch the CareSense firmware source so runtime emitters use `g_nvs_config.node_id` instead of `CONFIG_CSI_NODE_ID`.
3. Add or update regression checks in `tests/firmware/` before changing production firmware code.
4. Run the firmware regression checks from the CareSense root:

```powershell
python -m pytest tests/firmware -q
```

5. Rebuild the firmware with `scripts/build-firmware.ps1`.
6. Full-flash the repaired firmware with `scripts/flash-fixed-node.ps1`.
   This rewrites bootloader, partition table, OTA data, and app image, but does not rewrite `0x9000` NVS.
7. Verify the target board on serial with `scripts/verify-node-log.ps1`.

## Build Rule

Do not use `idf.py set-target esp32s3` on an already-configured field build unless you are intentionally recreating `sdkconfig`.
Use the existing `sdkconfig` and `partitions_display.csv` layout and build with plain `idf.py build`.

## Scripts

- `scripts/build-firmware.ps1`
  Use to print or execute the Docker ESP-IDF build command from the CareSense firmware directory.
- `scripts/flash-fixed-node.ps1`
  Use to print or execute the full firmware flash command for a specific COM port.
- `scripts/verify-node-log.ps1`
  Use to read serial output and confirm `node_id`, `tdm_slot_index`, and UDP target after flashing.

## Validation

Run the skill-local dry-run tests:

```powershell
node --test tests/fix-and-flash.node.test.cjs
```

Run the skill structure validator:

```powershell
python C:\Users\black\.codex\skills\.system\skill-creator\scripts\quick_validate.py .
```

## Self-Correction Rule

If execution exposes a new environment issue, wrapper failure, or verification gap, update this skill repo in the same session before concluding:

- patch the relevant script or reference
- add or tighten a regression check
- document the new pitfall in the skill

Do not leave a newly discovered failure mode only in chat history.
