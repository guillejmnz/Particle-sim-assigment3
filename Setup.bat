@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1" -Run -OpenVisualStudio
set "setupResult=%ERRORLEVEL%"
if not "%setupResult%"=="0" (
    echo.
    echo Setup did not finish. Read the error above.
    pause
)
exit /b %setupResult%
