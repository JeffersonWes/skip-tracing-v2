# =============================================================================
# Skip-Tracing V2 - Makefile
# =============================================================================
# Usage: make <target>
# Run 'make help' for available targets
# =============================================================================

# Variables
APP_NAME := skiptracing
GO_DIR := go-app
DOCKER_COMPOSE := docker-compose
MIGRATE := migrate

# Database connection string (for local migrations)
DB_HOST ?= localhost
DB_PORT ?= 5432
DB_USER ?= kyc
DB_PASSWORD ?= root
DB_NAME ?= kyc
DB_SSLMODE ?= disable
DATABASE_URL := postgres://$(DB_USER):$(DB_PASSWORD)@$(DB_HOST):$(DB_PORT)/$(DB_NAME)?sslmode=$(DB_SSLMODE)

# Colors for terminal output
GREEN := \033[0;32m
YELLOW := \033[0;33m
RED := \033[0;31m
NC := \033[0m # No Color

.PHONY: help build run test lint docker up down logs migrate migrate-down migrate-create seed clean

# =============================================================================
# Help
# =============================================================================

help: ## Show this help message
	@echo "$(GREEN)Skip-Tracing V2 - Available Commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(YELLOW)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""

# =============================================================================
# Local Development
# =============================================================================

build: ## Build the Go binary locally
	@echo "$(GREEN)Building Go application...$(NC)"
	cd $(GO_DIR) && go build -o server .
	@echo "$(GREEN)Build complete: $(GO_DIR)/server$(NC)"

run: ## Run the Go application locally (requires local Postgres)
	@echo "$(GREEN)Starting Go application...$(NC)"
	cd $(GO_DIR) && go run main.go

test: ## Run Go tests
	@echo "$(GREEN)Running tests...$(NC)"
	cd $(GO_DIR) && go test -v ./...

lint: ## Run golangci-lint (install: brew install golangci-lint)
	@echo "$(GREEN)Running linter...$(NC)"
	cd $(GO_DIR) && golangci-lint run ./...

fmt: ## Format Go code
	@echo "$(GREEN)Formatting Go code...$(NC)"
	cd $(GO_DIR) && go fmt ./...

# =============================================================================
# Docker Commands
# =============================================================================

docker: ## Build Docker image for the Go backend
	@echo "$(GREEN)Building Docker image...$(NC)"
	docker build --no-cache -t $(APP_NAME)-backend $(GO_DIR)

up: ## Start all services with docker-compose
	@echo "$(GREEN)Starting services...$(NC)"
	$(DOCKER_COMPOSE) up -d
	@echo "$(GREEN)Services started. Backend: http://localhost:8080$(NC)"

down: ## Stop and remove all containers
	@echo "$(YELLOW)Stopping services...$(NC)"
	$(DOCKER_COMPOSE) down

down-v: ## Stop containers and remove volumes (destroys data!)
	@echo "$(RED)Stopping services and removing volumes...$(NC)"
	$(DOCKER_COMPOSE) down -v

logs: ## Tail logs from all services
	$(DOCKER_COMPOSE) logs -f

logs-backend: ## Tail logs from backend only
	$(DOCKER_COMPOSE) logs -f backend

logs-db: ## Tail logs from database only
	$(DOCKER_COMPOSE) logs -f postgres

restart: ## Restart all services
	@echo "$(YELLOW)Restarting services...$(NC)"
	$(DOCKER_COMPOSE) restart

rebuild: down docker up ## Rebuild and restart all services

ps: ## Show running containers
	$(DOCKER_COMPOSE) ps

# =============================================================================
# Database Migrations
# =============================================================================

migrate: ## Run all pending migrations (Docker environment)
	@echo "$(GREEN)Running migrations in Docker...$(NC)"
	docker exec -it skiptracing-backend migrate -path=/app/migrations -database "postgres://$(DB_USER):$(DB_PASSWORD)@postgres:5432/$(DB_NAME)?sslmode=disable" up

migrate-local: ## Run all pending migrations (local environment)
	@echo "$(GREEN)Running migrations locally...$(NC)"
	$(MIGRATE) -path=$(GO_DIR)/migrations -database "$(DATABASE_URL)" up

migrate-down: ## Rollback last migration (Docker environment)
	@echo "$(YELLOW)Rolling back last migration in Docker...$(NC)"
	docker exec -it skiptracing-backend migrate -path=/app/migrations -database "postgres://$(DB_USER):$(DB_PASSWORD)@postgres:5432/$(DB_NAME)?sslmode=disable" down 1

migrate-down-local: ## Rollback last migration (local environment)
	@echo "$(YELLOW)Rolling back last migration locally...$(NC)"
	$(MIGRATE) -path=$(GO_DIR)/migrations -database "$(DATABASE_URL)" down 1

migrate-version: ## Show current migration version
	@echo "$(GREEN)Current migration version:$(NC)"
	docker exec -it skiptracing-backend migrate -path=/app/migrations -database "postgres://$(DB_USER):$(DB_PASSWORD)@postgres:5432/$(DB_NAME)?sslmode=disable" version

migrate-force: ## Force migration version (use: make migrate-force V=1)
	@echo "$(RED)Forcing migration version to $(V)...$(NC)"
	docker exec -it skiptracing-backend migrate -path=/app/migrations -database "postgres://$(DB_USER):$(DB_PASSWORD)@postgres:5432/$(DB_NAME)?sslmode=disable" force $(V)

migrate-create: ## Create a new migration (use: make migrate-create NAME=add_users_table)
	@echo "$(GREEN)Creating new migration: $(NAME)$(NC)"
	$(MIGRATE) create -ext sql -dir $(GO_DIR)/migrations -seq $(NAME)

# =============================================================================
# Database Seeding
# =============================================================================

seed: ## Run seed migration (applies all migrations including seed data)
	@echo "$(GREEN)Seeding database...$(NC)"
	$(MAKE) migrate

# =============================================================================
# Utility
# =============================================================================

clean: ## Clean build artifacts
	@echo "$(YELLOW)Cleaning build artifacts...$(NC)"
	rm -f $(GO_DIR)/server
	@echo "$(GREEN)Clean complete$(NC)"

shell-backend: ## Open shell in backend container
	docker exec -it skiptracing-backend sh

shell-db: ## Open psql shell in database container
	docker exec -it skiptracing-db psql -U $(DB_USER) -d $(DB_NAME)

health: ## Check health of all services
	@echo "$(GREEN)Checking service health...$(NC)"
	@curl -s http://localhost:8080/health && echo " - Backend: OK" || echo " - Backend: FAILED"
	@docker exec skiptracing-db pg_isready -U $(DB_USER) -d $(DB_NAME) > /dev/null 2>&1 && echo " - Database: OK" || echo " - Database: FAILED"

# =============================================================================
# CI/CD Helpers
# =============================================================================

ci-test: ## Run tests in CI mode
	cd $(GO_DIR) && go test -v -race -coverprofile=coverage.out ./...

ci-build: ## Build for CI (Linux amd64)
	cd $(GO_DIR) && CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -ldflags="-s -w" -o server .
