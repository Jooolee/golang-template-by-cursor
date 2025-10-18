@echo off
REM Go Template Project - Windows Batch Script
REM This script provides a simple way to run PowerShell commands without typing the full command

if "%1"=="" (
    echo Go Template Project - Windows Helper
    echo.
    echo Usage: run.bat [command]
    echo.
    echo Available commands:
    echo   help              Show help message
    echo   deps              Install Go dependencies
    echo   install-tools     Install development tools
    echo   build             Build the application
    echo   run               Run the application
    echo   run-dev           Run in development mode
    echo   clean             Clean build artifacts
    echo   test              Run tests
    echo   test-coverage     Run tests with coverage
    echo   lint              Run linter
    echo   fmt               Format code
    echo   generate-models   Generate Go models from SQL
    echo   migrate-up        Run database migrations
    echo   migrate-down      Rollback database migrations
    echo   migrate-status    Check migration status
    echo   db-create         Create database
    echo   db-drop           Drop database
    echo   docker-build      Build Docker image
    echo   docker-run        Run Docker container
    echo   docker-stop       Stop Docker container
    echo.
    echo Examples:
    echo   run.bat help
    echo   run.bat deps
    echo   run.bat run
    echo.
    goto :eof
)

powershell -ExecutionPolicy Bypass -File scripts.ps1 %*
