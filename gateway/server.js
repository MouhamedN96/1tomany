const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const compression = require('compression');
const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const winston = require('winston');

// Import MCP handlers
const handlers_module = require('./handlers');
const {
  NotionHandler,
  MongoDBHandler,
  PostgresHandler,
  RedisHandler,
  StripeHandler,
  PlaywrightHandler,
  ApifyHandler,
  AWSHandler,
  KubernetesHandler,
  DiscordHandler,
  GoogleMapsHandler,
  HuggingFaceHandler,
  LinkedInHandler,
  RedditHandler,
  ObsidianHandler,
  PostmanHandler,
  HerokuHandler,
  DockerHandler,
  FilesystemHandler,
  MemoryHandler,
  LLMTextHandler,
  MarkdownifyHandler,
  OCRHandler,
  SequentialThinkingHandler,
  NeonHandler
} = handlers_module;

// Configure logger
const logger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.json()
  ),
  transports: [
    new winston.transports.Console(),
    new winston.transports.File({ filename: 'mcp-gateway.log' })
  ]
});

// Initialize Express app
const app = express();
const PORT = process.env.PORT || 3100;

// Middleware
app.use(helmet());
app.use(compression());
app.use(cors());
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

// Initialize MCP Server
const mcpServer = new Server(
  {
    name: 'mcp-unified-gateway',
    version: '1.0.0',
  },
  {
    capabilities: {
      tools: {},
      resources: {},
      prompts: {},
    },
  }
);

// MCP Handler Registry
const handlers = new Map();

// Initialize all handlers
async function initializeHandlers() {
  try {
    logger.info('Initializing MCP handlers...');

    // Register all handlers
    handlers.set('notion', new NotionHandler());
    handlers.set('mongodb', new MongoDBHandler());
    handlers.set('postgres', new PostgresHandler());
    handlers.set('neon', new NeonHandler());
    handlers.set('redis', new RedisHandler());
    handlers.set('stripe', new StripeHandler());
    handlers.set('playwright', new PlaywrightHandler());
    handlers.set('apify', new ApifyHandler());
    handlers.set('aws', new AWSHandler());
    handlers.set('kubernetes', new KubernetesHandler());
    handlers.set('discord', new DiscordHandler());
    handlers.set('googlemaps', new GoogleMapsHandler());
    handlers.set('huggingface', new HuggingFaceHandler());
    handlers.set('linkedin', new LinkedInHandler());
    handlers.set('reddit', new RedditHandler());
    handlers.set('obsidian', new ObsidianHandler());
    handlers.set('postman', new PostmanHandler());
    handlers.set('heroku', new HerokuHandler());
    handlers.set('docker', new DockerHandler());
    handlers.set('filesystem', new FilesystemHandler());
    handlers.set('memory', new MemoryHandler());
    handlers.set('llmtext', new LLMTextHandler());
    handlers.set('markdownify', new MarkdownifyHandler());
    handlers.set('ocr', new OCRHandler());
    handlers.set('sequential', new SequentialThinkingHandler());

    // Initialize each handler
    for (const [name, handler] of handlers.entries()) {
      try {
        if (handler.initialize) {
          await handler.initialize();
        }
        logger.info(`Handler initialized: ${name}`);
      } catch (error) {
        logger.error(`Failed to initialize handler ${name}:`, error);
      }
    }

    logger.info(`Initialized ${handlers.size} MCP handlers`);
  } catch (error) {
    logger.error('Error initializing handlers:', error);
    throw error;
  }
}

// Health check endpoint
app.get('/health', (req, res) => {
  const healthStatus = {
    status: 'healthy',
    timestamp: new Date().toISOString(),
    services: {
      mindsdb: process.env.MINDSDB_URL || 'not configured',
      postgres: process.env.POSTGRES_URL ? 'configured' : 'not configured',
      mongodb: process.env.MONGODB_URL ? 'configured' : 'not configured',
      redis: process.env.REDIS_URL ? 'configured' : 'not configured',
    },
    handlers: Array.from(handlers.keys()),
    handlerCount: handlers.size
  };

  res.json(healthStatus);
});

// List all available tools
app.get('/tools', async (req, res) => {
  try {
    const tools = [];

    for (const [name, handler] of handlers.entries()) {
      if (handler.getTools) {
        const handlerTools = await handler.getTools();
        tools.push({
          handler: name,
          tools: handlerTools
        });
      }
    }

    res.json({ tools, count: tools.length });
  } catch (error) {
    logger.error('Error listing tools:', error);
    res.status(500).json({ error: error.message });
  }
});

