# Cloudflare Deployment Guide

Deploy MCP Hub with Cloudflare Tunnel for secure, zero-trust access.

## Benefits of Cloudflare Tunnel

- No open ports required
- Built-in DDoS protection
- Free SSL certificates
- Global CDN
- Access control and authentication
- No need for public IP

## Prerequisites

1. Cloudflare account
2. Domain added to Cloudflare
3. Server with Docker installed (any cloud provider or even home server)

## Step 1: Install Cloudflare Tunnel

On your server:

```bash
# Download cloudflared
wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
sudo dpkg -i cloudflared-linux-amd64.deb

# Login to Cloudflare
cloudflared tunnel login
```

## Step 2: Create Tunnel

```bash
# Create a tunnel
cloudflared tunnel create mcp-hub

# Copy the tunnel credentials
# File location: ~/.cloudflared/<TUNNEL-ID>.json
```

## Step 3: Configure DNS

```bash
# Route your domain through the tunnel
cloudflared tunnel route dns mcp-hub mcp.yourdomain.com
```

## Step 4: Create Tunnel Config

Create `~/.cloudflared/config.yml`:

```yaml
tunnel: <TUNNEL-ID>
credentials-file: /root/.cloudflared/<TUNNEL-ID>.json

ingress:
  # MCP Gateway
  - hostname: mcp.yourdomain.com
    service: http://localhost:3100
    originRequest:
      noTLSVerify: true
      connectTimeout: 60s
      http2Origin: true

  # MindsDB (optional, for direct access)
  - hostname: mindsdb.yourdomain.com
    service: http://localhost:47334

  # Prometheus (monitoring)
  - hostname: monitoring.yourdomain.com
    service: http://localhost:9090

  # Catch-all rule (required)
  - service: http_status:404
```

## Step 5: Add to Docker Compose

Add Cloudflare Tunnel to `docker-compose.prod.yml`:

```yaml
services:
  cloudflared:
    image: cloudflare/cloudflared:latest
    container_name: cloudflared
    command: tunnel --no-autoupdate run
    volumes:
      - ~/.cloudflared:/etc/cloudflared
    environment:
      - TUNNEL_TOKEN=${CLOUDFLARE_TUNNEL_TOKEN}
    restart: always
    network_mode: host
```

## Step 6: Deploy MCP Hub

```bash
# Clone/upload MCP Hub files
cd /opt/mcp-hub

# Configure environment
cp .env.template .env
nano .env

# Start with Cloudflare tunnel
docker-compose -f docker-compose.prod.yml up -d
```

## Step 7: Start Tunnel

```bash
# As a service
sudo cloudflared service install
sudo systemctl start cloudflared
sudo systemctl enable cloudflared

# Or with Docker (preferred)
docker-compose up -d cloudflared
```

## Access Control (Optional)

Add Cloudflare Access for authentication:

```bash
# In Cloudflare Dashboard:
# 1. Go to Zero Trust > Access > Applications
# 2. Add application:
#    - Domain: mcp.yourdomain.com
#    - Type: Self-hosted
# 3. Add access policy:
#    - Email domain: yourdomain.com
#    - Or specific emails
```

## Firewall Rules

Since using Cloudflare Tunnel, you can block all inbound traffic:

```bash
# UFW
sudo ufw default deny incoming
sudo ufw allow ssh
sudo ufw enable

# No need to open ports 80/443!
```

## Verification

```bash
# Test locally
curl http://localhost:3100/health

# Test through Cloudflare
curl https://mcp.yourdomain.com/health
```

## Connect from IDE

```bash
# Use your Cloudflare domain
claude mcp add --transport http mcp-hub https://mcp.yourdomain.com/mcp
```

## Monitoring

View tunnel status:

```bash
cloudflared tunnel info mcp-hub
```

In Cloudflare Dashboard:
- Zero Trust > Networks > Tunnels
- View traffic, health, and metrics

## Cost

- Cloudflare Tunnel: **FREE**
- Cloudflare Access: Free for up to 50 users
- Server costs only (any provider, any size)

## Alternative: Cloudflare Workers

For truly serverless, deploy as Cloudflare Worker:

```javascript
// worker.js
export default {
  async fetch(request) {
    const url = new URL(request.url);

    // Proxy to your MCP Hub
    const upstreamUrl = 'http://your-server:3100' + url.pathname;

    return fetch(upstreamUrl, {
      method: request.method,
      headers: request.headers,
      body: request.body
    });
  }
}
```

Deploy:
```bash
wrangler publish
```

## Troubleshooting

### Tunnel not connecting
```bash
# Check logs
docker-compose logs cloudflared

# Verify DNS
nslookup mcp.yourdomain.com
```

### 502 Bad Gateway
- Ensure MCP Gateway is running
- Check service URLs in config.yml
- Verify network connectivity

### Connection timeout
- Increase `connectTimeout` in config.yml
- Check Docker resource limits

## Security Best Practices

1. Use Cloudflare Access for authentication
2. Enable IP restrictions if needed
3. Rotate API keys regularly
4. Monitor access logs
5. Set up rate limiting in Cloudflare
6. Enable Bot Fight Mode

## Backup & Disaster Recovery

Tunnel configuration is in Cloudflare cloud, so:

1. Server dies? Spin up new one, same tunnel
2. No downtime for DNS propagation
3. Easy to move between providers
4. Instant failover with multiple origins

---

**Cloudflare Tunnel = Easiest, most secure deployment option**
