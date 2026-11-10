@echo off
chcp 65001 >nul
cd /d "%~dp0"

set "APP_TITLE=Zwift Offline (zoffline)"
title %APP_TITLE%

echo ========================================================
echo   %APP_TITLE%
echo ========================================================
echo.
echo [*] Lancement de zoffline_1.0.165303.exe...
start "" "%~dp0zoffline_1.0.165303.exe"
exit /b 0
