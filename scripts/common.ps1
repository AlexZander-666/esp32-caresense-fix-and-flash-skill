function Resolve-CareSenseContext {
    param(
        [Parameter(Mandatory = $true)]
        [string]$CareSenseRoot
    )

    $root = [System.IO.Path]::GetFullPath($CareSenseRoot)
    $firmwareRoot = Join-Path $root "firmware\esp32-csi-node"
    $buildRoot = Join-Path $firmwareRoot "build"
    $sdkconfig = Join-Path $firmwareRoot "sdkconfig"

    if (-not (Test-Path $firmwareRoot)) {
        throw "Firmware directory not found: $firmwareRoot"
    }

    return @{
        Root = $root
        FirmwareRoot = $firmwareRoot
        BuildRoot = $buildRoot
        Sdkconfig = $sdkconfig
    }
}

function Get-PythonCommandParts {
    if (Get-Command python -ErrorAction SilentlyContinue) {
        return ,@("python")
    }
    if (Get-Command py -ErrorAction SilentlyContinue) {
        return ,@("py", "-3")
    }
    throw "Python was not found on PATH."
}

function Format-CommandParts {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$CommandParts
    )

    $formatted = foreach ($part in $CommandParts) {
        if ($part -match '[\s"]') {
            '"' + ($part -replace '"', '\"') + '"'
        }
        else {
            $part
        }
    }

    return ($formatted -join " ")
}

function Invoke-OrPrintCommand {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$CommandParts,
        [Parameter(Mandatory = $true)]
        [string]$WorkingDirectory,
        [string[]]$MetadataLines = @(),
        [switch]$Execute
    )

    foreach ($line in $MetadataLines) {
        Write-Output $line
    }

    $commandString = Format-CommandParts -CommandParts $CommandParts
    Write-Output $commandString

    if (-not $Execute) {
        return
    }

    Push-Location $WorkingDirectory
    try {
        $command = $CommandParts[0]
        $arguments = @($CommandParts | Select-Object -Skip 1)

        & $command @arguments
        if ($LASTEXITCODE -ne 0) {
            throw "Command failed with exit code $LASTEXITCODE"
        }
    }
    finally {
        Pop-Location
    }
}
