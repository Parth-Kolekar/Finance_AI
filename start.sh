#!/usr/bin/env bash
# ============================================================
#  start.sh - Starts the whole project (Linux / macOS / Git Bash)
#    * Backend  : FastAPI (uvicorn) on http://localhost:8000
#    * Frontend : Vite dev server  on http://localhost:5173
#  Press Ctrl+C to stop both.
# ============================================================

# Always run from the folder this script lives in (project root),
# no matter where it was launched from.
cd "$(dirname "$0")" || exit 1

# --- Warn if the .env file with API keys is missing ---------
if [ ! -f ".env" ]; then
  echo "[WARNING] .env file not found. API keys (GOOGLE, FINNHUB, ...) will be missing."
fi

# --- Backend setup -------------------------------------------
# The venv activate script is in bin/ on Linux/macOS and Scripts/ on Windows (Git Bash).
if [ -f "backend/venv/bin/activate" ]; then
  VENV_ACTIVATE="backend/venv/bin/activate"
elif [ -f "backend/venv/Scripts/activate" ]; then
  VENV_ACTIVATE="backend/venv/Scripts/activate"
else
  # Create the virtual environment on first run and install dependencies.
  echo "[setup] Creating Python virtual environment in backend/venv ..."
  PY=$(command -v python3 || command -v python)
  if [ -z "$PY" ]; then
    echo "[ERROR] Python not found. Please install Python 3."
    exit 1
  fi
  "$PY" -m venv backend/venv || exit 1
  if [ -f "backend/venv/bin/activate" ]; then
    VENV_ACTIVATE="backend/venv/bin/activate"
  else
    VENV_ACTIVATE="backend/venv/Scripts/activate"
  fi
  echo "[setup] Installing backend requirements ..."
  # shellcheck disable=SC1090
  source "$VENV_ACTIVATE"
  pip install -r backend/requirements.txt || exit 1
  deactivate
fi

# --- Frontend setup ------------------------------------------
# Install node packages on first run.
if [ ! -d "node_modules" ]; then
  echo "[setup] Installing frontend packages with npm ..."
  npm install || { echo "[ERROR] npm install failed. Is Node.js installed?"; exit 1; }
fi

# --- Cleanup: stop the backend when this script exits --------
# Runs on Ctrl+C or when the frontend stops, so no orphan uvicorn process is left.
cleanup() {
  echo
  echo "Stopping servers ..."
  [ -n "$BACKEND_PID" ] && kill "$BACKEND_PID" 2>/dev/null
  exit 0
}
trap cleanup INT TERM EXIT

# --- Launch the backend in the background --------------------
# Activates the venv in a subshell, then runs uvicorn with auto-reload on code changes.
echo "Starting backend  (http://localhost:8000) ..."
(
  cd backend || exit 1
  # shellcheck disable=SC1090
  source "../$VENV_ACTIVATE"
  exec uvicorn app.main:app --reload --port 8000
) &
BACKEND_PID=$!

# --- Launch the frontend in the foreground -------------------
# Runs the Vite dev server (the "dev" script in package.json).
echo "Starting frontend (http://localhost:5173) ..."
npm run dev
