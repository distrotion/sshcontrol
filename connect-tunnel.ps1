# Installs cloudflared and registers it as a Windows service with the tunnel token.
# After this, the PC connects out to Cloudflare and starts on every boot.
$ErrorActionPreference = 'Stop'
# Windows PowerShell 5.1 may default to TLS 1.0; GitHub needs TLS 1.2.
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function Find-Cloudflared {
    $candidates = @(
        (Join-Path ${env:ProgramFiles(x86)} 'cloudflared\cloudflared.exe'),
        (Join-Path $env:ProgramFiles 'cloudflared\cloudflared.exe')
    )
    foreach ($path in $candidates) { if (Test-Path $path) { return $path } }
    $command = Get-Command cloudflared -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    return $null
}

$answer = Read-Host 'This PC will connect to Cloudflare. Are you on mobile internet? (y/n)'
if ($answer -ne 'y') { Write-Host 'Cancelled. Nothing changed.'; exit }

if (Get-Service cloudflared -ErrorAction SilentlyContinue) {
    Write-Host 'cloudflared service already exists. Run 3-remove-tunnel.bat first to reinstall.'
    exit
}

$exe = Find-Cloudflared
if (-not $exe) {
    Write-Host 'Downloading cloudflared (official GitHub release)...'
    $msi = Join-Path $env:TEMP 'cloudflared-windows-amd64.msi'
    Invoke-WebRequest -UseBasicParsing -OutFile $msi `
        -Uri 'https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.msi'
    Start-Process msiexec.exe -ArgumentList @('/i', "`"$msi`"", '/qn') -Wait
    $exe = Find-Cloudflared
    if (-not $exe) { throw 'cloudflared install failed.' }
}
Write-Host ('cloudflared: ' + (& $exe --version))

# Token = the long string after "service install" on the tunnel page in Cloudflare.
$secureToken = Read-Host 'Paste the tunnel token (hidden)' -AsSecureString
$token = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureToken))
if ([string]::IsNullOrWhiteSpace($token)) { throw 'Empty token.' }

& $exe service install $token
Start-Sleep -Seconds 5
Write-Host ('cloudflared service: ' + (Get-Service cloudflared).Status)
Write-Host 'Check the tunnel page in Cloudflare: it should show Healthy / Connected.'
