@echo off
setlocal EnableExtensions
cd /d "%~dp0"
chcp 65001 >nul
title Sushi Calendar v2.5.125 Builder
echo ==============================================
echo Sushi Calendar v2.5.125 - Original IranNastaliq and Safe Uninstall
echo ==============================================
if not exist "Release" mkdir "Release"
rem Never leave a stale installer or portable executable under the current version.
if exist "Release\Sushi_Calendar_v2.5.125_Setup.exe" del /f /q "Release\Sushi_Calendar_v2.5.125_Setup.exe"
if exist "Release\Sushi_Calendar_v2.5.125_Portable.exe" del /f /q "Release\Sushi_Calendar_v2.5.125_Portable.exe"
echo [1/2] Building Rust release...
cargo build --release --offline
if errorlevel 1 (
 echo Offline build failed; trying online...
 cargo build --release
 if errorlevel 1 goto :rustfail
)
if not exist "target\release\mr_calendar.exe" goto :rustfail
copy /y "target\release\mr_calendar.exe" "Release\Sushi_Calendar_v2.5.125_Portable.exe" >nul
if errorlevel 1 goto :rustfail
copy /y "assets\fonts\IranNastaliq-License.txt" "Release\IranNastaliq-License.txt" >nul
if errorlevel 1 goto :rustfail
echo SUCCESS: Release\Sushi_Calendar_v2.5.125_Portable.exe
echo.
echo [2/2] Looking for Inno Setup 6...
set "ISCC="
if exist "%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if not defined ISCC if exist "%ProgramFiles%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"
if not defined ISCC if exist "%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe" set "ISCC=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"
if not defined ISCC for /f "delims=" %%I in ('where ISCC.exe 2^>nul') do if not defined ISCC set "ISCC=%%I"
if not defined ISCC goto :noinno
echo Found: %ISCC%
"%ISCC%" "installer.iss"
if errorlevel 1 goto :setupfail
if not exist "Release\Sushi_Calendar_v2.5.125_Setup.exe" goto :setupfail
for %%F in ("Release\Sushi_Calendar_v2.5.125_Setup.exe") do if %%~zF LSS 1000000 goto :setupfail
echo SUCCESS: Release\Sushi_Calendar_v2.5.125_Setup.exe
echo.
echo Build complete. Both files were created.
pause
exit /b 0
:noinno
echo WARNING: Inno Setup 6 compiler ISCC.exe was not found.
echo Portable was created. No Setup file was produced.
echo Download Inno Setup 6: https://jrsoftware.org/isdl.php
pause
exit /b 2
:setupfail
if exist "Release\Sushi_Calendar_v2.5.125_Setup.exe" del /f /q "Release\Sushi_Calendar_v2.5.125_Setup.exe"
echo ERROR: Inno Setup failed or output was unexpectedly small.
echo Portable is available; Setup was NOT produced.
pause
exit /b 3
:rustfail
echo ERROR: Rust build or Portable copy failed.
pause
exit /b 1
