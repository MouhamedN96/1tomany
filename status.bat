@echo off
REM MCP Hub - Status Check Script
REM ===========================================

echo.
echo =====================================
echo   MCP Unified Hub - Status
echo =====================================
echo.

echo Container Status:
echo -----------------
docker-compose ps

echo.
echo.
echo Gateway Health Check:
echo ---------------------
curl -s http://localhost:3100/health

echo.
echo.
echo MindsDB Status:
echo ---------------
curl -s http://localhost:47334/api/status

echo.
echo.
echo Available MCP Tools:
echo -------------------
curl -s http://localhost:3100/tools

echo.
pause
