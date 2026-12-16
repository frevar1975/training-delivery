@echo off
cd /d "%~dp0"
if not exist .venv\Scripts\python.exe (
 py -3 -m venv .venv || python -m venv .venv || goto error
)
set "PY=.venv\Scripts\python.exe"
if not exist .venv\local.ok (
 "%PY%" -m pip install -r requirements.txt || goto error
 echo ok>.venv\local.ok
)
"%PY%" client_gui.py
if errorlevel 1 goto error
exit /b
:error
pause
