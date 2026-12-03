#Requires -Version 5.1
param([Parameter(Mandatory)][ValidateSet('ChatGPT','Antigravity')][string]$App)
$ErrorActionPreference = 'Stop'
try {
    . (Join-Path $PSScriptRoot 'Common.ps1')
    $settings = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'settings.json') -Raw | ConvertFrom-Json
    $config = $settings.$App
    if (-not $config) { throw "The launcher for $App has not been installed." }
    $exe = Resolve-LauncherExecutable -App $App -Override $config.Executable
    $processName = [IO.Path]::GetFileNameWithoutExtension($exe)
    if (Get-Process -Name $processName -ErrorAction SilentlyContinue) {
        throw "Close all existing $App windows and exit the tray instance before launching with this shortcut."
    }
    Start-ProxyApplication -Executable $exe -Proxy $config.Proxy
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    [void](Read-Host 'Press Enter to close this window')
    exit 1
}
