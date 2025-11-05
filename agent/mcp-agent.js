#!/usr/bin/env node
/**
 * MCP Query Agent
 * Lightweight CLI tool for querying MCP Hub
 */

const axios = require('axios');
const readline = require('readline');

const MCP_ENDPOINT = process.env.MCP_ENDPOINT || 'http://localhost:3100';

class MCPAgent {
  constructor(endpoint = MCP_ENDPOINT) {
    this.endpoint = endpoint;
    this.conversationHistory = [];
  }

  async health() {
    try {
      const response = await axios.get(`${this.endpoint}/health`);
      return response.data;
    } catch (error) {
      throw new Error(`Health check failed: ${error.message}`);
    }
  }

  async listTools() {
    try {
      const response = await axios.get(`${this.endpoint}/tools`);
      return response.data;
    } catch (error) {
      throw new Error(`Failed to list tools: ${error.message}`);
    }
  }

  async execute(handler, tool, params = {}) {
    try {
      const response = await axios.post(`${this.endpoint}/execute`, {
        handler,
        tool,
        params
      });
      return response.data;
    } catch (error) {
      throw new Error(`Execution failed: ${error.response?.data?.error || error.message}`);
    }
  }

  async query(naturalLanguageQuery) {
    // Parse natural language query and execute
    console.log(`Processing: "${naturalLanguageQuery}"`);

    // Simple keyword matching for demo
    const query = naturalLanguageQuery.toLowerCase();

    try {
      if (query.includes('notion') && query.includes('search')) {
        const searchTerm = query.split('search')[1]?.trim() || query.split('for')[1]?.trim();
        return await this.execute('notion', 'search', { query: searchTerm });
      }

      if (query.includes('mongodb') || query.includes('mongo')) {
        if (query.includes('find') || query.includes('query')) {
          return { message: 'Please specify collection and filter', example: 'Find users in MongoDB where age > 25' };
        }
      }

      if (query.includes('redis')) {
        return await this.execute('redis', 'placeholder', {});
      }

      if (query.includes('health') || query.includes('status')) {
        return await this.health();
      }

      if (query.includes('list') && (query.includes('tools') || query.includes('services'))) {
        return await this.listTools();
      }

      return {
        error: 'Could not understand query',
        suggestion: 'Try: "search notion for project notes", "check health", or "list tools"'
      };
    } catch (error) {
      return { error: error.message };
    }
  }

  async interactive() {
    console.log('\n================================');
    console.log('   MCP Query Agent');
    console.log('================================\n');
    console.log(`Connected to: ${this.endpoint}`);
    console.log('Type "help" for commands, "exit" to quit\n');

    // Check connection
    try {
      const health = await this.health();
      console.log(`✓ MCP Hub is healthy (${health.handlerCount} handlers loaded)\n`);
    } catch (error) {
      console.error(`✗ Cannot connect to MCP Hub: ${error.message}\n`);
    }

    const rl = readline.createInterface({
      input: process.stdin,
      output: process.stdout,
      prompt: 'mcp> '
    });

    rl.prompt();

    rl.on('line', async (line) => {
      const input = line.trim();

      if (!input) {
        rl.prompt();
        return;
      }

      if (input === 'exit' || input === 'quit') {
        console.log('Goodbye!');
        rl.close();
        process.exit(0);
      }

      if (input === 'help') {
        this.showHelp();
        rl.prompt();
        return;
      }

      if (input === 'clear') {
        console.clear();
        rl.prompt();
        return;
      }

      if (input.startsWith('!')) {
        // Direct command mode
        await this.executeDirectCommand(input.substring(1));
        rl.prompt();
        return;
      }

      // Natural language query
      try {
        const result = await this.query(input);
        console.log('\nResult:');
        console.log(JSON.stringify(result, null, 2));
        console.log('');
      } catch (error) {
        console.error(`Error: ${error.message}\n`);
      }

      rl.prompt();
    });

    rl.on('close', () => {
      process.exit(0);
    });
  }

  async executeDirectCommand(cmd) {
    const parts = cmd.split(' ');
    const command = parts[0];

    try {
      switch (command) {
        case 'health':
          const health = await this.health();
          console.log(JSON.stringify(health, null, 2));
          break;

        case 'tools':
          const tools = await this.listTools();
          console.log(JSON.stringify(tools, null, 2));
          break;

        case 'exec':
          // Format: !exec handler tool {"param":"value"}
          const handler = parts[1];
          const tool = parts[2];
          const params = parts[3] ? JSON.parse(parts.slice(3).join(' ')) : {};
          const result = await this.execute(handler, tool, params);
          console.log(JSON.stringify(result, null, 2));
          break;

        default:
          console.log(`Unknown command: ${command}`);
          this.showHelp();
      }
    } catch (error) {
      console.error(`Command failed: ${error.message}`);
    }
  }

  showHelp() {
    console.log(`
Commands:
  help                    - Show this help
  exit, quit              - Exit the agent
  clear                   - Clear screen

Natural Language Queries:
  search notion for X     - Search Notion
  list tools              - List available tools
  check health            - Check MCP Hub health

Direct Commands (prefix with !):
  !health                 - Health check
  !tools                  - List all tools
  !exec <handler> <tool> <params> - Execute tool directly

Examples:
  search notion for meeting notes
  !exec notion search {"query":"project"}
  !health
    `);
  }
}

// CLI
if (require.main === module) {
  const args = process.argv.slice(2);

  if (args.length === 0) {
    // Interactive mode
    const agent = new MCPAgent();
    agent.interactive();
  } else if (args[0] === 'health') {
    // One-off health check
    const agent = new MCPAgent();
    agent.health()
      .then(result => console.log(JSON.stringify(result, null, 2)))
      .catch(error => console.error(error.message));
  } else if (args[0] === 'tools') {
    // One-off tools list
    const agent = new MCPAgent();
    agent.listTools()
      .then(result => console.log(JSON.stringify(result, null, 2)))
      .catch(error => console.error(error.message));
  } else if (args[0] === 'query') {
    // One-off query
    const query = args.slice(1).join(' ');
    const agent = new MCPAgent();
    agent.query(query)
      .then(result => console.log(JSON.stringify(result, null, 2)))
      .catch(error => console.error(error.message));
  } else {
    console.log('Usage:');
    console.log('  mcp-agent              - Interactive mode');
    console.log('  mcp-agent health       - Check health');
    console.log('  mcp-agent tools        - List tools');
    console.log('  mcp-agent query <text> - Execute query');
  }
}

module.exports = MCPAgent;
