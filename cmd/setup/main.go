package main

import (
	"log"

	"go-template/pkg/config"
	"go-template/pkg/database"
	"go-template/pkg/migrations"
)

func main() {
	// Load configuration
	cfg := config.Load()

	// Initialize database connection
	db, err := database.NewDB(cfg)
	if err != nil {
		log.Fatal("Failed to connect to database:", err)
	}
	defer db.Close()

	// Run migrations
	migrator, err := migrations.NewMigrator(cfg)
	if err != nil {
		log.Fatal("Failed to create migrator:", err)
	}
	defer migrator.Close()

	// Run migrations up
	if err := migrator.Up(); err != nil {
		log.Fatal("Failed to run migrations:", err)
	}

	log.Println("Database setup completed successfully!")
}
