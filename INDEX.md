# MCP Unified Hub - Complete Index

**Your all-in-one, production-ready MCP server platform**

## 🚀 Quick Navigation

### Getting Started (5 minutes)
1. **[QUICKSTART.md](QUICKSTART.md)** - Get running locally in 5 minutes
2. **[README.md](README.md)** - Full documentation and features

### Deployment (15-30 minutes)
1. **[CLOUD_DEPLOYMENT.md](CLOUD_DEPLOYMENT.md)** - Complete production deployment guide
2. **[deploy/cloudflare-deploy.md](deploy/cloudflare-deploy.md)** - Cloudflare Tunnel setup (FREE!)
3. **[deploy/digitalocean-deploy.sh](deploy/digitalocean-deploy.sh)** - Automated Digital Ocean deployment

### IDE Integration
1. **[IDE_CONNECTIONS.md](IDE_CONNECTIONS.md)** - Connect from any IDE or platform

---

## 📁 Project Structure

```
mcp-hub/
│
├── 📘 Documentation
│   ├── INDEX.md (this file)              - Project navigation
│   ├── README.md                          - Main documentation
│   ├── QUICKSTART.md                      - 5-minute setup
│   ├── CLOUD_DEPLOYMENT.md                - Production deployment
│   └── IDE_CONNECTIONS.md                 - IDE integration guide
│
├── 🐳 Docker Configuration
│   ├── docker-compose.yml                 - Development setup
│   ├── docker-compose.prod.yml            - Production setup
│   ├── docker-compose.override.yml.example - Customization template
│   └── .env.template / .env.production.template
│
├── 🌐 Gateway (Core MCP Server)
│   ├── gateway/
│   │   ├── server.js                      - Main gateway server
│   │   ├── Dockerfile                     - Gateway container
│   │   ├── package.json                   - Dependencies
│   │   ├── healthcheck.js                 - Health monitoring
│   │   └── handlers/                      - MCP service handlers
│   │       ├── base.js                    - Base handler class
│   │       ├── notion.js                  - Notion integration
│   │       ├── mongodb.js                 - MongoDB integration
│   │       ├── index.js                   - Handler registry
│   │       └── README.md                  - Handler development guide
│
├── 🤖 Query Agent
│   └── agent/
│       ├── mcp-agent.js                   - Interactive CLI agent
│       └── package.json                   - Agent dependencies
│
├── 🔒 Security & Reverse Proxy
│   └── nginx/
│       ├── nginx.conf                     - Main nginx config
│       └── conf.d/
│           └── mcp-hub.conf               - Site configuration with SSL
│
├── 📊 Monitoring
│   └── config/
│       └── prometheus.yml                 - Metrics configuration
│
├── 💾 Backup & Recovery
│   └── scripts/
│       ├── backup.sh                      - Automated backup script
│       └── restore.sh                     - Recovery script
│
├── 🚢 Deployment Scripts
│   └── deploy/
│       ├── digitalocean-deploy.sh         - Automated DO deployment
│       └── cloudflare-deploy.md           - Cloudflare setup guide
│
└── 🛠️ Management Scripts
    ├── start.bat / start.sh               - Start MCP Hub
    ├── stop.bat / stop.sh                 - Stop MCP Hub
    └── status.bat                         - Check status
```

---

## 🎯 Usage Scenarios

### Scenario 1: Local Development
**Goal:** Test MCP integrations on your laptop

1. Read: [QUICKSTART.md](QUICKSTART.md)
2. Run: `start.bat` (Windows) or `./start.sh` (Mac/Linux)
3. Connect: `claude mcp add --transport http mcp-hub http://localhost:3100/mcp`

**Time: 5 minutes**

---

### Scenario 2: Cloud Production Deployment
**Goal:** Deploy to production with SSL and monitoring

**Option A: Cloudflare Tunnel (Recommended - FREE)**
1. Read: [deploy/cloudflare-deploy.md](deploy/cloudflare-deploy.md)
2. Setup tunnel and deploy
3. Access: `https://mcp.yourdomain.com`

**Time: 15 minutes**

**Option B: Digital Ocean**
1. Read: [CLOUD_DEPLOYMENT.md](CLOUD_DEPLOYMENT.md)
2. Run: `./deploy/digitalocean-deploy.sh mcp.yourdomain.com`
3. Follow setup wizard

**Time: 30 minutes**

---

### Scenario 3: Multi-IDE Setup
**Goal:** Connect from Claude Code, VSCode, Cursor, etc.

1. Read: [IDE_CONNECTIONS.md](IDE_CONNECTIONS.md)
2. Choose your IDE section
3. Add configuration
4. Test connection

**Time: 5 minutes per IDE**

---

### Scenario 4: Query Without IDE
**Goal:** Use MCP Hub from command line

1. Install agent:
   ```bash
   cd agent
   npm install
   npm link
   ```

2. Run interactive agent:
   ```bash
   mcp-agent
   ```

3. Query naturally:
   ```
   mcp> search notion for project notes
   mcp> check health
   mcp> list tools
   ```

---

## 🔧 Configuration

### Environment Files

| File | Purpose | When to Use |
|------|---------|-------------|
| `.env.template` | Local development template | Copy to `.env` for local dev |
| `.env.production.template` | Production template | Copy to `.env` for cloud deployment |

### Docker Compose Files

