@echo off
REM MCP Hub - Start Script for Windows
REM ===========================================

echo.
echo =====================================
echo   MCP Unified Hub - Startup
echo =====================================
echo.

REM Check if Docker is running
docker info >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Docker is not running!
    echo Please start Docker Desktop and try again.
    pause
    exit /b 1
)

echo [OK] Docker is running

REM Check if .env file exists
if not exist ".env" (
    echo.
    echo [WARNING] .env file not found!
    echo Creating .env from template...
    copy .env.template .env
    echo.
    echo [ACTION REQUIRED] Please edit .env file and add your API keys
    echo Press any key to open .env in notepad...
    pause
    notepad .env
)

echo.
echo Starting MCP Hub services...
echo.

docker-compose up -d

if %ERRORLEVEL% EQU 0 (
    echo.
    echo =====================================
    echo   MCP Hub Started Successfully!
    echo =====================================
    echo.
    echo Services:
    echo   - MCP Gateway: http://localhost:3100
    echo   - MindsDB:     http://localhost:47334
    echo   - PostgreSQL:  localhost:5432
    echo   - MongoDB:     localhost:27017
    echo   - Redis:       localhost:6379
    echo   - Prometheus:  http://localhost:9090
    echo.
    echo Check status: docker-compose ps
    echo View logs:    docker-compose logs -f
    echo.
    pause
) else (
    echo.
    echo [ERROR] Failed to start MCP Hub
    echo Check the error messages above
    pause
    exit /b 1
)
