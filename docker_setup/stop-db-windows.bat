@echo off
setlocal
set "DOCKER_DIR=%~dp0"
pushd "%DOCKER_DIR%"
docker compose down
popd
echo PostgreSQL container stopped.
pause
