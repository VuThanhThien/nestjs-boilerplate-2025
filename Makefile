# NestJS Boilerplate Makefile
# Usage: make <command>

.PHONY: help install build start stop restart clean logs shell db-shell test lint format

# Development Commands
install: ## Install dependencies
	pnpm install

build: ## Build the application
	pnpm build

start: ## Start the application in development mode
	pnpm start:dev

start-prod: ## Start the application in production mode
	pnpm start:prod

# Docker Commands
docker-up: ## Start all Docker containers
	docker compose -f docker-compose.local.yml up -d

docker-down: ## Stop all Docker containers
	docker compose -f docker-compose.local.yml down -v

docker-restart: ## Restart all Docker containers
	docker compose -f docker-compose.local.yml restart

docker-build: ## Build Docker images
	docker compose -f docker-compose.local.yml build

docker-logs: ## Show Docker logs
	docker compose -f docker-compose.local.yml logs -f

docker-clean: ## Remove all containers, networks, and volumes
	docker compose -f docker-compose.local.yml down -v --remove-orphans
	docker system prune -f

# Database Commands
db-create: ## Create database
	pnpm db:create

db-drop: ## Drop database
	pnpm db:drop

db-migrate: ## Run database migrations
	pnpm migration:up

db-rollback: ## Rollback last migration
	pnpm migration:down

db-show: ## Show migration status
	pnpm migration:show

db-generate: ## Generate new migration (usage: make db-generate name=Migrationname)
	@if [ -z "$(name)" ]; then \
		echo "Error: name parameter is required. Usage: make db-generate name=Migrationname"; \
		exit 1; \
	fi
	pnpm migration:generate src/database/migrations/$(name)

db-seed: ## Run database seeds
	pnpm seed:run

db-shell: ## Connect to database shell
	docker exec -it nestjs-boilerplate-postgres psql -U postgres -d nestjs_boilerplate

# Application Shell Commands
shell: ## Open shell in application container
	docker exec -it nestjs-boilerplate-api-local /bin/sh

# Testing Commands
test: ## Run tests
	pnpm test

test-watch: ## Run tests in watch mode
	pnpm test:watch

test-cov: ## Run tests with coverage
	pnpm test:cov

test-e2e: ## Run end-to-end tests
	pnpm test:e2e

# Code Quality Commands
lint: ## Run linter
	pnpm lint

format: ## Format code
	pnpm format

# Development Setup
setup: ## Complete development setup
	@echo "Setting up development environment..."
	@make install
	@make docker-up
	@echo "Waiting for database to be ready..."
	@sleep 10
	@make db-migrate
	@make db-seed
	@echo "Development environment is ready!"
	@echo "API: http://localhost:3000"
	@echo "PgAdmin: http://localhost:18080"
	@echo "MailDev: http://localhost:1080"

# Production Commands
prod-up: ## Start production containers
	docker compose up -d

prod-down: ## Stop production containers
	docker compose down

prod-build: ## Build production images
	docker compose build

# Utility Commands
logs-api: ## Show API logs
	docker logs -f nestjs-boilerplate-api-local

logs-db: ## Show database logs
	docker logs -f nestjs-boilerplate-postgres

logs-redis: ## Show Redis logs
	docker logs -f nestjs-boilerplate-redis-1

status: ## Show container status
	docker ps

# Database Connection Test
db-test: ## Test database connection
	@echo "Testing database connection..."
	@pnpm migration:show

# Reset Everything
reset: ## Reset everything (containers, database, dependencies)
	@echo "Resetting everything..."
	@make docker-clean
	@make install
	@make setup

# Quick Development Commands
dev: ## Quick development start
	@make docker-up
	@make start

quick-reset: ## Quick reset and restart
	@make docker-down
	@make docker-up
	@make db-migrate
	@make start