// Execute MCP tool
app.post('/execute', async (req, res) => {
  try {
    const { handler: handlerName, tool, params } = req.body;

    if (!handlerName || !tool) {
      return res.status(400).json({ error: 'Missing handler or tool name' });
    }

    const handler = handlers.get(handlerName);
    if (!handler) {
      return res.status(404).json({ error: `Handler '${handlerName}' not found` });
    }

    if (!handler.executeTool) {
      return res.status(400).json({ error: `Handler '${handlerName}' does not support tool execution` });
    }

    logger.info(`Executing tool: ${handlerName}.${tool}`);
    const result = await handler.executeTool(tool, params || {});

    res.json({
      success: true,
      handler: handlerName,
      tool,
      result
    });
  } catch (error) {
    logger.error('Error executing tool:', error);
    res.status(500).json({
      success: false,
      error: error.message,
      stack: process.env.NODE_ENV === 'development' ? error.stack : undefined
    });
  }
});

// MCP Protocol endpoint (JSON-RPC 2.0)
app.post('/mcp', async (req, res) => {
  try {
    const { jsonrpc, method, params, id } = req.body;

    if (jsonrpc !== '2.0') {
      return res.status(400).json({
        jsonrpc: '2.0',
        error: { code: -32600, message: 'Invalid Request' },
        id: id || null
      });
    }

    // Route to appropriate handler based on method
    const [handlerName, toolName] = method.split('.');

    if (!handlerName || !toolName) {
      return res.json({
        jsonrpc: '2.0',
        error: { code: -32601, message: 'Method not found' },
        id
      });
    }

    const handler = handlers.get(handlerName);
    if (!handler || !handler.executeTool) {
      return res.json({
        jsonrpc: '2.0',
        error: { code: -32601, message: `Handler '${handlerName}' not found` },
        id
      });
    }

    const result = await handler.executeTool(toolName, params);

    res.json({
      jsonrpc: '2.0',
      result,
      id
    });
  } catch (error) {
    logger.error('MCP protocol error:', error);
    res.json({
      jsonrpc: '2.0',
      error: { code: -32603, message: 'Internal error', data: error.message },
      id: req.body.id || null
    });
  }
});

// MindsDB proxy endpoint
app.all('/mindsdb/*', async (req, res) => {
  try {
    const axios = require('axios');
    const path = req.params[0];
    const mindsdbUrl = process.env.MINDSDB_URL || 'http://mindsdb-core:47334';

    const response = await axios({
      method: req.method,
      url: `${mindsdbUrl}/${path}`,
      data: req.body,
      headers: {
        'Content-Type': 'application/json',
      },
    });

    res.status(response.status).json(response.data);
  } catch (error) {
    logger.error('MindsDB proxy error:', error);
    res.status(error.response?.status || 500).json({
      error: error.message,
      details: error.response?.data
    });
  }
});

// Server info endpoint
app.get('/', (req, res) => {
  res.json({
    name: 'MCP Unified Gateway',
    version: '1.0.0',
    description: 'Single endpoint for all MCP capabilities',
    endpoints: {
      health: '/health',
      tools: '/tools',
      execute: '/execute (POST)',
      mcp: '/mcp (POST - JSON-RPC 2.0)',
      mindsdb: '/mindsdb/*'
    },
    documentation: 'https://github.com/your-repo/mcp-unified-gateway',
    handlers: Array.from(handlers.keys())
  });
});

// Error handling middleware
app.use((err, req, res, next) => {
  logger.error('Unhandled error:', err);
  res.status(500).json({
    error: 'Internal server error',
    message: err.message,
    stack: process.env.NODE_ENV === 'development' ? err.stack : undefined
  });
});

// Start server
async function start() {
  try {
    await initializeHandlers();

    app.listen(PORT, '0.0.0.0', () => {
      logger.info(`MCP Unified Gateway running on http://0.0.0.0:${PORT}`);
      logger.info(`Handlers loaded: ${handlers.size}`);
      logger.info('Ready to accept connections');
    });
  } catch (error) {
    logger.error('Failed to start server:', error);
    process.exit(1);
  }
}

// Graceful shutdown
process.on('SIGTERM', async () => {
  logger.info('SIGTERM received, shutting down gracefully...');

  for (const [name, handler] of handlers.entries()) {
    if (handler.shutdown) {
      try {
        await handler.shutdown();
        logger.info(`Handler ${name} shutdown complete`);
      } catch (error) {
        logger.error(`Error shutting down handler ${name}:`, error);
      }
    }
  }

  process.exit(0);
});

start();
