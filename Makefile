.PHONY: help build start stop restart logs shell onboard run clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

build: ## Build the Docker image
	docker compose build

start: ## Start OpenClaw container
	@if [ ! -f .env ]; then \
		echo "Error: .env file not found. Run: cp .env.example .env"; \
		exit 1; \
	fi
	docker compose up -d

stop: ## Stop OpenClaw container
	docker compose down

restart: stop start ## Restart OpenClaw container

logs: ## Show container logs
	docker compose logs -f openclaw

shell: ## Open a shell in the container
	docker compose exec -it openclaw bash

onboard: ## Run OpenClaw onboarding
	docker compose exec -it openclaw pnpm run openclaw onboard

run: ## Run OpenClaw CLI interactively
	docker compose exec -it openclaw pnpm run openclaw

clean: ## Remove containers, volumes, and images
	docker compose down -v --rmi local
	@echo "Cleaned up containers, volumes, and images"

update: ## Pull latest OpenClaw and rebuild
	docker compose down
	docker compose build --no-cache
	docker compose up -d
	@echo "Updated to latest OpenClaw"
