# Go Template Project Makefile

# Variables
BINARY_NAME=go-template
BINARY_UNIX=$(BINARY_NAME)_unix
MAIN_PATH=cmd/server/main.go
BUILD_DIR=bin
MIGRATIONS_DIR=migrations
MODELS_DIR=pkg/models
SQL_DIR=sql

# Database configuration
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=password
DB_NAME=go_template
DB_URL=postgres://$(DB_USER):$(DB_PASSWORD)@$(DB_HOST):$(DB_PORT)/$(DB_NAME)?sslmode=disable

# Colors for output
RED=\033[0;31m
GREEN=\033[0;32m
YELLOW=\033[1;33m
BLUE=\033[0;34m
NC=\033[0m # No Color

.PHONY: help build run clean test deps install-tools generate-models migrate-up migrate-down docker-build docker-run

# Default target
all: deps build

# Help target
help: ## Show this help message
	@echo "$(BLUE)Go Template Project$(NC)"
	@echo "$(YELLOW)Available commands:$(NC)"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  $(GREEN)%-15s$(NC) %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# Install dependencies
deps: ## Install Go dependencies
	@echo "$(BLUE)Installing dependencies...$(NC)"
	go mod download
	go mod tidy

# Install development tools
install-tools: ## Install development tools (sqlc, migrate, etc.)
	@echo "$(BLUE)Installing development tools...$(NC)"
	go install github.com/kyleconroy/sqlc/cmd/sqlc@latest
	go install -tags 'postgres' github.com/golang-migrate/migrate/v4/cmd/migrate@latest
	go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest

# Build the application
build: ## Build the application
	@echo "$(BLUE)Building $(BINARY_NAME)...$(NC)"
	@mkdir -p $(BUILD_DIR)
	go build -o $(BUILD_DIR)/$(BINARY_NAME) $(MAIN_PATH)
	@echo "$(GREEN)Build completed!$(NC)"

# Build for Linux
build-linux: ## Build for Linux
	@echo "$(BLUE)Building for Linux...$(NC)"
	@mkdir -p $(BUILD_DIR)
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o $(BUILD_DIR)/$(BINARY_UNIX) $(MAIN_PATH)
	@echo "$(GREEN)Linux build completed!$(NC)"

# Run the application
run: ## Run the application
	@echo "$(BLUE)Running $(BINARY_NAME)...$(NC)"
	go run $(MAIN_PATH)

# Run with custom port
run-dev: ## Run with development settings
	@echo "$(BLUE)Running in development mode...$(NC)"
	SERVER_PORT=8081 LOG_LEVEL=debug go run $(MAIN_PATH)

# Clean build artifacts
clean: ## Clean build artifacts
	@echo "$(BLUE)Cleaning...$(NC)"
	rm -rf $(BUILD_DIR)
	go clean
	@echo "$(GREEN)Clean completed!$(NC)"

# Run tests
test: ## Run tests
	@echo "$(BLUE)Running tests...$(NC)"
	go test -v ./...

# Run tests with coverage
test-coverage: ## Run tests with coverage
	@echo "$(BLUE)Running tests with coverage...$(NC)"
	go test -v -coverprofile=coverage.out ./...
	go tool cover -html=coverage.out -o coverage.html
	@echo "$(GREEN)Coverage report generated: coverage.html$(NC)"

# Lint code
lint: ## Run linter
	@echo "$(BLUE)Running linter...$(NC)"
	golangci-lint run

# Format code
fmt: ## Format code
	@echo "$(BLUE)Formatting code...$(NC)"
	go fmt ./...
	goimports -w .

# Generate models from database schema
generate-models: ## Generate Go models from SQL schema
	@echo "$(BLUE)Generating models from database schema...$(NC)"
	@mkdir -p $(MODELS_DIR)
	sqlc generate
	@echo "$(GREEN)Models generated successfully!$(NC)"

# Generate models with custom config
generate-models-custom: ## Generate models with custom sqlc config
	@echo "$(BLUE)Generating models with custom configuration...$(NC)"
	sqlc generate --file sqlc.yaml
	@echo "$(GREEN)Custom models generated successfully!$(NC)"

# Create new migration
migration-create: ## Create a new migration file
	@echo "$(BLUE)Creating new migration...$(NC)"
	@read -p "Enter migration name: " name; \
	migrate create -ext sql -dir $(MIGRATIONS_DIR) $$name

# Run migrations up
migrate-up: ## Run database migrations up
	@echo "$(BLUE)Running migrations up...$(NC)"
	migrate -path $(MIGRATIONS_DIR) -database "$(DB_URL)" up
	@echo "$(GREEN)Migrations completed!$(NC)"

# Run migrations down
migrate-down: ## Run database migrations down
	@echo "$(BLUE)Running migrations down...$(NC)"
	migrate -path $(MIGRATIONS_DIR) -database "$(DB_URL)" down
	@echo "$(GREEN)Migrations rolled back!$(NC)"

# Check migration status
migrate-status: ## Check migration status
	@echo "$(BLUE)Checking migration status...$(NC)"
	migrate -path $(MIGRATIONS_DIR) -database "$(DB_URL)" version

# Force migration version
migrate-force: ## Force migration to specific version
	@echo "$(BLUE)Forcing migration version...$(NC)"
	@read -p "Enter version number: " version; \
	migrate -path $(MIGRATIONS_DIR) -database "$(DB_URL)" force $$version

# Database operations
db-create: ## Create database
	@echo "$(BLUE)Creating database...$(NC)"
	createdb -h $(DB_HOST) -p $(DB_PORT) -U $(DB_USER) $(DB_NAME)

db-drop: ## Drop database
	@echo "$(RED)Dropping database...$(NC)"
	@read -p "Are you sure? (y/N): " confirm; \
	if [ "$$confirm" = "y" ] || [ "$$confirm" = "Y" ]; then \
		dropdb -h $(DB_HOST) -p $(DB_PORT) -U $(DB_USER) $(DB_NAME); \
		echo "$(GREEN)Database dropped!$(NC)"; \
	else \
		echo "$(YELLOW)Operation cancelled.$(NC)"; \
	fi

# Docker operations
docker-build: ## Build Docker image
	@echo "$(BLUE)Building Docker image...$(NC)"
	docker build -t $(BINARY_NAME):latest .
	@echo "$(GREEN)Docker image built!$(NC)"

docker-run: ## Run Docker container
	@echo "$(BLUE)Running Docker container...$(NC)"
	docker run -p 8080:8080 --name $(BINARY_NAME) $(BINARY_NAME):latest

docker-stop: ## Stop Docker container
	@echo "$(BLUE)Stopping Docker container...$(NC)"
	docker stop $(BINARY_NAME) || true
	docker rm $(BINARY_NAME) || true

# Development workflow
dev-setup: install-tools deps ## Setup development environment
	@echo "$(GREEN)Development environment setup completed!$(NC)"

dev: run-dev ## Run in development mode

# Production deployment
deploy: build-linux ## Build for production deployment
	@echo "$(GREEN)Production build completed!$(NC)"

# Database schema operations
schema-dump: ## Dump database schema
	@echo "$(BLUE)Dumping database schema...$(NC)"
	pg_dump -h $(DB_HOST) -p $(DB_PORT) -U $(DB_USER) -s $(DB_NAME) > schema.sql
	@echo "$(GREEN)Schema dumped to schema.sql$(NC)"

schema-load: ## Load database schema
	@echo "$(BLUE)Loading database schema...$(NC)"
	psql -h $(DB_HOST) -p $(DB_PORT) -U $(DB_USER) -d $(DB_NAME) -f schema.sql
	@echo "$(GREEN)Schema loaded!$(NC)"

# Quick commands
quick-start: deps build run ## Quick start: deps + build + run

quick-test: deps test ## Quick test: deps + test

quick-clean: clean deps build ## Quick clean: clean + deps + build
