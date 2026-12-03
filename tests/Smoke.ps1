#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
foreach ($file in Get-ChildItem -LiteralPath $root -Recurse -Filter '*.ps1') {
    $tokens = $null
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { throw ($errors | Out-String) }
}
. (Join-Path $root 'src/Common.ps1')
if ((Get-LocalProxyUri 'http://127.0.0.1:10090/') -ne 'http://127.0.0.1:10090') {
    throw 'Proxy normalisation failed.'
}
foreach ($bad in @('https://127.0.0.1:10090','http://example.com:80','http://a:b@127.0.0.1:10090','http://localhost:1234/path','http://localhost:70000','not-a-url')) {
    $rejected = $false
    try { [void](Get-LocalProxyUri $bad) } catch { $rejected = $true }
    if (-not $rejected) { throw "Invalid proxy was accepted: $bad" }
}
# Runs without vendor apps, credentials, desktop changes, or a proxy connection.
if ($env:OS -eq 'Windows_NT') {
    $exe = Join-Path $env:SystemRoot 'System32\cmd.exe'
    if ((Resolve-LauncherExecutable -App ChatGPT -Override $exe) -ne $exe) { throw 'Absolute executable lookup failed.' }
    $original = [Environment]::GetEnvironmentVariable('HTTPS_PROXY', 'Process')
    $info = New-ProxyProcessStartInfo -Executable $exe -Proxy 'http://127.0.0.1:10090'
    foreach ($key in @('HTTP_PROXY','HTTPS_PROXY','ALL_PROXY')) {
        if ($info.EnvironmentVariables[$key] -ne 'http://127.0.0.1:10090') {
            throw "Child is missing $key."
        }
    }
    if ($info.UseShellExecute -or $info.EnvironmentVariables['NO_PROXY'] -ne 'localhost,127.0.0.1,::1') {
        throw 'Child environment isolation failed.'
    }
    if ([Environment]::GetEnvironmentVariable('HTTPS_PROXY', 'Process') -cne $original) {
        throw 'Parent environment was modified.'
    }
    $rejected = $false
    try { [void](Resolve-LauncherExecutable -App ChatGPT -Override 'missing.exe') } catch { $rejected = $true }
    if (-not $rejected) { throw 'Relative executable path was accepted.' }
}
Write-Host 'Parser and configuration smoke checks passed.'
