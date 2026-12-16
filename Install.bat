@echo off
rem Installs Bank Heist Mod. Same as: powershell -ExecutionPolicy Bypass -File Install.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install.ps1" %*
echo.
pause
