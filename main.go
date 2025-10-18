package main

import (
	"net/http"
	"os"
	"time"

	"github.com/gin-gonic/gin"
)

// Config holds application configuration
type Config struct {
	Port     string
	Host     string
	LogLevel string
}

// App represents the application
type App struct {
	config *Config
	router *gin.Engine
}

// NewApp creates a new application instance
func NewApp(config *Config) *App {
	// Set Gin mode based on environment
	if config.LogLevel == "debug" {
		gin.SetMode(gin.DebugMode)
	} else {
		gin.SetMode(gin.ReleaseMode)
	}

	app := &App{
		config: config,
		router: gin.Default(),
	}
	
	app.setupRoutes()
	return app
}

// setupRoutes configures the HTTP routes
func (a *App) setupRoutes() {
	// Health check endpoint
	a.router.GET("/health", a.handleHealth)
	
	// API v1 routes
	v1 := a.router.Group("/api/v1")
	{
		v1.GET("/status", a.handleStatus)
	}
	
	// Root endpoint
	a.router.GET("/", a.handleHome)
}

// handleHome handles the home page request
func (a *App) handleHome(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"message":   "Welcome to Go Template API",
		"timestamp": time.Now().Format(time.RFC3339),
		"framework": "Gin",
	})
}

// handleHealth handles health check requests
func (a *App) handleHealth(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"status":    "healthy",
		"timestamp": time.Now().Format(time.RFC3339),
	})
}

// handleStatus handles status requests
func (a *App) handleStatus(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"status":    "running",
		"version":   "1.0.0",
		"timestamp": time.Now().Format(time.RFC3339),
		"config":    a.config,
		"framework": "Gin",
	})
}

// Run starts the HTTP server
func (a *App) Run() error {
	addr := a.config.Host + ":" + a.config.Port
	return a.router.Run(addr)
}

func main() {
	// Load configuration
	config := &Config{
		Port:     getEnv("PORT", "8080"),
		Host:     getEnv("HOST", "localhost"),
		LogLevel: getEnv("LOG_LEVEL", "info"),
	}

	// Create and run the application
	app := NewApp(config)
	
	if err := app.Run(); err != nil {
		panic("Failed to start server: " + err.Error())
	}
}

// getEnv gets an environment variable or returns a default value
func getEnv(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
}
