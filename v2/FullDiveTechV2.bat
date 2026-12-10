@echo off
setlocal
cd /d "%~dp0"
if not exist "%~dp0app\FullDiveTechV2.ps1" (
  echo O Full Dive Tech v2 nao encontrou seus arquivos.
  pause
  exit /b 1
)
start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0app\FullDiveTechV2.ps1" %*
endlocal
