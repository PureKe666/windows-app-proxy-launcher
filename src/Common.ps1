function Get-LocalProxyUri {
    param([Parameter(Mandatory)][string]$Proxy)
    $u = $null
    if (-not [uri]::TryCreate($Proxy, [UriKind]::Absolute, [ref]$u) -or
        $u.Scheme -ne 'http' -or -not $u.IsLoopback -or
        $u.AbsolutePath -ne '/' -or $u.Query -or $u.Fragment -or $u.UserInfo) {
        throw 'Enter a local HTTP proxy such as http://127.0.0.1:10090, without credentials.'
    }
    return $u.GetLeftPart([UriPartial]::Authority)
}

function Resolve-LauncherExecutable {
    param([ValidateSet('ChatGPT','Antigravity')][string]$App, [string]$Override)
    if ($Override) {
        if (-not [IO.Path]::IsPathRooted($Override) -or
            [IO.Path]::GetExtension($Override) -ine '.exe' -or
            -not (Test-Path -LiteralPath $Override -PathType Leaf)) {
            throw "The executable path is invalid: $Override"
        }
        return (Get-Item -LiteralPath $Override).FullName
    }
    if ($App -eq 'ChatGPT') {
        $pkg = Get-AppxPackage -Name OpenAI.Codex |
            Sort-Object Version -Descending | Select-Object -First 1
        if ($pkg) {
            $exe = Join-Path $pkg.InstallLocation 'app\ChatGPT.exe'
            if (Test-Path -LiteralPath $exe -PathType Leaf) { return $exe }
        }
    }
    throw "Cannot locate $App. Supply the installed .exe path, not an installer."
}

function New-ProxyProcessStartInfo {
    param([Parameter(Mandatory)][string]$Executable, [Parameter(Mandatory)][string]$Proxy)
    $url = Get-LocalProxyUri $Proxy
    # Set the environment directly on the child, not in Windows settings or the current shell.
    $info = New-Object System.Diagnostics.ProcessStartInfo
    $info.FileName = $Executable
    $info.WorkingDirectory = Split-Path -Parent $Executable
    $info.UseShellExecute = $false
    foreach ($key in @('HTTP_PROXY','HTTPS_PROXY','ALL_PROXY')) {
        $info.EnvironmentVariables[$key] = $url
    }
    $info.EnvironmentVariables['NO_PROXY'] = 'localhost,127.0.0.1,::1'
    return $info
}

function Start-ProxyApplication {
    param([Parameter(Mandatory)][string]$Executable, [Parameter(Mandatory)][string]$Proxy)
    $info = New-ProxyProcessStartInfo -Executable $Executable -Proxy $Proxy
    $process = [System.Diagnostics.Process]::Start($info)
    if ($process) { $process.Dispose() }
}
