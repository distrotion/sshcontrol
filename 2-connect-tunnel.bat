@echo off
rem Step 2: install cloudflared as a service. After this the PC CONNECTS to Cloudflare.
rem Run only when you are on mobile internet and ready to connect.
net session >nul 2>&1
if %errorlevel% neq 0 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0connect-tunnel.ps1"
pause
