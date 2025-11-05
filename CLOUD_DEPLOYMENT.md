# Cloud Deployment Guide - MCP Unified Hub

Complete guide for deploying MCP Hub to production cloud environments.

## Quick Decision Matrix

| Provider | Best For | Cost | Setup Time | Security |
|----------|----------|------|------------|----------|
| **Cloudflare Tunnel** | Home server, any cloud | Free tunnel + server | 15 min | Excellent |
| **Digital Ocean** | Simple deployment | $24+/month | 30 min | Good |
| **AWS** | Enterprise, scaling | Variable | 1-2 hours | Excellent |
| **Any VPS** | Budget, control | $5+/month | 20 min | DIY |

## Option 1: Cloudflare Tunnel (Recommended)

**Why Choose This:**
- ✅ Free tunnel (no bandwidth limits)
- ✅ Works with ANY server (even home)
- ✅ Built-in DDoS protection
- ✅ Zero-trust security
- ✅ No port forwarding needed
- ✅ Automatic HTTPS

**Steps:**

### 1. Prepare Your Server

Any cloud provider or even your own hardware:

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

### 2. Install Cloudflare Tunnel

```bash
wget https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
sudo dpkg -i cloudflared-linux-amd64.deb
cloudflared tunnel login
```

### 3. Create Tunnel

```bash
# Create tunnel
cloudflared tunnel create mcp-hub

# Note the Tunnel ID from output
# Example: Created tunnel mcp-hub with id 12345-67890-abcdef
```

### 4. Configure DNS

```bash
# Route domain to tunnel
cloudflared tunnel route dns mcp-hub mcp.yourdomain.com
```

### 5. Deploy MCP Hub

```bash
# Clone/copy MCP Hub
cd /opt
git clone <your-repo> mcp-hub  # or upload files
cd mcp-hub

# Configure
cp .env.production.template .env
nano .env  # Add your API keys and passwords

# Create Cloudflare config
mkdir -p ~/.cloudflared
cat > ~/.cloudflared/config.yml << EOF
tunnel: YOUR_TUNNEL_ID_HERE
credentials-file: /root/.cloudflared/YOUR_TUNNEL_ID_HERE.json

ingress:
  - hostname: mcp.yourdomain.com
    service: http://localhost:3100
  - service: http_status:404
EOF

# Start services
docker-compose -f docker-compose.prod.yml up -d

# Start tunnel
sudo cloudflared service install
sudo systemctl start cloudflared
```

### 6. Test

```bash
curl https://mcp.yourdomain.com/health
```

**Done! Your MCP Hub is live at https://mcp.yourdomain.com**

---

## Option 2: Digital Ocean Droplet

**Why Choose This:**
- Simple, reliable
- Predictable pricing
- Good documentation
- Fast deployment

### Automated Deployment

```bash
cd deploy
chmod +x digitalocean-deploy.sh
./digitalocean-deploy.sh mcp.yourdomain.com s-2vcpu-4gb nyc3
```

Follow the on-screen instructions.

### Manual Deployment

1. **Create Droplet** (Web UI or doctl)
   - Image: Ubuntu 22.04 LTS with Docker
   - Size: 2 vCPU, 4GB RAM minimum
   - Datacenter: Closest to your users

2. **SSH into droplet**
   ```bash
   ssh root@your_droplet_ip
   ```

3. **Setup MCP Hub**
   ```bash
   cd /opt
   git clone <your-repo> mcp-hub
   cd mcp-hub
   cp .env.production.template .env
   nano .env
   ```

4. **Configure Domain**
   ```bash
   export DOMAIN_NAME=mcp.yourdomain.com
   envsubst < nginx/conf.d/mcp-hub.conf > nginx/conf.d/default.conf
   ```

5. **Get SSL Certificate**
   ```bash
   docker-compose -f docker-compose.prod.yml run --rm certbot certonly \
     --webroot --webroot-path=/var/www/certbot \
     -d mcp.yourdomain.com \
     --email your@email.com \
     --agree-tos --no-eff-email
   ```

6. **Start Services**
   ```bash
   docker-compose -f docker-compose.prod.yml up -d
   ```

7. **Setup Firewall**
   ```bash
   ufw allow ssh
   ufw allow http
   ufw allow https
   ufw enable
   ```

---

## Option 3: AWS (Advanced)

For AWS deployment with auto-scaling, load balancing, and RDS:

### Using AWS ECS Fargate

1. **Prepare Infrastructure**
   ```bash
   # Install AWS CLI and Terraform
   # Deploy using Terraform (provide if needed)
   ```

2. **Use AWS Services**
   - ECS Fargate for containers
   - RDS for PostgreSQL
   - DocumentDB for MongoDB
   - ElastiCache for Redis
   - ALB for load balancing
   - Route 53 for DNS
   - ACM for SSL certificates

---

## Post-Deployment Checklist

### Security

