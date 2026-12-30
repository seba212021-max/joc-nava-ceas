@echo off
chcp 65001 >nul
title Coroana Stelara - reinnoire
set "S=%~dp0reinnoieste.ps1"
if exist "%S%" goto run
set "S=%TEMP%\stelar-reinnoieste.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol='Tls12'; $ProgressPreference='SilentlyContinue'; Invoke-WebRequest -UseBasicParsing 'https://github.com/seba212021-max/joc-nava-ceas/releases/latest/download/reinnoieste.ps1' -OutFile '%S%'"
if not exist "%S%" (echo Nu am putut descarca scriptul. Verifica internetul. & pause & exit /b 1)
:run
powershell -NoProfile -ExecutionPolicy Bypass -File "%S%"
echo.
pause
