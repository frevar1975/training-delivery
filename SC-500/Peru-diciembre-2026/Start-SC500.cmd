@echo off
cd /d "%~dp0"
where py >nul 2>&1
if not errorlevel 1 (
  py "%~dp0scripts\Serve-SC500.py"
  exit /b
)
where python >nul 2>&1
if not errorlevel 1 (
  python "%~dp0scripts\Serve-SC500.py"
  exit /b
)
start "" "%~dp0index.html"