- [ ] Change all default passwords in `.env`
- [ ] Set up firewall rules
- [ ] Configure fail2ban for SSH protection
- [ ] Enable 2FA on cloud provider account
- [ ] Restrict database access to localhost
- [ ] Set up API key authentication (optional)
- [ ] Review nginx security headers
- [ ] Enable Cloudflare WAF (if using CF)

### Monitoring

- [ ] Access Prometheus at https://your-domain/prometheus (if exposed)
- [ ] Set up alerts for:
  - High CPU/memory usage
  - Service down
  - Disk space low
- [ ] Configure log aggregation
- [ ] Set up uptime monitoring (UptimeRobot, etc.)

### Backups

- [ ] Configure S3 bucket for backups
- [ ] Set up automated backup cron job:
  ```bash
  crontab -e
  # Add: 0 2 * * * cd /opt/mcp-hub && docker-compose -f docker-compose.prod.yml run --rm backup
  ```
- [ ] Test backup restoration
- [ ] Document backup locations

### Performance

- [ ] Configure Docker resource limits
- [ ] Set up Redis caching
- [ ] Enable nginx caching
- [ ] Configure CDN (Cloudflare)
- [ ] Optimize database queries
- [ ] Set up horizontal scaling (if needed)

### Maintenance

- [ ] Document access credentials (use password manager)
- [ ] Set up automated updates:
  ```bash
  # Unattended upgrades for Ubuntu
  sudo apt install unattended-upgrades
  sudo dpkg-reconfigure --priority=low unattended-upgrades
  ```
- [ ] Create runbook for common issues
- [ ] Schedule regular security audits

---

## Updating Production

### Zero-Downtime Update

```bash
cd /opt/mcp-hub
git pull  # or upload new files

# Rebuild and update
docker-compose -f docker-compose.prod.yml build
docker-compose -f docker-compose.prod.yml up -d --no-deps --build mcp-unified-gateway

# Check health
curl https://your-domain/health
```

### Rollback

```bash
# Rollback to previous version
git reset --hard previous_commit
docker-compose -f docker-compose.prod.yml up -d --build
```

---

## Scaling Strategies

### Vertical Scaling (Single Server)

Upgrade server resources:
- Digital Ocean: Resize droplet
- AWS: Change instance type
- Update Docker resource limits

### Horizontal Scaling (Multiple Servers)

1. **Use Load Balancer**
   - Deploy multiple MCP Gateway instances
   - Use nginx/ALB for load balancing

2. **Separate Database Tier**
   - Move PostgreSQL to managed service (RDS)
   - Move MongoDB to Atlas
   - Move Redis to ElastiCache

3. **Example Architecture:**
   ```
   Cloudflare → Load Balancer → [MCP Gateway 1, 2, 3]
                                        ↓
                               [RDS, Atlas, ElastiCache]
   ```

---

## Cost Estimates

### Cloudflare Tunnel + Small VPS
- Cloudflare Tunnel: **FREE**
- Contabo VPS (4 vCPU, 8GB): **$6/month**
- **Total: ~$6/month**

### Digital Ocean
- Droplet (2 vCPU, 4GB): **$24/month**
- Managed PostgreSQL (optional): +$15/month
- **Total: $24-39/month**

### AWS (Light Usage)
- ECS Fargate: ~$30/month
- RDS t3.micro: ~$15/month
- ElastiCache: ~$15/month
- Data transfer: ~$5/month
- **Total: ~$65/month**

---

## Troubleshooting

### Service Won't Start

```bash
# Check logs
docker-compose -f docker-compose.prod.yml logs -f

# Check specific service
docker-compose -f docker-compose.prod.yml logs mcp-gateway

# Restart service
docker-compose -f docker-compose.prod.yml restart mcp-gateway
```

### SSL Certificate Issues

```bash
# Renew manually
docker-compose -f docker-compose.prod.yml run --rm certbot renew

# Check certificate expiry
echo | openssl s_client -servername mcp.yourdomain.com -connect mcp.yourdomain.com:443 2>/dev/null | openssl x509 -noout -dates
```

### High Memory Usage

```bash
# Check container stats
docker stats

# Set memory limits in docker-compose.prod.yml
deploy:
  resources:
    limits:
      memory: 2G
```

### Database Connection Issues

```bash
# Test from gateway container
docker-compose exec mcp-gateway sh
nc -zv postgres 5432
nc -zv mongodb 27017
```

---

## Support & Resources

- **Documentation:** See README.md
- **Issues:** GitHub Issues
- **Community:** GitHub Discussions
- **Monitoring:** https://your-domain/prometheus

---

## Next Steps After Deployment

1. Connect your IDE:
   ```bash
   claude mcp add --transport http mcp-hub https://mcp.yourdomain.com/mcp
   ```

2. Test with the query agent:
   ```bash
   npm install -g ./agent
   mcp-agent
   ```

3. Monitor performance at Prometheus

4. Set up automated backups

5. Enjoy your production MCP Hub! 🚀
