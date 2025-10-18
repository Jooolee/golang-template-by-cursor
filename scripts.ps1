# Go Template Project PowerShell Scripts

# Colors for output
$Red = "`e[31m"
$Green = "`e[32m"
$Yellow = "`e[33m"
$Blue = "`e[34m"
$NC = "`e[0m" # No Color

# Variables
$BinaryName = "go-template"
$MainPath = "cmd/server/main.go"
$BuildDir = "bin"

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = $NC
    )
    Write-Host "$Color$Message$NC"
}

function Show-Help {
    Write-ColorOutput "Go Template Project" $Blue
    Write-ColorOutput "Available commands:" $Yellow
    Write-ColorOutput "  deps              Install Go dependencies" $Green
    Write-ColorOutput "  install-tools     Install development tools (sqlc, migrate, etc.)" $Green
    Write-ColorOutput "  build             Build the application" $Green
    Write-ColorOutput "  run               Run the application" $Green
    Write-ColorOutput "  run-dev           Run with development settings" $Green
    Write-ColorOutput "  clean             Clean build artifacts" $Green
    Write-ColorOutput "  test              Run tests" $Green
    Write-ColorOutput "  test-coverage     Run tests with coverage" $Green
    Write-ColorOutput "  lint              Run linter" $Green
    Write-ColorOutput "  fmt               Format code" $Green
    Write-ColorOutput "  generate-models   Generate Go models from SQL schema" $Green
    Write-ColorOutput "  migrate-up        Run database migrations up" $Green
    Write-ColorOutput "  migrate-down      Run database migrations down" $Green
    Write-ColorOutput "  migrate-status    Check migration status" $Green
    Write-ColorOutput "  db-create         Create database" $Green
    Write-ColorOutput "  db-drop           Drop database" $Green
    Write-ColorOutput "  docker-build      Build Docker image" $Green
    Write-ColorOutput "  docker-run        Run Docker container" $Green
    Write-ColorOutput "  docker-stop       Stop Docker container" $Green
    Write-ColorOutput "  help              Show this help message" $Green
}

function Install-Dependencies {
    Write-ColorOutput "Installing dependencies..." $Blue
    go mod download
    go mod tidy
    Write-ColorOutput "Dependencies installed!" $Green
}

function Install-Tools {
    Write-ColorOutput "Installing development tools..." $Blue
    go install github.com/kyleconroy/sqlc/cmd/sqlc@latest
    go install -tags 'postgres' github.com/golang-migrate/migrate/v4/cmd/migrate@latest
    go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest
    Write-ColorOutput "Development tools installed!" $Green
}

function Build-Application {
    Write-ColorOutput "Building $BinaryName..." $Blue
    if (!(Test-Path $BuildDir)) {
        New-Item -ItemType Directory -Path $BuildDir
    }
    go build -o "$BuildDir/$BinaryName.exe" $MainPath
    Write-ColorOutput "Build completed!" $Green
}

function Run-Application {
    Write-ColorOutput "Running $BinaryName..." $Blue
    go run $MainPath
}

function Run-Dev {
    Write-ColorOutput "Running in development mode..." $Blue
    $env:SERVER_PORT = "8081"
    $env:LOG_LEVEL = "debug"
    go run $MainPath
}

function Clean-Build {
    Write-ColorOutput "Cleaning..." $Blue
    if (Test-Path $BuildDir) {
        Remove-Item -Recurse -Force $BuildDir
    }
    go clean
    Write-ColorOutput "Clean completed!" $Green
}

function Run-Tests {
    Write-ColorOutput "Running tests..." $Blue
    go test -v ./...
}

function Run-TestCoverage {
    Write-ColorOutput "Running tests with coverage..." $Blue
    go test -v -coverprofile=coverage.out ./...
    go tool cover -html=coverage.out -o coverage.html
    Write-ColorOutput "Coverage report generated: coverage.html" $Green
}

function Run-Lint {
    Write-ColorOutput "Running linter..." $Blue
    golangci-lint run
}

function Format-Code {
    Write-ColorOutput "Formatting code..." $Blue
    go fmt ./...
    goimports -w .
}

function Generate-Models {
    Write-ColorOutput "Generating models from database schema..." $Blue
    if (!(Test-Path "pkg/models/generated")) {
        New-Item -ItemType Directory -Path "pkg/models/generated"
    }
    sqlc generate
    Write-ColorOutput "Models generated successfully!" $Green
}

function Migrate-Up {
    Write-ColorOutput "Running migrations up..." $Blue
    $dbUrl = "postgres://postgres:password@localhost:5432/go_template?sslmode=disable"
    migrate -path migrations -database $dbUrl up
    Write-ColorOutput "Migrations completed!" $Green
}

function Migrate-Down {
    Write-ColorOutput "Running migrations down..." $Blue
    $dbUrl = "postgres://postgres:password@localhost:5432/go_template?sslmode=disable"
    migrate -path migrations -database $dbUrl down
    Write-ColorOutput "Migrations rolled back!" $Green
}

function Migrate-Status {
    Write-ColorOutput "Checking migration status..." $Blue
    $dbUrl = "postgres://postgres:password@localhost:5432/go_template?sslmode=disable"
    migrate -path migrations -database $dbUrl version
}

function Create-Database {
    Write-ColorOutput "Creating database..." $Blue
    createdb -h localhost -p 5432 -U postgres go_template
    Write-ColorOutput "Database created!" $Green
}

function Drop-Database {
    Write-ColorOutput "Dropping database..." $Red
    $confirm = Read-Host "Are you sure? (y/N)"
    if ($confirm -eq "y" -or $confirm -eq "Y") {
        dropdb -h localhost -p 5432 -U postgres go_template
        Write-ColorOutput "Database dropped!" $Green
    } else {
        Write-ColorOutput "Operation cancelled." $Yellow
    }
}

function Build-Docker {
    Write-ColorOutput "Building Docker image..." $Blue
    docker build -t $BinaryName`:latest .
    Write-ColorOutput "Docker image built!" $Green
}

function Run-Docker {
    Write-ColorOutput "Running Docker container..." $Blue
    docker run -p 8080:8080 --name $BinaryName $BinaryName`:latest
}

function Stop-Docker {
    Write-ColorOutput "Stopping Docker container..." $Blue
    docker stop $BinaryName 2>$null
    docker rm $BinaryName 2>$null
}

# Main script logic
$command = $args[0]

switch ($command) {
    "help" { Show-Help }
    "deps" { Install-Dependencies }
    "install-tools" { Install-Tools }
    "build" { Build-Application }
    "run" { Run-Application }
    "run-dev" { Run-Dev }
    "clean" { Clean-Build }
    "test" { Run-Tests }
    "test-coverage" { Run-TestCoverage }
    "lint" { Run-Lint }
    "fmt" { Format-Code }
    "generate-models" { Generate-Models }
    "migrate-up" { Migrate-Up }
    "migrate-down" { Migrate-Down }
    "migrate-status" { Migrate-Status }
    "db-create" { Create-Database }
    "db-drop" { Drop-Database }
    "docker-build" { Build-Docker }
    "docker-run" { Run-Docker }
    "docker-stop" { Stop-Docker }
    default { 
        Write-ColorOutput "Unknown command: $command" $Red
        Show-Help
    }
}
