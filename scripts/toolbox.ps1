[CmdletBinding()]
param(
    [ValidateSet('Help', 'Install', 'Check', 'Launch')]
    [string]$Action = 'Help',
    [string]$NodeInstall = (Join-Path $env:LOCALAPPDATA "DarbotTools\m365-cli-node24"),
    [string[]]$CliArgs = @("--help")
)

$ErrorActionPreference = 'Stop'
if ($Action -eq 'Help') {
    Write-Output 'Usage: .\scripts\toolbox.ps1 -Action Help|Install|Check|Launch'
    return
}

$previousPath = $env:Path
Push-Location (Split-Path $PSScriptRoot)
try {
    $nodeDir = Join-Path $NodeInstall 'node_modules\node-win-x64\bin'
    $npmCli = Join-Path $NodeInstall 'node_modules\npm\bin\npm-cli.js'
    if (!(Test-Path (Join-Path $nodeDir 'node.exe')) -or !(Test-Path $npmCli)) {
        if ($Action -ne 'Install') { throw 'Run -Action Install to provision Node 24 and the workspace dependencies.' }
        npm install --prefix $NodeInstall node-win-x64@24.22.3 npm@11.21.3 --no-audit --no-fund
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
    $env:Path = "$nodeDir;$env:Path"
    $global:LASTEXITCODE = 0
    switch ($Action) {
        'Install' { node $NpmCli ci --no-audit --no-fund }
        'Check' {
            node $NpmCli run test:version
            if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
            node $NpmCli run build
        }
        'Launch' { node .\dist\index.js @CliArgs }
    }
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    $env:Path = $previousPath
    Pop-Location
}
