#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# HTS-infra — macOS / Linux PostgreSQL Docker Setup & Backend DB Connection
# ==============================================================================

DOCKER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$DOCKER_DIR/../.." && pwd)"
BACKEND_DIR="$ROOT_DIR/Patient-Logistics-Backend"

if ! command -v docker >/dev/null 2>&1; then
  echo "Error: Docker is not installed. Please install Docker Desktop."
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "Error: Docker Desktop is not running. Please start Docker first."
  exit 1
fi

if [ ! -f "$DOCKER_DIR/.env" ]; then
  cp "$DOCKER_DIR/.env.example" "$DOCKER_DIR/.env"
fi

# Load DB variables
set -a
source "$DOCKER_DIR/.env"
set +a

echo "Starting PostgreSQL container (hts-postgres)..."
cd "$DOCKER_DIR"
docker compose --env-file .env up -d

echo "Waiting for PostgreSQL to accept connections..."
until docker exec hts-postgres pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB" >/dev/null 2>&1; do
  sleep 1
done
echo "✓ PostgreSQL is ready on localhost:${POSTGRES_PORT}"

# Connect Patient-Logistics-Backend to the Docker PostgreSQL database
DB_URL="postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@localhost:${POSTGRES_PORT}/${POSTGRES_DB}?schema=public"
if [ -d "$BACKEND_DIR" ]; then
  if [ ! -f "$BACKEND_DIR/.env" ]; then
    cat > "$BACKEND_DIR/.env" <<EOF
DATABASE_URL="${DB_URL}"
DIRECT_URL="${DB_URL}"
JWT_SECRET="medihack-mch-super-secret-jwt-key"
PORT=3000
EOF
    echo "✓ Created Patient-Logistics-Backend/.env pointing to Docker Postgres"
  fi

  if [ -d "$BACKEND_DIR/node_modules" ]; then
    echo "Pushing Prisma schema and seeding MCH data..."
    (cd "$BACKEND_DIR" && npx prisma generate && npx prisma db push --accept-data-loss && npm run prisma:seed)
  else
    echo "! Run ./HTS-infra/requirement_setup/setup-mac.sh first to install backend dependencies & push schema."
  fi
fi

echo ""
echo "===================================================="
echo "  PostgreSQL Database Connected & Ready!"
echo "  Connection: ${DB_URL}"
echo "  Stop DB   : ./HTS-infra/docker_setup/stop-db-mac.sh"
echo "===================================================="
