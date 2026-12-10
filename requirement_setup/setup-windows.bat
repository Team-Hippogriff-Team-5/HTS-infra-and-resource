@echo off
setlocal

REM ==============================================================================
REM HTS-infra — Windows Requirement Setup (.bat)
REM ==============================================================================

set "SETUP_DIR=%~dp0"
for %%I in ("%SETUP_DIR%..\..") do set "ROOT_DIR=%%~fI"

set "BACKEND_DIR=%ROOT_DIR%\Patient-Logistics-Backend"
set "DASHBOARD_DIR=%ROOT_DIR%\RTT-Dashboard"
set "MOBILE_DIR=%ROOT_DIR%\HTS-Mobile"

echo ====================================================
echo   HTS Requirement Setup ^(Windows^)
echo ====================================================

echo.
echo [1/4] Checking system requirements...
where node >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Node.js 20+ not found. Please install from https://nodejs.org
  pause
  exit /b 1
)
for /f "delims=" %%v in ('node -v') do echo   Node %%v detected
for /f "delims=" %%v in ('npm -v') do echo   npm %%v detected

echo.
echo [2/4] Setting up Patient-Logistics-Backend...
if exist "%BACKEND_DIR%" (
  if not exist "%BACKEND_DIR%\.env" (
    if exist "%BACKEND_DIR%\.env.example" copy /Y "%BACKEND_DIR%\.env.example" "%BACKEND_DIR%\.env" >nul
  )
  pushd "%BACKEND_DIR%"
  call npm install || exit /b 1
  call npx prisma generate || exit /b 1
  call npm run build || exit /b 1
  popd
  echo   Backend ready!
)

echo.
echo [3/4] Setting up RTT-Dashboard...
if exist "%DASHBOARD_DIR%" (
  if not exist "%DASHBOARD_DIR%\.env" (
    echo VITE_PUBLIC_BASE_API=http://localhost:3000/api>"%DASHBOARD_DIR%\.env"
  )
  pushd "%DASHBOARD_DIR%"
  call npm install || exit /b 1
  call npm run build || exit /b 1
  popd
  echo   Dashboard ready!
)

echo.
echo [4/4] Setting up HTS-Mobile ^(Expo^)...
if exist "%MOBILE_DIR%" (
  pushd "%MOBILE_DIR%"
  call npm install || exit /b 1
  popd
  echo   Mobile ready!
)

echo.
echo ====================================================
echo   All requirements installed!
echo   Next: HTS-infra\docker_setup\start-db-windows.bat
echo ====================================================
pause
