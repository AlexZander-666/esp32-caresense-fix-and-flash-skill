param(
    [Parameter(Mandatory = $true)]
    [string]$CareSenseRoot,
    [switch]$DryRun,
    [switch]$Execute
)

. "$PSScriptRoot/common.ps1"

if ($DryRun -and $Execute) {
    throw "Use either -DryRun or -Execute, not both."
}

$ctx = Resolve-CareSenseContext -CareSenseRoot $CareSenseRoot

$commandParts = @(
    "docker",
    "run",
    "--rm",
    "-v", "$($ctx.FirmwareRoot):/project",
    "-w", "/project",
    "espressif/idf:v5.2",
    "bash",
    "-lc",
    "idf.py build"
)

$metadata = @(
    "# firmware root: $($ctx.FirmwareRoot)",
    "# build strategy: docker idf.py build",
    "# safety: do not run set-target on an existing configured field build"
)

Invoke-OrPrintCommand `
    -CommandParts $commandParts `
    -WorkingDirectory $ctx.Root `
    -MetadataLines $metadata `
    -Execute:$Execute
