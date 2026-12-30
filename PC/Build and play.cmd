@echo off
setlocal
cd /d "%~dp0"
if /I "%VSCMD_ARG_TGT_ARCH%"=="x64" goto build
set "vswhere=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%vswhere%" goto missing
for /f "usebackq tokens=*" %%i in (`"%vswhere%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "vsroot=%%i"
if not defined vsroot goto missing
call "%vsroot%\Common7\Tools\VsDevCmd.bat" -arch=x64 -host_arch=x64 -no_logo
if errorlevel 1 goto failed
:build
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File ".\build.ps1"
if errorlevel 1 goto failed
call ".\Play.cmd"
exit /b %errorlevel%
:missing
echo Install Visual Studio with x64 C++ tools and a Windows 11 SDK, then Swift for Windows.
echo See README.md or https://www.swift.org/install/windows/
:failed
pause
exit /b 1
