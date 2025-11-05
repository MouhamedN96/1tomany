# MCP Handlers

This directory contains handlers for all MCP integrations. Each handler extends the `BaseHandler` class and implements specific integrations.

## Available Handlers

### Implemented
- `notion.js` - Notion API integration
- `mongodb.js` - MongoDB database operations
- `base.js` - Base handler class (template for all handlers)

### To Implement

Create the following handlers following the same pattern:

1. **postgres.js** - PostgreSQL database operations
2. **redis.js** - Redis cache and pub/sub
3. **stripe.js** - Stripe payment processing
4. **playwright.js** - Browser automation
5. **apify.js** - Web scraping with Apify
6. **aws.js** - AWS services (S3, Lambda, DynamoDB)
7. **kubernetes.js** - Kubernetes cluster management
8. **discord.js** - Discord bot operations
9. **googlemaps.js** - Google Maps API
10. **huggingface.js** - Hugging Face models
11. **linkedin.js** - LinkedIn API
12. **reddit.js** - Reddit API
13. **obsidian.js** - Obsidian vault operations
14. **postman.js** - Postman collections
15. **heroku.js** - Heroku app management
16. **docker.js** - Docker container management
17. **filesystem.js** - File system operations
18. **memory.js** - Persistent memory/context
19. **llmtext.js** - LLM text processing
20. **markdownify.js** - HTML to Markdown conversion
21. **ocr.js** - Handwriting OCR
22. **sequential.js** - Sequential thinking/reasoning

## Handler Template

```javascript
const BaseHandler = require('./base');
// Import required libraries

class YourHandler extends BaseHandler {
  constructor() {
    super('your-handler-name');
    this.client = null;
  }

  async initialize() {
    // Initialize your client/connection
    const apiKey = process.env.YOUR_API_KEY;
    if (apiKey) {
      // Initialize client
      this.client = createClient({ apiKey });
      console.log('Your handler initialized');
    } else {
      console.warn('YOUR_API_KEY not set, handler disabled');
    }
    await super.initialize();
  }

  async getTools() {
    return [
      {
        name: 'tool_name',
        description: 'What this tool does',
        inputSchema: {
          type: 'object',
          properties: {
            param1: { type: 'string', description: 'Parameter description' }
          },
          required: ['param1']
        }
      }
    ];
  }

  async executeTool(toolName, params) {
    if (!this.client) {
      throw new Error('Client not initialized');
    }

    switch (toolName) {
      case 'tool_name':
        return await this.client.doSomething(params);

      default:
        throw new Error(\`Unknown tool: \${toolName}\`);
    }
  }

  async shutdown() {
    if (this.client) {
      // Clean up
    }
    await super.shutdown();
  }
}

module.exports = YourHandler;
```

## Adding a New Handler

1. Create a new file in this directory (e.g., `yourservice.js`)
2. Extend the `BaseHandler` class
3. Implement `initialize()`, `getTools()`, and `executeTool()`
4. Add the handler to `server.js`:
   ```javascript
   const YourHandler = require('./handlers/yourservice');
   // ...
   handlers.set('yourservice', new YourHandler());
   ```
5. Add required environment variables to `.env.template`

## Environment Variables

Each handler may require specific environment variables. Check the handler file for required vars.

Common variables:
- `NOTION_API_KEY` - Notion integration
- `MONGODB_URL` - MongoDB connection string
- `POSTGRES_URL` - PostgreSQL connection string
- `REDIS_URL` - Redis connection string
- `STRIPE_API_KEY` - Stripe API key
- And many more...
