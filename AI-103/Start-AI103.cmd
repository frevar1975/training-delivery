@echo off
cd /d "%~dp0"
where py >nul 2>&1
if not errorlevel 1 (
  py -3 "%~dp0scripts\Serve-AI103.py"
  exit /b
)
where python >nul 2>&1
if not errorlevel 1 (
  python "%~dp0scripts\Serve-AI103.py"
  exit /b
)
echo Falta Python. Instala Python 3.13 (recomendado) para el portal local y laboratorios.
pause
exit /b 1
