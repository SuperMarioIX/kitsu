@echo off
setlocal
cd /d "%~dp0"
if not exist Kitsu.exe (
  echo Please run Build and play.cmd first.
  pause
  exit /b 1
)
Kitsu.exe
if errorlevel 1 (
  echo Game stopped with an error. Check the messages above.
  pause
  exit /b 1
)
