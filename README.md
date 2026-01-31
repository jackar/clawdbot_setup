# OpenClaw Docker Setup

Run [OpenClaw](https://openclaw.ai/) (formerly Clawdbot) in a Docker container - no Mac Mini required.

OpenClaw is an open-source personal AI assistant that can manage your inbox, calendar, send messages, and automate tasks across 50+ integrations.

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) installed on your machine
- [Docker Compose](https://docs.docker.com/compose/install/) (included with Docker Desktop)
- An API key from [Anthropic](https://console.anthropic.com/) or [OpenAI](https://platform.openai.com/)

## Quick Start

1. **Clone this repository**
   ```bash
   git clone https://github.com/jackar/clawdbot_setup.git
   cd clawdbot_setup
   ```

2. **Set up environment variables**
   ```bash
   cp .env.example .env
   # Edit .env with your API keys
   ```

3. **Build and run**
   ```bash
   docker compose up -d --build
   ```

4. **Run the onboarding**
   ```bash
   docker compose exec openclaw pnpm run openclaw onboard
   ```

5. **Start using OpenClaw**
   ```bash
   docker compose exec -it openclaw pnpm run openclaw
   ```

## How It Works

### Architecture Overview

```
┌─────────────────────────────────────────────┐
│            Your Mac/Linux/Windows           │
│  ┌───────────────────────────────────────┐  │
│  │         Docker Container              │  │
│  │  ┌─────────────────────────────────┐  │  │
│  │  │    Debian Linux (bookworm)      │  │  │
│  │  │  ┌───────────┐ ┌─────────────┐  │  │  │
│  │  │  │ Node.js 20│ │  Chromium   │  │  │  │
│  │  │  └─────┬─────┘ └──────┬──────┘  │  │  │
│  │  │        │              │         │  │  │
│  │  │  ┌─────┴──────────────┴─────┐   │  │  │
│  │  │  │       OpenClaw           │   │  │  │
│  │  │  │  (cloned from GitHub)    │   │  │  │
│  │  │  └──────────────────────────┘   │  │  │
│  │  └─────────────────────────────────┘  │  │
│  └───────────────────────────────────────┘  │
│                     │                       │
│           Docker Volumes (persistent)       │
│         ┌───────────┴───────────┐           │
│         │ openclaw-data         │           │
│         │ openclaw-config       │           │
│         └───────────────────────┘           │
└─────────────────────────────────────────────┘
```

### Build Process (Dockerfile)

The Docker image is built in layers:

1. **Base image** - Starts with Node.js 20 on Debian
2. **System dependencies** - Installs Chromium and libraries for browser automation
3. **pnpm** - Enables the package manager OpenClaw uses
4. **Clone & build** - Pulls OpenClaw from GitHub, installs dependencies, compiles
5. **Non-root user** - Creates `openclaw` user for security

### Runtime Components (docker-compose.yml)

| Component | Purpose |
|-----------|---------|
| **Environment vars** | Passes your API keys into the container |
| **Volumes** | Persists OpenClaw's memory/config between restarts |
| **Port 3000** | Exposed for any web interface |
| **seccomp:unconfined** | Required for Chromium to run in Docker |
| **Memory limits** | Caps usage at 4GB (adjustable) |

### Data Flow

```
You type command
       │
       ▼
docker compose exec → Container
       │
       ▼
OpenClaw processes request
       │
       ├──→ Calls Claude/GPT API (via your API key)
       │
       ├──→ Browser automation (headless Chromium)
       │
       └──→ Integrations (Telegram, Discord, etc.)
       │
       ▼
Response returned to you
```

### Why This Works Without macOS

OpenClaw is written in Node.js, which is cross-platform. The only macOS-specific features are:

- **iMessage** - Uses Apple's private APIs (not available in container)
- **Native notifications** - Limited to container environment

Everything else works fine in Linux containers:
- Claude/GPT integration
- Browser automation
- Telegram, Discord, Slack
- Gmail, calendar
- GitHub, Spotify, Obsidian
- And 40+ other integrations

## Usage

### Interactive Mode

Start an interactive session:
```bash
docker compose exec -it openclaw pnpm run openclaw
```

### Running Commands

Execute a single command:
```bash
docker compose exec openclaw pnpm run openclaw "Check my calendar for tomorrow"
```

### Viewing Logs

```bash
docker compose logs -f openclaw
```

### Stopping the Container

```bash
docker compose down
```

## Configuration

### Environment Variables

| Variable | Required | Description |
|----------|----------|-------------|
| `ANTHROPIC_API_KEY` | Yes* | Your Anthropic API key for Claude |
| `OPENAI_API_KEY` | Yes* | Your OpenAI API key (alternative to Anthropic) |
| `TELEGRAM_BOT_TOKEN` | No | For Telegram integration |
| `DISCORD_BOT_TOKEN` | No | For Discord integration |

*At least one AI provider API key is required.

### Persistent Data

Data is stored in Docker volumes:
- `openclaw-data` - OpenClaw's memory and state
- `openclaw-config` - Configuration files

To back up your data:
```bash
docker compose down
docker run --rm -v openclaw-data:/data -v $(pwd):/backup alpine tar czf /backup/openclaw-backup.tar.gz /data
```

### Custom Skills

Mount a local skills directory:
```yaml
# In docker-compose.yml, uncomment:
volumes:
  - ./skills:/home/openclaw/openclaw/skills
```

## Platform-Specific Notes

### macOS (Intel & Apple Silicon)

Works out of the box with Docker Desktop.

### Linux

Works natively. You may need to add your user to the `docker` group:
```bash
sudo usermod -aG docker $USER
```

### Windows

Use Docker Desktop with WSL2 backend for best performance.

## Limitations

Running in a container has some limitations compared to native installation:

- **iMessage**: Not available (requires macOS)
- **System notifications**: Limited to container environment
- **Native app integrations**: May require additional configuration
- **Browser automation**: Uses headless Chromium (works but no visual feedback)

For full functionality including iMessage, consider running natively on macOS.

## Troubleshooting

### Container won't start

Check logs:
```bash
docker compose logs openclaw
```

### Out of memory

Increase memory limit in `docker-compose.yml`:
```yaml
deploy:
  resources:
    limits:
      memory: 8G
```

### Chromium errors

The container includes Chromium for browser automation. If you see errors, ensure you're using the `seccomp:unconfined` security option.

### Permission denied

The container runs as a non-root user. If mounting volumes, ensure proper permissions:
```bash
mkdir -p ./data ./config
chmod 777 ./data ./config
```

## Updating

Pull the latest changes and rebuild:
```bash
git pull
docker compose down
docker compose up -d --build
```

## Resources

- [OpenClaw Website](https://openclaw.ai/)
- [OpenClaw GitHub](https://github.com/openclaw/openclaw)
- [OpenClaw Documentation](https://openclaw.ai/docs)

## License

This Docker setup is MIT licensed. OpenClaw itself has its own license - see the [OpenClaw repository](https://github.com/openclaw/openclaw).

## Contributing

Contributions welcome! Please open an issue or PR.
