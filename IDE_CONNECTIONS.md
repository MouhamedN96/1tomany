# IDE & Platform Connection Guide

Complete guide to connecting MCP Unified Hub to various IDEs and coding platforms.

## Table of Contents
- [Claude Code](#claude-code)
- [VSCode](#vscode)
- [Cursor](#cursor)
- [Windsurf](#windsurf)
- [Cline Extension](#cline-extension)
- [Continue.dev](#continuedev)
- [Custom Integration](#custom-integration)

---

## Claude Code

### Method 1: CLI Command (Recommended)

```bash
claude mcp add --transport http mcp-hub http://localhost:3100/mcp
```

### Method 2: Project-Level Configuration

Create `.mcp.json` in your project root:

```json
{
  "mcpServers": {
    "unified-hub": {
      "transport": "http",
      "url": "http://localhost:3100/mcp",
      "description": "Unified MCP Hub with 25+ integrations"
    }
  }
}
```

### Method 3: User-Level Configuration

Add to your Claude Code user settings:

```bash
# Windows
%APPDATA%\claude\mcp-config.json

# Mac/Linux
~/.config/claude/mcp-config.json
```

```json
{
  "mcpServers": {
    "unified-hub": {
      "transport": "http",
      "url": "http://localhost:3100/mcp"
    }
  }
}
```

### Verify Connection

```bash
# List configured servers
claude mcp list

# Get server details
claude mcp get unified-hub

# Test connection
claude mcp test unified-hub
```

---

## VSCode

### Using MCP Extension

1. Install the MCP extension from VSCode marketplace
2. Open VSCode settings (Ctrl/Cmd + ,)
3. Search for "MCP Servers"
4. Add configuration:

```json
{
  "mcp.servers": {
    "unified-hub": {
      "type": "http",
      "url": "http://localhost:3100/mcp",
      "enabled": true
    }
  }
}
```

### Using settings.json Directly

Location: `.vscode/settings.json` (workspace) or User Settings

```json
{
  "mcp.servers": {
    "unified-hub": {
      "transport": "http",
      "endpoint": "http://localhost:3100/mcp",
      "capabilities": ["tools", "resources", "prompts"]
    }
  }
}
```

---

## Cursor

Cursor uses a similar configuration to VSCode.

### Workspace Configuration

Create `.cursor/settings.json`:

```json
{
  "mcp.servers": {
    "mcp-unified-hub": {
      "type": "http",
      "url": "http://localhost:3100/mcp"
    }
  }
}
```

### Global Configuration

1. Open Cursor Settings (Ctrl/Cmd + ,)
2. Go to Extensions > MCP
3. Add server configuration:

```json
{
  "mcpServers": {
    "unified-hub": {
      "command": "node",
      "args": [
        "-e",
        "require('child_process').spawn('curl', ['http://localhost:3100/mcp'])"
      ]
    }
  }
}
```

---

## Windsurf

### Configuration File

Create `windsurf.config.json` in project root:

```json
{
  "mcp": {
    "servers": {
      "unified-hub": {
        "type": "http",
        "baseUrl": "http://localhost:3100",
        "mcpPath": "/mcp",
        "timeout": 30000
      }
    }
  }
}
```

### Environment Variables

Alternatively, set via environment:

```bash
# Windows
set WINDSURF_MCP_URL=http://localhost:3100/mcp

# Linux/Mac
export WINDSURF_MCP_URL=http://localhost:3100/mcp
```

---

## Cline Extension

### Configuration in Cline Settings

1. Open Cline extension settings
2. Navigate to MCP Servers
3. Add configuration:

```json
{
  "mcpServers": {
    "unified-hub": {
      "command": "npx",
      "args": [
        "-y",
        "mcp-http-client",
        "http://localhost:3100/mcp"
      ],
      "env": {},
      "disabled": false
    }
  }
}
```

### Alternative: Direct HTTP

```json
{
  "mcpServers": {
    "unified-hub": {
      "type": "http",
      "url": "http://localhost:3100/mcp",
      "headers": {
        "Content-Type": "application/json"
      }
    }
  }
}
```

---

## Continue.dev

### config.json Configuration

Location: `~/.continue/config.json`

```json
{
  "mcp": {
    "servers": {
      "unified-hub": {
        "url": "http://localhost:3100/mcp",
        "protocol": "http"
      }
    }
  },
  "tools": [
    {
      "name": "mcp",
      "server": "unified-hub"
    }
  ]
}
```

---

## Custom Integration

### Using Node.js

```javascript
const axios = require('axios');

const MCP_ENDPOINT = 'http://localhost:3100/mcp';

async function callMCP(method, params) {
  const response = await axios.post(MCP_ENDPOINT, {
    jsonrpc: '2.0',
    method,
    params,
    id: Date.now()
  });

  return response.data.result;
}

// Example usage
const result = await callMCP('notion.search', {
  query: 'my notes'
});
```

### Using Python

```python
import requests

MCP_ENDPOINT = 'http://localhost:3100/mcp'

def call_mcp(method, params):
    response = requests.post(MCP_ENDPOINT, json={
        'jsonrpc': '2.0',
        'method': method,
        'params': params,
        'id': 1
    })
    return response.json()['result']

# Example usage
result = call_mcp('notion.search', {'query': 'my notes'})
```

### Using cURL

```bash
curl -X POST http://localhost:3100/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "method": "notion.search",
    "params": {
      "query": "my notes"
    },
    "id": 1
  }'
```

---

## Remote Connections

To connect from a different machine:

### Update URL

Replace `localhost` with your server's IP address:

```json
{
  "url": "http://192.168.1.100:3100/mcp"
}
```

### SSH Tunnel (Secure Remote Access)

```bash
# From remote machine
ssh -L 3100:localhost:3100 user@your-server

# Then use localhost:3100 as usual
```

### Reverse Proxy (Production)

Use nginx or similar:

```nginx
server {
    listen 80;
    server_name mcp.yourdomain.com;

    location /mcp {
        proxy_pass http://localhost:3100/mcp;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

Then connect to: `http://mcp.yourdomain.com/mcp`

---

## Testing Connections

### Health Check

```bash
curl http://localhost:3100/health
```

Expected response:
```json
{
  "status": "healthy",
  "timestamp": "2024-...",
  "handlers": [...],
  "handlerCount": 25
}
```

### List Available Tools

```bash
curl http://localhost:3100/tools
```

### Test a Specific Tool

```bash
curl -X POST http://localhost:3100/execute \
  -H "Content-Type: application/json" \
  -d '{
    "handler": "memory",
    "tool": "placeholder",
    "params": {}
  }'
```

---

## Troubleshooting

### Connection Refused
- Ensure MCP Hub is running: `docker-compose ps`
- Check if port 3100 is accessible: `netstat -an | grep 3100`
- Verify firewall settings

### Timeout Errors
- Increase timeout in IDE settings
- Check network latency
- Review Docker resource allocation

### Authentication Errors
- Verify API keys in `.env`
- Restart gateway: `docker-compose restart mcp-gateway`
- Check logs: `docker-compose logs mcp-gateway`

---

## Advanced Configuration

### Custom Headers

```json
{
  "url": "http://localhost:3100/mcp",
  "headers": {
    "Authorization": "Bearer your-token",
    "X-Custom-Header": "value"
  }
}
```

### Request Timeout

```json
{
  "url": "http://localhost:3100/mcp",
  "timeout": 60000
}
```

### Retry Configuration

```json
{
  "url": "http://localhost:3100/mcp",
  "retry": {
    "maxRetries": 3,
    "retryDelay": 1000
  }
}
```

---

## Multi-Instance Setup

Connect to multiple MCP Hubs:

```json
{
  "mcpServers": {
    "local-hub": {
      "url": "http://localhost:3100/mcp"
    },
    "remote-hub": {
      "url": "http://remote-server:3100/mcp"
    },
    "staging-hub": {
      "url": "http://staging.example.com/mcp"
    }
  }
}
```

---

For more information, see the [main README](README.md).
