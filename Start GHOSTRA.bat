@echo off
title GHOSTRA local
cd /d "%~dp0"
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js is not installed. Opening nodejs.org - install the LTS version, then run this file again.
  start https://nodejs.org/en/download
  pause
  exit /b
)
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8786 " ^| findstr LISTENING') do taskkill /pid %%a /f >nul 2>nul
echo GHOSTRA is running at http://127.0.0.1:8786
echo Keep this window open. Close it to stop GHOSTRA.
start "" cmd /c "timeout /t 2 >nul & start http://127.0.0.1:8786"
node test\server.mjs 8786
pause
