@echo off
cd /d "%~dp0"
echo =====================================
echo       JOAN'S STORE - STARTUP
echo =====================================
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js was not found. Install Node.js LTS from https://nodejs.org/
  pause
  exit /b 1
)
if not exist node_modules (
  echo Installing dependencies for the first time...
  call npm install
  if errorlevel 1 goto error
)
echo Starting Joan's Store...
call npm run dev
pause
exit /b 0
:error
echo Installation failed. Check your internet connection and Node.js installation.
pause
