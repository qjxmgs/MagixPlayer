@echo off
setlocal
chcp 65001 >nul
set "VSLANG=1033"
set "TEMP=D:\Develop\Temp\Codex\MagixPlayer"
set "TMP=%TEMP%"
if not exist "%TEMP%" mkdir "%TEMP%" || exit /b 1

if defined VSINSTALLDIR goto :build
pushd "%ProgramFiles(x86)%\Microsoft Visual Studio\Installer" || exit /b 1
for /f "delims=" %%i in ('vswhere.exe -latest -products * -version "[17.0,18.0)" -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath') do set "vs_root=%%i"
popd
if not defined vs_root goto :build
for /d %%i in ("%vs_root%\VC\Tools\MSVC\14.44.*") do if not defined MAGIXPLAYER_VCVARS_ARGS set "MAGIXPLAYER_VCVARS_ARGS=-vcvars_ver=14.44"
if defined vs_root call "%vs_root%\Common7\Tools\VsDevCmd.bat" -no_logo -arch=x64 -host_arch=x64 %MAGIXPLAYER_VCVARS_ARGS%

:build
if not "%VSCMD_ARG_TGT_ARCH%"=="x64" (
    echo Run this script from an x64 Visual Studio 2022 developer prompt.
    exit /b 1
)

set "build=%~dp0build-msvc-x64"
if not defined MAGIXPLAYER_CMAKE if exist "D:\Develop\Tools\Qt\Tools\CMake_64\bin\cmake.exe" set "MAGIXPLAYER_CMAKE=D:\Develop\Tools\Qt\Tools\CMake_64\bin\cmake.exe"
if not defined MAGIXPLAYER_CMAKE set "MAGIXPLAYER_CMAKE=cmake.exe"
if exist "D:\Develop\Tools\Qt\Tools\Ninja\ninja.exe" set "PATH=%PATH%;D:\Develop\Tools\Qt\Tools\Ninja"
"%MAGIXPLAYER_CMAKE%" -S "%~dp0." -B "%build%" -G Ninja -DCMAKE_BUILD_TYPE=Release -DMAGIXPLAYER_PACKAGE=ON %*
if errorlevel 1 exit /b 1
"%MAGIXPLAYER_CMAKE%" --build "%build%" --parallel 8
if errorlevel 1 exit /b 1
"%MAGIXPLAYER_CMAKE%" --build "%build%" --target package
exit /b %ERRORLEVEL%
