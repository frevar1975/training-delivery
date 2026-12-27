@echo off
setlocal
cd /d "%~dp0"
py -3 -c "import sys; assert sys.version_info >= (3,8)" >nul 2>&1
if not errorlevel 1 (
  py -3 "%~dp0scripts\Serve-AB650.py"
  goto end
)
python -c "import sys; assert sys.version_info >= (3,8)" >nul 2>&1
if not errorlevel 1 (
  python "%~dp0scripts\Serve-AB650.py"
  goto end
)
echo [ERROR] Se requiere Python 3.8 o superior. Instala Python para Windows y vuelve a abrir Start-AB650.cmd.
pause
exit /b 1
:end
if errorlevel 1 pause
endlocal
