@echo off
setlocal

REM ==============================================================================
REM HTS-infra — Windows PostgreSQL Docker Setup & Backend DB Connection
REM ==============================================================================

set "DOCKER_DIR=%~dp0"
for %%I in ("%DOCKER_DIR%..\..") do set "ROOT_DIR=%%~fI"
set "BACKEND_DIR=%ROOT_DIR%\Patient-Logistics-Backend"

where docker >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Docker is not installed. Please install Docker Desktop for Windows.
  pause
  exit /b 1
)

docker info >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Docker Desktop is not running. Please start Docker Desktop first.
  pause
  exit /b 1
)

if not exist "%DOCKER_DIR%.env" (
  copy /Y "%DOCKER_DIR%.env.example" "%DOCKER_DIR%.env" >nul
)

echo Starting PostgreSQL container ^(hts-postgres^)...
pushd "%DOCKER_DIR%"
docker compose --env-file .env up -d
if errorlevel 1 (
  popd
  echo [ERROR] Failed to start PostgreSQL container.
  pause
  exit /b 1
)
popd

echo Waiting for PostgreSQL to accept connections...
:wait_pg
docker exec hts-postgres pg_isready -U postgres -d patient_logistics >nul 2>nul
if errorlevel 1 (
  timeout /t 1 /nobreak >nul
  goto wait_pg
)
echo PostgreSQL is ready on localhost:5432

if exist "%BACKEND_DIR%" (
  if not exist "%BACKEND_DIR%\.env" (
    (
      echo DATABASE_URL="postgresql://postgres:postgres@localhost:5432/patient_logistics?schema=public"
      echo DIRECT_URL="postgresql://postgres:postgres@localhost:5432/patient_logistics?schema=public"
      echo JWT_SECRET="medihack-mch-super-secret-jwt-key"
      echo PORT=3000
    )>"%BACKEND_DIR%\.env"
    echo Created Patient-Logistics-Backend\.env pointing to Docker Postgres
  )

  if exist "%BACKEND_DIR%\node_modules" (
    echo Pushing Prisma schema and seeding MCH data...
    pushd "%BACKEND_DIR%"
    call npx prisma generate
    call npx prisma db push --accept-data-loss
    call npm run prisma:seed
    popd
  ) else (
    echo [INFO] Run HTS-infra\requirement_setup\setup-windows.bat first to install backend dependencies.
  )
)

echo.
echo ====================================================
echo   PostgreSQL Database Connected ^& Ready!
echo   URL     : postgresql://postgres:postgres@localhost:5432/patient_logistics
echo   Stop DB : HTS-infra\docker_setup\stop-db-windows.bat
echo ====================================================
pause
