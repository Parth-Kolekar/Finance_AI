@echo off
REM ============================================================
REM  start.bat - Starts the whole project on Windows
REM    * Backend  : FastAPI (uvicorn) on http://localhost:8000
REM    * Frontend : Vite dev server  on http://localhost:5173
REM  Each one opens in its own terminal window; close a window to stop it.
REM ============================================================

REM Always run from the folder this script lives in (project root),
REM no matter where it was launched from.
cd /d "%~dp0"

REM --- Warn if the .env file with API keys is missing ---------
if not exist ".env" (
    echo [WARNING] .env file not found. API keys ^(GOOGLE, FINNHUB, ...^) will be missing.
)

REM --- Backend setup -------------------------------------------
REM Create the Python virtual environment on first run.
if not exist "backend\venv\Scripts\activate.bat" (
    echo [setup] Creating Python virtual environment in backend\venv ...
    python -m venv backend\venv
    if errorlevel 1 (
        echo [ERROR] Could not create venv. Is Python installed and on PATH?
        pause
        exit /b 1
    )
    REM Install Python dependencies only when the venv is brand new.
    echo [setup] Installing backend requirements ...
    call backend\venv\Scripts\python.exe -m pip install -r backend\requirements.txt
)

REM --- Frontend setup ------------------------------------------
REM Install node packages on first run.
if not exist "node_modules" (
    echo [setup] Installing frontend packages with npm ...
    call npm install
    if errorlevel 1 (
        echo [ERROR] npm install failed. Is Node.js installed?
        pause
        exit /b 1
    )
)

REM --- Launch the backend in a new window ----------------------
REM Activates the venv, then runs uvicorn with auto-reload on code changes.
echo Starting backend  ^(http://localhost:8000^) ...
start "Backend - FastAPI" cmd /k "cd /d %~dp0backend && call venv\Scripts\activate.bat && uvicorn app.main:app --reload --port 8000"

REM --- Launch the frontend in a new window ---------------------
REM Runs the Vite dev server (the "dev" script in package.json).
echo Starting frontend ^(http://localhost:5173^) ...
start "Frontend - Vite" cmd /k "cd /d %~dp0 && npm run dev"

echo.
echo Both servers are starting in separate windows.
echo Close those windows to stop them.
