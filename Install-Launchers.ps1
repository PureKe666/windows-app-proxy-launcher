#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('ChatGPT','Antigravity')][string]$App,
    [Parameter(Mandatory)][string]$Proxy,
    [string]$Executable
)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'This launcher is for Windows.' }

. (Join-Path $PSScriptRoot 'src\Common.ps1')
$url = Get-LocalProxyUri $Proxy
$exe = Resolve-LauncherExecutable -App $App -Override $Executable
$desktop = [Environment]::GetFolderPath('DesktopDirectory')
if (-not (Test-Path -LiteralPath $desktop -PathType Container)) { throw 'The current user desktop is unavailable.' }
$folder = Join-Path $env:LOCALAPPDATA 'WindowsAppProxyLauncher'
[void](New-Item -ItemType Directory -Path $folder -Force)
$shell = New-Object -ComObject WScript.Shell
$shortcutPath = Join-Path $desktop "$App (Local Proxy).lnk"
if (Test-Path -LiteralPath $shortcutPath -PathType Leaf) {
    $previous = $shell.CreateShortcut($shortcutPath)
    if ($previous.WorkingDirectory -ne $folder) {
        throw "A shortcut with that name already exists: $shortcutPath. Rename it and rerun."
    }
}
$configPath = Join-Path $folder 'settings.json'
$settings = [ordered]@{}
if (Test-Path -LiteralPath $configPath) {
    $existing = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json
    foreach ($key in @('ChatGPT','Antigravity')) {
        if ($existing.$key) { $settings[$key] = $existing.$key }
    }
}
# Store a validated absolute override only when supplied. ChatGPT AppX is rediscovered at launch.
$savedExe = if ($Executable) { $exe } else { $null }
$settings[$App] = @{ Proxy = $url; Executable = $savedExe }
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'src\Common.ps1') -Destination $folder -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'src\Launch-App.ps1') -Destination $folder -Force
$settings | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $configPath -Encoding UTF8

$shortcut = $shell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$script = Join-Path $folder 'Launch-App.ps1'
$shortcut.Arguments = ('-NoProfile -File "{0}" -App {1}' -f $script, $App)
$shortcut.WorkingDirectory = $folder
$shortcut.IconLocation = "$exe,0"
$shortcut.Description = "Launch $App with its configured local HTTP proxy"
$shortcut.Save()
Write-Host "Created: $shortcutPath"
