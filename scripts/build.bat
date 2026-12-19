@echo off
setlocal
set "OUTDIR=cache"
set "PREVIEW=0"
set "TEXFILE="
:parse
if "%~1"=="" goto parsed
if /I "%~1"=="--outdir" (
  if "%~2"=="" (echo Error: missing --outdir value & exit /b 2)
  set "OUTDIR=%~2"
  shift
  shift
  goto parse
)
if /I "%~1"=="--preview" (
  set "PREVIEW=1"
  shift
  goto parse
)
if /I "%~1"=="--help" goto help
if not "%TEXFILE%"=="" (echo Error: only one TeX file may be specified & exit /b 2)
set "TEXFILE=%~1"
shift
goto parse
:parsed
if "%TEXFILE%"=="" goto help
if not exist "%TEXFILE%" (echo Error: TeX entry file not found: %TEXFILE% & exit /b 2)
where latexmk >nul 2>&1 || (echo Error: latexmk is required & exit /b 127)
where xelatex >nul 2>&1 || (echo Error: xelatex is required & exit /b 127)
where bibtex >nul 2>&1 || (echo Error: BibTeX is required & exit /b 127)
if not exist "%OUTDIR%" mkdir "%OUTDIR%"
set "TEXINPUTS=.;./src//;./styles//;%TEXINPUTS%"
set "BIBINPUTS=./bibliography//;%BIBINPUTS%"
set "BSTINPUTS=./bibliography//;%BSTINPUTS%"
latexmk -xelatex -bibtex -interaction=nonstopmode -file-line-error -synctex=1 -outdir="%OUTDIR%" "%TEXFILE%"
if errorlevel 1 exit /b %ERRORLEVEL%
if not exist "%OUTDIR%\%~n1.pdf" if not exist "%OUTDIR%\%TEXFILE:.tex=.pdf%" (echo Error: PDF not generated & exit /b 1)
if "%PREVIEW%"=="1" start "" "%OUTDIR%\%TEXFILE:.tex=.pdf%"
echo Build successful.
exit /b 0
:help
echo Usage: scripts\build.bat [--outdir DIR] [--preview] main.tex
echo Requires XeLaTeX, latexmk, and BibTeX.
exit /b 0
