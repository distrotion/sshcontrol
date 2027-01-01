@echo off
rem Step 1: enable OpenSSH Server and install the Mac SSH key. Does NOT connect to Cloudflare.
net session >nul 2>&1
if %errorlevel% neq 0 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup-ssh.ps1"
pause
