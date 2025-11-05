const BaseHandler = require('./base');
const { Client } = require('@notionhq/client');

class NotionHandler extends BaseHandler {
  constructor() {
    super('notion');
    this.client = null;
  }

  async initialize() {
    const apiKey = process.env.NOTION_API_KEY;
    if (apiKey) {
      this.client = new Client({ auth: apiKey });
      console.log('Notion handler initialized');
    } else {
      console.warn('NOTION_API_KEY not set, Notion handler disabled');
    }
    await super.initialize();
  }

  async getTools() {
    return [
      {
        name: 'search',
        description: 'Search Notion pages and databases',
        inputSchema: {
          type: 'object',
          properties: {
            query: { type: 'string', description: 'Search query' }
          },
          required: ['query']
        }
      },
      {
        name: 'get_page',
        description: 'Get a Notion page by ID',
        inputSchema: {
          type: 'object',
          properties: {
            page_id: { type: 'string', description: 'Notion page ID' }
          },
          required: ['page_id']
        }
      },
      {
        name: 'create_page',
        description: 'Create a new Notion page',
        inputSchema: {
          type: 'object',
          properties: {
            parent_id: { type: 'string', description: 'Parent page or database ID' },
            title: { type: 'string', description: 'Page title' },
            content: { type: 'string', description: 'Page content' }
          },
          required: ['parent_id', 'title']
        }
      },
      {
        name: 'update_page',
        description: 'Update an existing Notion page',
        inputSchema: {
          type: 'object',
          properties: {
            page_id: { type: 'string', description: 'Page ID to update' },
            properties: { type: 'object', description: 'Properties to update' }
          },
          required: ['page_id', 'properties']
        }
      }
    ];
  }

  async executeTool(toolName, params) {
    if (!this.client) {
      throw new Error('Notion client not initialized. Check NOTION_API_KEY');
    }

    switch (toolName) {
      case 'search':
        return await this.client.search({ query: params.query });

      case 'get_page':
        return await this.client.pages.retrieve({ page_id: params.page_id });

      case 'create_page':
        return await this.client.pages.create({
          parent: { page_id: params.parent_id },
          properties: {
            title: {
              title: [{ text: { content: params.title } }]
            }
          }
        });

      case 'update_page':
        return await this.client.pages.update({
          page_id: params.page_id,
          properties: params.properties
        });

      default:
        throw new Error(`Unknown tool: ${toolName}`);
    }
  }
}

module.exports = NotionHandler;
