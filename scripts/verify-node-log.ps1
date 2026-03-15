param(
    [Parameter(Mandatory = $true)]
    [string]$Port,
    [Parameter(Mandatory = $true)]
    [int]$ExpectedNodeId,
    [Parameter(Mandatory = $true)]
    [int]$ExpectedTdmSlot,
    [Parameter(Mandatory = $true)]
    [string]$ExpectedTargetIp,
    [int]$ExpectedTargetPort = 5005,
    [int]$ReadSeconds = 22,
    [switch]$DryRun,
    [switch]$Execute
)

. "$PSScriptRoot/common.ps1"

if ($DryRun -and $Execute) {
    throw "Use either -DryRun or -Execute, not both."
}

$python = Get-PythonCommandParts
$script = @'
import sys
import time
import serial

port = sys.argv[1]
expected_node_id = sys.argv[2]
expected_tdm_slot = sys.argv[3]
expected_target_ip = sys.argv[4]
expected_target_port = sys.argv[5]
read_seconds = float(sys.argv[6])

ser = serial.Serial(port, 115200, timeout=0.5)
end = time.time() + read_seconds
chunks = []
while time.time() < end:
    data = ser.read(4096)
    if data:
        chunks.append(data.decode("utf-8", errors="replace"))
ser.close()

text = "".join(chunks)
print(text)

required = [
    f"NVS override: node_id={expected_node_id}",
    f"NVS override: tdm_slot_index={expected_tdm_slot}",
    f"Node ID: {expected_node_id}",
    f"CSI collection initialized (node_id={expected_node_id}",
    f"UDP sender initialized: {expected_target_ip}:{expected_target_port}",
]

missing = [pattern for pattern in required if pattern not in text]
if missing:
    print("Missing patterns:", file=sys.stderr)
    for pattern in missing:
        print(f"  {pattern}", file=sys.stderr)
    sys.exit(1)
'@

$commandParts = @(
    $python[0]
)

if ($python.Count -gt 1) {
    $commandParts += $python[1..($python.Count - 1)]
}

$commandParts += @(
    "-c", $script,
    $Port,
    "$ExpectedNodeId",
    "$ExpectedTdmSlot",
    $ExpectedTargetIp,
    "$ExpectedTargetPort",
    "$ReadSeconds"
)

$metadata = @(
    "# serial verify port: $Port",
    "# expected node_id: $ExpectedNodeId",
    "# expected tdm_slot_index: $ExpectedTdmSlot"
)

Invoke-OrPrintCommand `
    -CommandParts $commandParts `
    -WorkingDirectory (Get-Location).Path `
    -MetadataLines $metadata `
    -Execute:$Execute
