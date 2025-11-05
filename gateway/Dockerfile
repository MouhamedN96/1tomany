FROM node:20-alpine

# Install system dependencies
RUN apk add --no-cache \
    python3 \
    py3-pip \
    docker-cli \
    kubectl \
    curl \
    git \
    chromium \
    chromium-chromedriver

# Set working directory
WORKDIR /app

# Copy package files
COPY package*.json ./

# Install Node.js dependencies
RUN npm install

# Install Python dependencies for OCR and other tools
RUN pip3 install --no-cache-dir \
    pytesseract \
    pillow \
    opencv-python-headless

# Copy application code
COPY . .

# Expose port
EXPOSE 3100

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD node healthcheck.js

# Start the server
CMD ["node", "server.js"]
