/**
 * Base Handler Class
 * All MCP handlers should extend this class
 */
class BaseHandler {
  constructor(name) {
    this.name = name;
    this.initialized = false;
  }

  /**
   * Initialize the handler
   * Override this method to set up connections, clients, etc.
   */
  async initialize() {
    this.initialized = true;
  }

  /**
   * Get list of available tools
   * @returns {Array} List of tool definitions
   */
  async getTools() {
    return [];
  }

  /**
   * Execute a tool
   * @param {string} toolName - Name of the tool to execute
   * @param {object} params - Parameters for the tool
   * @returns {Promise} Tool execution result
   */
  async executeTool(toolName, params) {
    throw new Error(`Tool '${toolName}' not implemented in ${this.name}`);
  }

  /**
   * Clean up resources
   */
  async shutdown() {
    this.initialized = false;
  }

  /**
   * Check if handler is ready
   */
  isReady() {
    return this.initialized;
  }
}

module.exports = BaseHandler;
