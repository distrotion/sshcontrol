# Enables OpenSSH Server on this PC and installs the Mac public key.
# Nothing here connects outside the local network.
$ErrorActionPreference = 'Stop'

Write-Host '== 1/4 OpenSSH Server =='
$capability = Get-WindowsCapability -Online -Name 'OpenSSH.Server*' | Select-Object -First 1
if ($capability.State -ne 'Installed') {
    Write-Host 'Installing OpenSSH Server (may take a few minutes)...'
    Add-WindowsCapability -Online -Name $capability.Name | Out-Null
} else {
    Write-Host 'Already installed.'
}
Set-Service -Name sshd -StartupType Automatic
Start-Service sshd
Write-Host ('sshd status: ' + (Get-Service sshd).Status)

Write-Host '== 2/4 Firewall rule for port 22 =='
$ruleName = 'OpenSSH-Server-In-TCP'
if (-not (Get-NetFirewallRule -Name $ruleName -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -Name $ruleName -DisplayName 'OpenSSH Server (sshd)' -Enabled True `
        -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22 | Out-Null
    Write-Host 'Rule created.'
} else {
    Enable-NetFirewallRule -Name $ruleName
    Write-Host 'Rule already exists (enabled).'
}

Write-Host '== 3/4 SSH key from the Mac =='
$publicKeyFile = Join-Path $PSScriptRoot 'id_ed25519.pub'
if (-not (Test-Path $publicKeyFile)) {
    Write-Host 'id_ed25519.pub not found next to this script - skipped. Password login still works.'
} else {
    $publicKey = (Get-Content $publicKeyFile -Raw).Trim()

    # Admin accounts read ONLY C:\ProgramData\ssh\administrators_authorized_keys,
    # normal accounts read %USERPROFILE%\.ssh\authorized_keys. Write both.
    $userSshDir = Join-Path $env:USERPROFILE '.ssh'
    $userKeysFile = Join-Path $userSshDir 'authorized_keys'
    $adminKeysFile = 'C:\ProgramData\ssh\administrators_authorized_keys'

    New-Item -ItemType Directory -Force -Path $userSshDir | Out-Null
    foreach ($keysFile in @($userKeysFile, $adminKeysFile)) {
        $existing = ''
        if (Test-Path $keysFile) { $existing = Get-Content $keysFile -Raw }
        if ($existing -and $existing.Contains($publicKey)) {
            Write-Host "Key already in $keysFile"
        } else {
            Add-Content -Path $keysFile -Value $publicKey -Encoding ascii
            Write-Host "Key added to $keysFile"
        }
    }
    # sshd ignores administrators_authorized_keys unless only Administrators and SYSTEM can access it.
    icacls $adminKeysFile /inheritance:r /grant '*S-1-5-32-544:F' /grant '*S-1-5-18:F' | Out-Null
}

Write-Host '== 4/4 This PC =='
Write-Host ('SSH user name : ' + $env:USERNAME)
Write-Host 'IPv4 addresses (send the LAN one for the Cloudflare route):'
Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } |
    Select-Object InterfaceAlias, IPAddress |
    Format-Table -AutoSize

Write-Host 'Done. Test from another machine on the same network:  ssh <user>@<ip>'
