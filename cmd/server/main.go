package main

import (
	"fmt"
	"log"
	"net/http"

	"github.com/gin-gonic/gin"
	"go-template/internal/handlers"
	"go-template/internal/middleware"
	"go-template/pkg/config"
	"go-template/pkg/logger"
)

func main() {
	// Load configuration
	cfg := config.Load()
	
	// Initialize logger
	logger := logger.New()
	logger.Info("Starting application with config: %+v", cfg)

	// Set Gin mode based on environment
	if cfg.Log.Level == "debug" {
		gin.SetMode(gin.DebugMode)
	} else {
		gin.SetMode(gin.ReleaseMode)
	}

	// Create router
	router := gin.New()

	// Add middleware
	router.Use(middleware.LoggingMiddleware())
	router.Use(middleware.CORSMiddleware())
	router.Use(gin.Recovery())

	// Initialize handlers
	userHandler := handlers.NewUserHandler()

	// Setup routes
	setupRoutes(router, userHandler)

	// Start server
	addr := fmt.Sprintf("%s:%s", cfg.Server.Host, cfg.Server.Port)
	logger.Info("Server starting on %s", addr)
	
	if err := router.Run(addr); err != nil {
		logger.Error("Failed to start server: %v", err)
		log.Fatal(err)
	}
}

func setupRoutes(router *gin.Engine, userHandler *handlers.UserHandler) {
	// Health check
	router.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"status": "healthy",
			"framework": "Gin",
		})
	})

	// API routes
	v1 := router.Group("/api/v1")
	{
		// User routes
		users := v1.Group("/users")
		{
			users.GET("", userHandler.GetUsers)
			users.POST("", userHandler.CreateUser)
			users.GET("/:id", userHandler.GetUser)
			users.PUT("/:id", userHandler.UpdateUser)
			users.DELETE("/:id", userHandler.DeleteUser)
		}
	}
}
