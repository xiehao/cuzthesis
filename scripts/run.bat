@echo off
rem Compatibility wrapper. Prefer scripts\build.bat directly.
if "%~1"=="" (
  echo Usage: scripts\run.bat main.tex
  echo Example: scripts\run.bat cuzthesis-master.tex
  exit /b 2
)
call "%~dp0build.bat" --preview "%~1"
exit /b %ERRORLEVEL%
