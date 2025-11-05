const BaseHandler = require('./base');
const mongoose = require('mongoose');

class MongoDBHandler extends BaseHandler {
  constructor() {
    super('mongodb');
    this.connection = null;
  }

  async initialize() {
    const mongoUrl = process.env.MONGODB_URL;
    if (mongoUrl) {
      try {
        this.connection = await mongoose.createConnection(mongoUrl);
        console.log('MongoDB handler initialized');
      } catch (error) {
        console.error('Failed to connect to MongoDB:', error);
      }
    } else {
      console.warn('MONGODB_URL not set, MongoDB handler disabled');
    }
    await super.initialize();
  }

  async getTools() {
    return [
      {
        name: 'query',
        description: 'Execute a MongoDB query',
        inputSchema: {
          type: 'object',
          properties: {
            collection: { type: 'string', description: 'Collection name' },
            filter: { type: 'object', description: 'Query filter' },
            options: { type: 'object', description: 'Query options (limit, sort, etc.)' }
          },
          required: ['collection', 'filter']
        }
      },
      {
        name: 'insert',
        description: 'Insert document(s) into MongoDB',
        inputSchema: {
          type: 'object',
          properties: {
            collection: { type: 'string', description: 'Collection name' },
            documents: { type: 'array', description: 'Document(s) to insert' }
          },
          required: ['collection', 'documents']
        }
      },
      {
        name: 'update',
        description: 'Update document(s) in MongoDB',
        inputSchema: {
          type: 'object',
          properties: {
            collection: { type: 'string', description: 'Collection name' },
            filter: { type: 'object', description: 'Filter to match documents' },
            update: { type: 'object', description: 'Update operations' }
          },
          required: ['collection', 'filter', 'update']
        }
      },
      {
        name: 'delete',
        description: 'Delete document(s) from MongoDB',
        inputSchema: {
          type: 'object',
          properties: {
            collection: { type: 'string', description: 'Collection name' },
            filter: { type: 'object', description: 'Filter to match documents' }
          },
          required: ['collection', 'filter']
        }
      }
    ];
  }

  async executeTool(toolName, params) {
    if (!this.connection) {
      throw new Error('MongoDB not connected. Check MONGODB_URL');
    }

    const collection = this.connection.collection(params.collection);

    switch (toolName) {
      case 'query':
        return await collection.find(params.filter, params.options || {}).toArray();

      case 'insert':
        const insertResult = await collection.insertMany(params.documents);
        return { insertedCount: insertResult.insertedCount, insertedIds: insertResult.insertedIds };

      case 'update':
        const updateResult = await collection.updateMany(params.filter, params.update);
        return { matchedCount: updateResult.matchedCount, modifiedCount: updateResult.modifiedCount };

      case 'delete':
        const deleteResult = await collection.deleteMany(params.filter);
        return { deletedCount: deleteResult.deletedCount };

      default:
        throw new Error(`Unknown tool: ${toolName}`);
    }
  }

  async shutdown() {
    if (this.connection) {
      await this.connection.close();
    }
    await super.shutdown();
  }
}

module.exports = MongoDBHandler;
