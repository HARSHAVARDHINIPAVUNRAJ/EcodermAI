@echo off
REM EcoDerm AI – Windows Setup Script
REM Run: setup.bat

echo.
echo  ___           ___                    _   ___
echo  ^| __^|__ ___   ^|   \  ___  _ _  _ __  /_\ ^|_ _^|
echo  ^| _^|/ _/ _ \  ^| ^|) ^|/ -_)^| '_^|^| '  \/ _ \ ^| ^|
echo  ^|___\__\___/  ^|___/ \___^|^|_^|  ^|_^|_^|_/_/ \_\^|___^|
echo.
echo EcoDerm AI - Windows Setup
echo ==========================

REM Flutter
echo [1/4] Installing Flutter dependencies...
call flutter pub get
if errorlevel 1 (
    echo ERROR: flutter pub get failed. Make sure Flutter is installed and in PATH.
    pause
    exit /b 1
)
echo Flutter dependencies installed.

REM Python backend
echo [2/4] Setting up Python backend...
cd backend

if not exist venv (
    python -m venv venv
)

call venv\Scripts\activate.bat
pip install --upgrade pip -q
pip install -r requirements.txt -q
echo Python backend ready.

REM .env
echo [3/4] Checking environment variables...
if not exist .env (
    copy .env.example .env
    echo Created .env from .env.example - please fill in your API keys!
) else (
    echo .env already exists.
)

cd ..

REM Firebase
echo [4/4] Checking Firebase config...
if not exist "android\app\google-services.json" (
    echo WARNING: android\app\google-services.json missing
    echo Download from: Firebase Console - Project Settings - Android app
)
if not exist "ios\Runner\GoogleService-Info.plist" (
    echo WARNING: ios\Runner\GoogleService-Info.plist missing
)
if not exist "backend\firebase-credentials.json" (
    echo WARNING: backend\firebase-credentials.json missing
    echo Download from: Firebase Console - Project Settings - Service Accounts
)

echo.
echo ==========================
echo Setup Complete!
echo ==========================
echo.
echo Next steps:
echo   1. Edit backend\.env with your API keys
echo   2. Add Firebase config files
echo   3. Download Poppins fonts to assets\fonts\
echo      https://fonts.google.com/specimen/Poppins
echo.
echo Run commands:
echo   flutter run
echo   cd backend ^&^& uvicorn main:app --reload
echo.
pause
