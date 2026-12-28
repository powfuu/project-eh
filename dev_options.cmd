@echo off
setlocal
set "python=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe"
if not exist "%python%" set "python=py.exe"
"%python%" "%~dp0dev_options.command" --auto
if errorlevel 1 (
    echo No se pudo iniciar el panel. Comprueba que Python 3 esta disponible.
    pause
    exit /b 1
)
for /L %%i in (1,1,5) do (
    curl.exe --silent --fail --max-time 1 --noproxy "*" http://127.0.0.1:47838/options >nul && exit /b 0
    timeout /t 1 /nobreak >nul
)
echo El panel no responde en 127.0.0.1:47838.
pause
exit /b 1
