param(
    [Parameter(Mandatory = $true)]
    [string]$CareSenseRoot,
    [Parameter(Mandatory = $true)]
    [string]$Port,
    [int]$Baud = 460800,
    [switch]$DryRun,
    [switch]$Execute
)

. "$PSScriptRoot/common.ps1"

if ($DryRun -and $Execute) {
    throw "Use either -DryRun or -Execute, not both."
}

$ctx = Resolve-CareSenseContext -CareSenseRoot $CareSenseRoot
$python = Get-PythonCommandParts

$bootloader = Join-Path $ctx.BuildRoot "bootloader\bootloader.bin"
$partitionTable = Join-Path $ctx.BuildRoot "partition_table\partition-table.bin"
$otaData = Join-Path $ctx.BuildRoot "ota_data_initial.bin"
$appBin = Join-Path $ctx.BuildRoot "esp32-csi-node.bin"

foreach ($path in @($bootloader, $partitionTable, $otaData, $appBin)) {
    if (-not (Test-Path $path)) {
        throw "Required build artifact not found: $path"
    }
}

$commandParts = @(
    $python[0]
)

if ($python.Count -gt 1) {
    $commandParts += $python[1..($python.Count - 1)]
}

$commandParts += @(
    "-m", "esptool",
    "--chip", "esp32s3",
    "-p", $Port,
    "-b", "$Baud",
    "--before", "default_reset",
    "--after", "hard_reset",
    "write_flash",
    "--flash_mode", "dio",
    "--flash_size", "8MB",
    "--flash_freq", "80m",
    "0x0", $bootloader,
    "0x8000", $partitionTable,
    "0xf000", $otaData,
    "0x20000", $appBin
)

$metadata = @(
    "# build root: $($ctx.BuildRoot)",
    "# flash scope: bootloader + partition table + ota data + app image",
    "# safety: this wrapper does not write NVS at 0x9000"
)

Invoke-OrPrintCommand `
    -CommandParts $commandParts `
    -WorkingDirectory $ctx.Root `
    -MetadataLines $metadata `
    -Execute:$Execute
