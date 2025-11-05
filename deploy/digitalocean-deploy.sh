#!/bin/bash
# ============================================
# Digital Ocean Deployment Script
# ============================================

set -e

echo "=================================="
echo "MCP Hub - Digital Ocean Deployment"
echo "=================================="
echo ""

# Configuration
DOMAIN=${1:-""}
DROPLET_SIZE=${2:-"s-2vcpu-4gb"}  # $24/month
REGION=${3:-"nyc3"}

if [ -z "$DOMAIN" ]; then
    echo "Usage: $0 <domain> [droplet-size] [region]"
    echo ""
    echo "Example: $0 mcp.yourdomain.com s-4vcpu-8gb sfo3"
    echo ""
    echo "Common droplet sizes:"
    echo "  s-2vcpu-4gb  - 2 vCPU, 4GB RAM ($24/month)"
    echo "  s-4vcpu-8gb  - 4 vCPU, 8GB RAM ($48/month)"
    echo "  s-8vcpu-16gb - 8 vCPU, 16GB RAM ($96/month)"
    exit 1
fi

# Check if doctl is installed
if ! command -v doctl &> /dev/null; then
    echo "Error: doctl is not installed"
    echo "Install from: https://docs.digitalocean.com/reference/doctl/how-to/install/"
    exit 1
fi

# Check authentication
if ! doctl account get &> /dev/null; then
    echo "Error: doctl not authenticated"
    echo "Run: doctl auth init"
    exit 1
fi

echo "Creating Digital Ocean Droplet..."
echo "Domain: $DOMAIN"
echo "Size: $DROPLET_SIZE"
echo "Region: $REGION"
echo ""

# Create droplet
DROPLET_NAME="mcp-hub-$(date +%s)"

DROPLET_ID=$(doctl compute droplet create $DROPLET_NAME \
    --image docker-20-04 \
    --size $DROPLET_SIZE \
    --region $REGION \
    --ssh-keys $(doctl compute ssh-key list --format ID --no-header | head -n1) \
    --tag-names mcp-hub,production \
    --enable-monitoring \
    --enable-ipv6 \
    --wait \
    --format ID \
    --no-header)

echo "Droplet created: $DROPLET_ID"

# Get droplet IP
DROPLET_IP=$(doctl compute droplet get $DROPLET_ID --format PublicIPv4 --no-header)
echo "Droplet IP: $DROPLET_IP"
echo ""

# Update DNS (if domain is in Digital Ocean)
echo "Setting up DNS..."
DOMAIN_ROOT=$(echo $DOMAIN | rev | cut -d'.' -f1,2 | rev)
if doctl compute domain get $DOMAIN_ROOT &> /dev/null; then
    doctl compute domain records create $DOMAIN_ROOT \
        --record-type A \
        --record-name $(echo $DOMAIN | cut -d'.' -f1) \
        --record-data $DROPLET_IP \
        --record-ttl 300
    echo "DNS A record created"
else
    echo "Domain not found in Digital Ocean DNS"
    echo "Please manually create an A record:"
    echo "  Host: $DOMAIN"
    echo "  Points to: $DROPLET_IP"
fi

echo ""
echo "Waiting for SSH to be ready..."
sleep 30

# Create deployment script
cat > /tmp/deploy-mcp.sh << 'DEPLOY_SCRIPT'
#!/bin/bash
set -e

echo "Installing dependencies..."
apt-get update
apt-get install -y git curl wget nano

# Install Docker Compose
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" \
    -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Clone or upload MCP Hub
mkdir -p /opt/mcp-hub
cd /opt/mcp-hub

echo "Please upload your MCP Hub files to /opt/mcp-hub"
echo "Or clone from your repository"

# Firewall setup
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh
ufw allow http
ufw allow https
ufw --force enable

echo "Server setup complete!"
DEPLOY_SCRIPT

# Copy deployment script to droplet
scp -o StrictHostKeyChecking=no /tmp/deploy-mcp.sh root@$DROPLET_IP:/tmp/
ssh -o StrictHostKeyChecking=no root@$DROPLET_IP 'bash /tmp/deploy-mcp.sh'

echo ""
echo "=================================="
echo "Deployment Complete!"
echo "=================================="
echo ""
echo "Next steps:"
echo "1. Copy your MCP Hub files to the server:"
echo "   scp -r ../mcp-hub root@$DROPLET_IP:/opt/mcp-hub"
echo ""
echo "2. SSH into the server:"
echo "   ssh root@$DROPLET_IP"
echo ""
echo "3. Configure environment:"
echo "   cd /opt/mcp-hub"
echo "   cp .env.template .env"
echo "   nano .env"
echo ""
echo "4. Update domain in nginx config:"
echo "   export DOMAIN_NAME=$DOMAIN"
echo "   envsubst < nginx/conf.d/mcp-hub.conf > nginx/conf.d/default.conf"
echo ""
echo "5. Get SSL certificate:"
echo "   docker-compose -f docker-compose.prod.yml run --rm certbot certonly \\"
echo "     --webroot --webroot-path=/var/www/certbot \\"
echo "     -d $DOMAIN --email your@email.com --agree-tos --no-eff-email"
echo ""
echo "6. Start services:"
echo "   docker-compose -f docker-compose.prod.yml up -d"
echo ""
echo "Your MCP Hub will be available at: https://$DOMAIN"
echo ""
