#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# HTS-infra — macOS / Linux Requirement Setup
# Checks Node/npm/Docker, creates .env files, installs dependencies across
# Backend, Dashboard, and Mobile, and generates Prisma client.
# ==============================================================================

SETUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SETUP_DIR/../.." && pwd)"

BACKEND_DIR="$ROOT_DIR/Patient-Logistics-Backend"
DASHBOARD_DIR="$ROOT_DIR/RTT-Dashboard"
MOBILE_DIR="$ROOT_DIR/HTS-Mobile"

echo "===================================================="
echo "  HTS Requirement Setup (macOS / Linux)"
echo "===================================================="

echo ""
echo "[1/4] Checking system requirements..."
if ! command -v node >/dev/null 2>&1; then
  echo "Error: Node.js 20+ is required (https://nodejs.org or 'brew install node@20')."
  exit 1
fi
echo "✓ Node $(node -v) & npm $(npm -v)"

if command -v docker >/dev/null 2>&1; then
  echo "✓ Docker detected"
else
  echo "! Docker not found (install Docker Desktop to run PostgreSQL via docker_setup)"
fi

echo ""
echo "[2/4] Setting up Patient-Logistics-Backend..."
if [ -d "$BACKEND_DIR" ]; then
  if [ ! -f "$BACKEND_DIR/.env" ] && [ -f "$BACKEND_DIR/.env.example" ]; then
    cp "$BACKEND_DIR/.env.example" "$BACKEND_DIR/.env"
    echo "✓ Created Patient-Logistics-Backend/.env"
  fi
  (cd "$BACKEND_DIR" && npm install && npx prisma generate && npm run build)
  echo "✓ Backend ready"
fi

echo ""
echo "[3/4] Setting up RTT-Dashboard..."
if [ -d "$DASHBOARD_DIR" ]; then
  if [ ! -f "$DASHBOARD_DIR/.env" ]; then
    echo "VITE_PUBLIC_BASE_API=http://localhost:3000/api" > "$DASHBOARD_DIR/.env"
    echo "✓ Created RTT-Dashboard/.env"
  fi
  (cd "$DASHBOARD_DIR" && npm install && npm run build)
  echo "✓ Dashboard ready"
fi

echo ""
echo "[4/4] Setting up HTS-Mobile (Expo)..."
if [ -d "$MOBILE_DIR" ]; then
  (cd "$MOBILE_DIR" && npm install)
  echo "✓ Mobile ready"
fi

echo ""
echo "===================================================="
echo "  All requirements installed!"
echo "  Next: ./HTS-infra/docker_setup/start-db-mac.sh"
echo "===================================================="
