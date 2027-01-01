# Removes the cloudflared service so the PC no longer connects to Cloudflare.
# OpenSSH Server stays installed (local network only).
$ErrorActionPreference = 'Stop'

if (-not (Get-Service cloudflared -ErrorAction SilentlyContinue)) {
    Write-Host 'cloudflared service is not installed. Nothing to remove.'
    exit
}

$exe = @(
    (Join-Path ${env:ProgramFiles(x86)} 'cloudflared\cloudflared.exe'),
    (Join-Path $env:ProgramFiles 'cloudflared\cloudflared.exe')
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if ($exe) {
    & $exe service uninstall
} else {
    Stop-Service cloudflared -Force
    sc.exe delete cloudflared | Out-Null
}
Start-Sleep -Seconds 2
if (Get-Service cloudflared -ErrorAction SilentlyContinue) {
    Write-Host 'Service still present - reboot and run again.'
} else {
    Write-Host 'cloudflared service removed. The PC no longer connects to Cloudflare.'
}
