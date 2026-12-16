@echo off
rem Removes Bank Heist Mod. Same as: powershell -ExecutionPolicy Bypass -File Uninstall.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Uninstall.ps1" %*
echo.
pause