| File | Purpose | Command |
|------|---------|---------|
| `docker-compose.yml` | Development | `docker-compose up -d` |
| `docker-compose.prod.yml` | Production | `docker-compose -f docker-compose.prod.yml up -d` |
| `docker-compose.override.yml` | Custom overrides | Auto-loaded if exists |

---

## 🌟 Key Features

### 25+ Service Integrations
✅ Notion, MongoDB, PostgreSQL, Neon, Redis
✅ Stripe, Playwright, Apify, AWS, Kubernetes
✅ Discord, Google Maps, Hugging Face, LinkedIn
✅ Reddit, Obsidian, Postman, Heroku, Docker
✅ Filesystem, Memory, LLM Text, OCR, and more...

### Production-Ready
✅ SSL/TLS with Let's Encrypt
✅ Nginx reverse proxy
✅ Automated backups
✅ Prometheus monitoring
✅ Health checks
✅ Resource limits
✅ Security hardening

### Developer-Friendly
✅ Single command startup
✅ Hot reload in development
✅ Interactive query agent
✅ Comprehensive documentation
✅ Extensible handler system
✅ Multi-IDE support

---

## 📊 Service Endpoints

### Local Development
- MCP Gateway: http://localhost:3100
- MindsDB: http://localhost:47334
- PostgreSQL: localhost:5432
- MongoDB: localhost:27017
- Redis: localhost:6379
- Prometheus: http://localhost:9090

### Production (with domain)
- MCP Gateway: https://mcp.yourdomain.com
- Health Check: https://mcp.yourdomain.com/health
- Available Tools: https://mcp.yourdomain.com/tools
- MindsDB: https://mcp.yourdomain.com/mindsdb/

---

## 🛠️ Common Tasks

### Daily Operations

```bash
# Start services
./start.sh

# Check status
docker-compose ps

# View logs
docker-compose logs -f

# Stop services
./stop.sh

# Restart a service
docker-compose restart mcp-gateway
```

### Maintenance

```bash
# Update services
git pull
docker-compose up -d --build

# Backup data
docker-compose run --rm backup

# Restore from backup
docker-compose run --rm restore

# Check resource usage
docker stats
```

### Debugging

```bash
# Enter gateway container
docker-compose exec mcp-gateway sh

# Check gateway logs
docker-compose logs -f mcp-gateway

# Test database connection
docker-compose exec mcp-gateway nc -zv postgres 5432

# View all environment variables
docker-compose exec mcp-gateway env
```

---

## 🆘 Troubleshooting

### Quick Fixes

| Problem | Solution | Reference |
|---------|----------|-----------|
| Port already in use | Change port in docker-compose.yml | README.md |
| Service won't start | Check logs: `docker-compose logs [service]` | README.md |
| Can't connect from IDE | Verify gateway health: `curl localhost:3100/health` | IDE_CONNECTIONS.md |
| SSL certificate error | Renew cert: `docker-compose run --rm certbot renew` | CLOUD_DEPLOYMENT.md |
| High memory usage | Set resource limits in docker-compose.yml | CLOUD_DEPLOYMENT.md |

### Getting Help

1. Check relevant documentation file
2. Review logs: `docker-compose logs -f`
3. Search GitHub Issues
4. Ask in GitHub Discussions

---

## 🎓 Learning Path

### Beginner
1. ✅ Complete QUICKSTART.md
2. ✅ Connect one IDE
3. ✅ Try the query agent
4. ✅ Explore available tools

### Intermediate
1. ✅ Deploy to cloud (Cloudflare Tunnel)
2. ✅ Configure 5+ services
3. ✅ Set up monitoring
4. ✅ Implement backups

### Advanced
1. ✅ Create custom handler
2. ✅ Set up horizontal scaling
3. ✅ Implement CI/CD pipeline
4. ✅ Contribute to the project

---

## 📝 Next Steps

Based on what you want to do:

### I want to test locally
→ Start with [QUICKSTART.md](QUICKSTART.md)

### I want to deploy to production
→ Read [CLOUD_DEPLOYMENT.md](CLOUD_DEPLOYMENT.md)
→ Choose Cloudflare Tunnel for easiest setup

### I want to connect my IDE
→ Check [IDE_CONNECTIONS.md](IDE_CONNECTIONS.md)

### I want to add a new service
→ See [gateway/handlers/README.md](gateway/handlers/README.md)

### I want to contribute
→ Read README.md and create a PR

---

## 🏆 Best Practices

### Security
- ✅ Use strong passwords (change all defaults)
- ✅ Enable firewall
- ✅ Keep services updated
- ✅ Use Cloudflare WAF
- ✅ Restrict database access to localhost
- ✅ Enable API key authentication

### Performance
- ✅ Allocate sufficient RAM (4GB minimum)
- ✅ Enable Redis caching
- ✅ Use CDN (Cloudflare)
- ✅ Set resource limits
- ✅ Monitor with Prometheus

### Maintenance
- ✅ Automate backups (daily)
- ✅ Test restore procedure
- ✅ Monitor uptime
- ✅ Review logs regularly
- ✅ Keep documentation updated

---

## 📞 Support

- 📖 Documentation: All markdown files in this repo
- 🐛 Bug Reports: GitHub Issues
- 💬 Questions: GitHub Discussions
- 🤝 Contributing: Pull Requests welcome!

---

**Built with ❤️ using MindsDB and Model Context Protocol**

**MCP Unified Hub** - One endpoint to rule them all! 🚀
