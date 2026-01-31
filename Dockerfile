# OpenClaw (Clawdbot) Docker Container
# Run your personal AI assistant without needing a Mac Mini

FROM node:20-bookworm

LABEL maintainer="your-email@example.com"
LABEL description="OpenClaw personal AI assistant in a container"

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    wget \
    chromium \
    chromium-driver \
    dbus \
    libx11-xcb1 \
    libxcomposite1 \
    libxcursor1 \
    libxdamage1 \
    libxi6 \
    libxtst6 \
    libnss3 \
    libcups2 \
    libxss1 \
    libxrandr2 \
    libasound2 \
    libatk1.0-0 \
    libatk-bridge2.0-0 \
    libpangocairo-1.0-0 \
    libgtk-3-0 \
    fonts-liberation \
    xdg-utils \
    && rm -rf /var/lib/apt/lists/*

# Install pnpm
RUN corepack enable && corepack prepare pnpm@latest --activate

# Create app user (don't run as root)
RUN useradd -m -s /bin/bash openclaw
WORKDIR /home/openclaw

# Clone and build OpenClaw
RUN git clone https://github.com/openclaw/openclaw.git /home/openclaw/openclaw \
    && cd /home/openclaw/openclaw \
    && pnpm install \
    && pnpm run build

# Set environment variables
ENV CHROMIUM_PATH=/usr/bin/chromium
ENV PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true
ENV PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium

# Create data directories for persistence
RUN mkdir -p /home/openclaw/.openclaw \
    && mkdir -p /home/openclaw/.config/openclaw \
    && chown -R openclaw:openclaw /home/openclaw

# Switch to non-root user
USER openclaw
WORKDIR /home/openclaw/openclaw

# Expose any needed ports (adjust based on OpenClaw's requirements)
EXPOSE 3000

# Default command - can be overridden
CMD ["pnpm", "run", "openclaw"]
