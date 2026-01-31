#!/bin/bash
# Start OpenClaw container

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

# Check for .env file
if [ ! -f .env ]; then
    echo "Error: .env file not found!"
    echo "Run: cp .env.example .env"
    echo "Then edit .env with your API keys."
    exit 1
fi

# Check for required API key
if ! grep -q "ANTHROPIC_API_KEY=." .env && ! grep -q "OPENAI_API_KEY=." .env; then
    echo "Warning: No API key found in .env"
    echo "Please add ANTHROPIC_API_KEY or OPENAI_API_KEY"
fi

# Build and start
echo "Starting OpenClaw..."
docker compose up -d --build

echo ""
echo "OpenClaw is running!"
echo ""
echo "To run onboarding:  docker compose exec openclaw pnpm run openclaw onboard"
echo "To start CLI:       docker compose exec -it openclaw pnpm run openclaw"
echo "To view logs:       docker compose logs -f openclaw"
echo "To stop:            docker compose down"
