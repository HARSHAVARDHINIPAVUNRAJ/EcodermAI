#!/bin/bash
# EcoDerm AI – One-command project setup
# Run: chmod +x setup.sh && ./setup.sh

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}"
echo "  ___           ___                    _   ___ "
echo " | __|__ ___   |   \  ___  _ _  _ __  /_\ |_ _|"
echo " | _|/ _/ _ \  | |) |/ -_)| '_|| '  \/ _ \ | | "
echo " |___\__\___/  |___/ \___||_|  |_|_|_/_/ \_\|___|"
echo ""
echo -e "${NC}${GREEN}EcoDerm AI – Complete Setup Script${NC}"
echo "=================================================="

# ── Flutter Setup ─────────────────────────────────────────────────────────────
echo -e "\n${BLUE}[1/4] Setting up Flutter app...${NC}"

if ! command -v flutter &>/dev/null; then
  echo -e "${RED}Flutter not found. Please install Flutter first: https://flutter.dev/docs/get-started/install${NC}"
  exit 1
fi

flutter pub get
echo -e "${GREEN}✓ Flutter dependencies installed${NC}"

# ── Backend Setup ─────────────────────────────────────────────────────────────
echo -e "\n${BLUE}[2/4] Setting up Python backend...${NC}"

cd backend

if ! command -v python3 &>/dev/null; then
  echo -e "${RED}Python 3 not found. Please install Python 3.9+${NC}"
  exit 1
fi

python3 -m venv venv
source venv/bin/activate 2>/dev/null || . venv/Scripts/activate 2>/dev/null

pip install --upgrade pip -q
pip install -r requirements.txt -q
echo -e "${GREEN}✓ Python dependencies installed${NC}"

# ── Environment Variables ──────────────────────────────────────────────────────
echo -e "\n${BLUE}[3/4] Setting up environment variables...${NC}"

if [ ! -f ".env" ]; then
  cp .env.example .env
  echo -e "${YELLOW}⚠  Created .env from .env.example"
  echo -e "   Please edit backend/.env with your API keys before running${NC}"
else
  echo -e "${GREEN}✓ .env file already exists${NC}"
fi

cd ..

# ── Firebase Check ────────────────────────────────────────────────────────────
echo -e "\n${BLUE}[4/4] Checking Firebase configuration...${NC}"

if [ ! -f "android/app/google-services.json" ]; then
  echo -e "${YELLOW}⚠  android/app/google-services.json not found"
  echo -e "   Download from Firebase Console → Project Settings → Android app${NC}"
fi

if [ ! -f "ios/Runner/GoogleService-Info.plist" ]; then
  echo -e "${YELLOW}⚠  ios/Runner/GoogleService-Info.plist not found"
  echo -e "   Download from Firebase Console → Project Settings → iOS app${NC}"
fi

if [ ! -f "backend/firebase-credentials.json" ]; then
  echo -e "${YELLOW}⚠  backend/firebase-credentials.json not found"
  echo -e "   Download from Firebase Console → Project Settings → Service Accounts${NC}"
fi

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}=================================================="
echo "  Setup Complete!"
echo "=================================================="
echo ""
echo "Next steps:"
echo "  1. Add your API keys to backend/.env"
echo "  2. Add Firebase config files (see warnings above)"
echo "  3. Download Poppins fonts to assets/fonts/"
echo "     https://fonts.google.com/specimen/Poppins"
echo ""
echo "Run the app:"
echo "  flutter run                    # Run Flutter app"
echo "  cd backend && uvicorn main:app --reload  # Run backend"
echo -e "${NC}"
