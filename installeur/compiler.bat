@echo off
cd /d "%~dp0"
set "ISCC=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" (echo Inno Setup 6 manquant : winget install JRSoftware.InnoSetup & exit /b 1)
"%ISCC%" /Qp zwift-offline.iss
