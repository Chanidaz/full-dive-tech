@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0app\FullDiveTech.ps1" %*
if errorlevel 1 (
  echo.
  echo Full Dive Tech fechou com erro. Tire uma foto desta janela e mande pro Muse.
  pause
)
endlocal
