# Runtime Node-ID Bug

## Symptom

The board's NVS and `main` log show the correct runtime `node_id`, but runtime emitters still behave as if every board were node `1`.

Typical evidence:

- `nvs_config: NVS override: node_id=3`
- `main: ... Node ID: 3`
- `csi_collector: CSI collection initialized (node_id=1, ...)`
- the sensing server groups multiple boards under the same `node_id`

## Root Cause

The firmware source reads compile-time `CONFIG_CSI_NODE_ID` in runtime emission paths instead of reading `g_nvs_config.node_id`.

## Fix Targets

Check these files in the CareSense repo:

- `firmware/esp32-csi-node/main/csi_collector.c`
- `firmware/esp32-csi-node/main/edge_processing.c`
- `firmware/esp32-csi-node/main/wasm_runtime.c`
- `firmware/esp32-csi-node/main/display_ui.c`
- `firmware/esp32-csi-node/main/nvs_config.h`

Expected outcome:

- runtime packet headers use `g_nvs_config.node_id`
- runtime UI/log lines use `g_nvs_config.node_id`
- `nvs_config.h` exposes `extern nvs_config_t g_nvs_config`

## Build Pitfalls

- Do not run `idf.py set-target esp32s3` on an already configured field build unless you intend to recreate `sdkconfig`.
- Preserve:
  - `CONFIG_ESPTOOLPY_FLASHSIZE="8MB"`
  - `CONFIG_PARTITION_TABLE_FILENAME="partitions_display.csv"`
  - `CONFIG_ESP_WIFI_CSI_ENABLED=y`
  - `CONFIG_ESP32_WIFI_CSI_ENABLED=y`

## Flash Scope

To preserve board provisioning, full flash should write:

- `0x0` bootloader
- `0x8000` partition table
- `0xf000` OTA data
- `0x20000` app image

It should not write:

- `0x9000` NVS

## Serial Verification

After flashing, verify at least these lines:

- `NVS override: node_id=<expected>`
- `NVS override: tdm_slot_index=<expected>`
- `main: ... Node ID: <expected>`
- `csi_collector: CSI collection initialized (node_id=<expected>, ...)`
- `stream_sender: UDP sender initialized: <expected-ip>:<expected-port>`
