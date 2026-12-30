@echo off
setlocal
cd /d "%~dp0"
if not exist Kitsu.exe (
  echo Run Build and play.cmd first.
  pause
  exit /b 1
)
Kitsu.exe --check-gpu > gpu-check.txt 2>&1
set "result=%errorlevel%"
type gpu-check.txt
echo Exit code %result%
pause
exit /b %result%
