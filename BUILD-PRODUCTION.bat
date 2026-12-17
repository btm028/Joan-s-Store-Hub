@echo off
cd /d "%~dp0"
call npm install
if errorlevel 1 goto error
call npm run build
if errorlevel 1 goto error
echo Build complete. Output is in the dist folder.
pause
exit /b 0
:error
echo Build failed. Review the terminal errors.
pause
