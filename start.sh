#!/bin/bash
# MCP Hub - Start Script for Linux/Mac
# ===========================================

echo ""
echo "====================================="
echo "  MCP Unified Hub - Startup"
echo "====================================="
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "[ERROR] Docker is not running!"
    echo "Please start Docker and try again."
    exit 1
fi

echo "[OK] Docker is running"

# Check if .env file exists
if [ ! -f ".env" ]; then
    echo ""
    echo "[WARNING] .env file not found!"
    echo "Creating .env from template..."
    cp .env.template .env
    echo ""
    echo "[ACTION REQUIRED] Please edit .env file and add your API keys"
    echo "Opening .env in your default editor..."
    ${EDITOR:-nano} .env
fi

echo ""
echo "Starting MCP Hub services..."
echo ""

docker-compose up -d

if [ $? -eq 0 ]; then
    echo ""
    echo "====================================="
    echo "  MCP Hub Started Successfully!"
    echo "====================================="
    echo ""
    echo "Services:"
    echo "  - MCP Gateway: http://localhost:3100"
    echo "  - MindsDB:     http://localhost:47334"
    echo "  - PostgreSQL:  localhost:5432"
    echo "  - MongoDB:     localhost:27017"
    echo "  - Redis:       localhost:6379"
    echo "  - Prometheus:  http://localhost:9090"
    echo ""
    echo "Check status: docker-compose ps"
    echo "View logs:    docker-compose logs -f"
    echo ""
else
    echo ""
    echo "[ERROR] Failed to start MCP Hub"
    echo "Check the error messages above"
    exit 1
fi
