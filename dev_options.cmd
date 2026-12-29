@echo off
setlocal
set "python=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe"
if not exist "%python%" (
    where py.exe >nul 2>nul
    if not errorlevel 1 (
        set "python=py.exe"
    ) else if exist "%ProgramFiles%\GOG Galaxy\python\python.exe" (
        set "python=%ProgramFiles%\GOG Galaxy\python\python.exe"
    ) else (
        set "python=python.exe"
    )
)
"%python%" "%~dp0dev_options.command" --auto
if errorlevel 1 (
    echo No se pudo iniciar el panel. Comprueba que Python 3 esta disponible.
    pause
    exit /b 1
)
for /L %%i in (1,1,5) do (
    for /L %%p in (47838,1,47841) do (
        curl.exe --silent --fail --max-time 1 --noproxy "*" http://127.0.0.1:%%p/options | findstr.exe /C:"infinite_roll" >nul
        if not errorlevel 1 (
            echo Abriendo http://127.0.0.1:%%p/dev_options.html
            start "" "http://127.0.0.1:%%p/dev_options.html"
            exit /b 0
        )
    )
    timeout /t 1 /nobreak >nul
)
echo El panel no responde en 127.0.0.1, puertos 47838 a 47841.
pause
exit /b 1
