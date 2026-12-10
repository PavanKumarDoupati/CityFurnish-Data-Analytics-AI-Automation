@echo off
setlocal

cd /d "%~dp0"

set "PYTHON=C:\Program Files\Python313\python.exe"

if not exist "Logs" mkdir "Logs"

call :pipeline >> "Logs\automation_log.txt" 2>&1

set "RESULT=%ERRORLEVEL%"

if "%RESULT%"=="0" (
    echo Automation completed successfully.
) else (
    echo Automation failed. Check the Logs folder.
)

exit /b %RESULT%

:pipeline

echo.
echo ========================================
echo Automation started: %DATE% %TIME%
echo ========================================

echo Step 1: Generating weekly SQL KPIs

"%PYTHON%" "Python\main.py"

if errorlevel 1 (
    echo ERROR: KPI generation failed.
    exit /b 1
)

echo Step 2: Generating AI executive summary

"%PYTHON%" "Python\ai_summary.py"

if errorlevel 1 (
    echo ERROR: Executive summary failed.
    exit /b 1
)

echo Automation finished: %DATE% %TIME%

exit /b 0