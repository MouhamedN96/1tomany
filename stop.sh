#!/bin/bash
# MCP Hub - Stop Script for Linux/Mac
# ===========================================

echo ""
echo "====================================="
echo "  MCP Unified Hub - Shutdown"
echo "====================================="
echo ""

echo "Stopping all MCP Hub services..."
echo ""

docker-compose down

if [ $? -eq 0 ]; then
    echo ""
    echo "[OK] MCP Hub stopped successfully"
    echo ""
else
    echo ""
    echo "[ERROR] Failed to stop MCP Hub"
    echo ""
    exit 1
fi
