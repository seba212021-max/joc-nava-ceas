@echo off
chcp 65001 >nul
title Coroana Stelara - tot jocul pe PC
set "S=%~dp0pune-pe-pc.ps1"
if not exist "%S%" (
  set "S=%TEMP%\stelar-pune-pe-pc.ps1"
  powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol='Tls12'; $ProgressPreference='SilentlyContinue'; Invoke-WebRequest -UseBasicParsing 'https://raw.githubusercontent.com/seba212021-max/joc-nava-ceas/claude/cool-johnson-1s1xpo/instalare/pune-pe-pc.ps1' -OutFile \"$env:TEMP\stelar-pune-pe-pc.ps1\""
)
if not exist "%S%" set "S=%TEMP%\stelar-pune-pe-pc.ps1"
if not exist "%S%" (echo Nu am putut descarca scriptul. Verifica internetul. & pause & exit /b 1)
powershell -NoProfile -STA -ExecutionPolicy Bypass -File "%S%"
set "R=%ERRORLEVEL%"
echo.
if not defined STELAR_TEST pause
exit /b %R%
