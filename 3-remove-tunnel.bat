@echo off
rem Step 3: stop and remove the cloudflared service. The PC stops connecting to Cloudflare.
net session >nul 2>&1
if %errorlevel% neq 0 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0remove-tunnel.ps1"
pause
