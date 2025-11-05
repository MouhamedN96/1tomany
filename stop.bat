@echo off
REM MCP Hub - Stop Script for Windows
REM ===========================================

echo.
echo =====================================
echo   MCP Unified Hub - Shutdown
echo =====================================
echo.

echo Stopping all MCP Hub services...
echo.

docker-compose down

if %ERRORLEVEL% EQU 0 (
    echo.
    echo [OK] MCP Hub stopped successfully
    echo.
) else (
    echo.
    echo [ERROR] Failed to stop MCP Hub
    echo.
)

pause
