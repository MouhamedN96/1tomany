#!/bin/bash
# ============================================
# MCP Hub - One-Command Installer
# ============================================

set -e

echo ""
echo "╔════════════════════════════════════════╗"
echo "║   MCP Unified Hub - Installer          ║"
echo "╚════════════════════════════════════════╝"
echo ""

# Detect OS
OS="unknown"
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="linux"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    OS="mac"
else
    echo "Unsupported OS: $OSTYPE"
    exit 1
fi

echo "Detected OS: $OS"
echo ""

# Check prerequisites
echo "Checking prerequisites..."

# Check Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker not found"
    echo ""
    echo "Install Docker:"
    if [ "$OS" == "mac" ]; then
        echo "  Download: https://www.docker.com/products/docker-desktop"
    else
        echo "  Run: curl -fsSL https://get.docker.com | sh"
    fi
    exit 1
fi
echo "✓ Docker installed"

# Check Docker running
if ! docker info &> /dev/null; then
    echo "❌ Docker not running"
    echo "Please start Docker Desktop and run this script again"
    exit 1
fi
echo "✓ Docker running"

# Check Docker Compose
if ! command -v docker-compose &> /dev/null; then
    echo "Installing Docker Compose..."
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
fi
echo "✓ Docker Compose ready"

echo ""
echo "All prerequisites met!"
echo ""

# Setup environment
if [ ! -f ".env" ]; then
    echo "Creating environment file..."
    cp .env.template .env
    echo "✓ Created .env from template"
    echo ""
    echo "⚠️  Please edit .env and add your API keys:"
    echo "   nano .env"
    echo ""
    read -p "Press Enter to edit .env now, or Ctrl+C to do it later..."
    ${EDITOR:-nano} .env
else
    echo "✓ .env already exists"
fi

echo ""
echo "Starting MCP Hub..."
echo ""

# Pull images
echo "Pulling Docker images (this may take a few minutes)..."
docker-compose pull

# Start services
docker-compose up -d

echo ""
echo "╔════════════════════════════════════════╗"
echo "║   Installation Complete! ✅             ║"
echo "╚════════════════════════════════════════╝"
echo ""
echo "MCP Hub is now running!"
echo ""
echo "Services:"
echo "  • MCP Gateway:  http://localhost:3100"
echo "  • MindsDB:      http://localhost:47334"
echo "  • PostgreSQL:   localhost:5432"
echo "  • MongoDB:      localhost:27017"
echo "  • Redis:        localhost:6379"
echo "  • Prometheus:   http://localhost:9090"
echo ""
echo "Next steps:"
echo "  1. Test health: curl http://localhost:3100/health"
echo "  2. Connect IDE: claude mcp add --transport http mcp-hub http://localhost:3100/mcp"
echo "  3. Try agent:   cd agent && npm install && npm link && mcp-agent"
echo ""
echo "Documentation:"
echo "  • Quick start:  cat QUICKSTART.md"
echo "  • Full guide:   cat INDEX.md"
echo "  • Cloud deploy: cat CLOUD_DEPLOYMENT.md"
echo ""
echo "Manage:"
echo "  • View logs:    docker-compose logs -f"
echo "  • Stop:         ./stop.sh"
echo "  • Restart:      docker-compose restart"
echo ""
echo "Happy coding! 🚀"
echo ""
