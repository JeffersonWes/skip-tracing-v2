package config

import (
	"log"
	"os"

	"github.com/joho/godotenv"
)

type Config struct {
	DBUser     string
	DBPassword string
	DBName     string
	DBHost     string
	DBPort     string
	DBSSLMode  string
	ServerPort string
}

// Required environment variables
var requiredEnvVars = []string{
	"DB_USER",
	"DB_PASSWORD",
	"DB_NAME",
	"DB_HOST",
	"DB_PORT",
	"DB_SSLMODE",
	"SERVER_PORT",
}

func LoadConfig() Config {
	// Load .env file (required for local development)
	if err := godotenv.Load(); err != nil {
		log.Println("Warning: No .env file found, expecting environment variables to be set")
	}

	// Validate all required environment variables are set
	var missing []string
	for _, key := range requiredEnvVars {
		if os.Getenv(key) == "" {
			missing = append(missing, key)
		}
	}
	if len(missing) > 0 {
		log.Fatalf("Missing required environment variables: %v\nPlease ensure .env file exists or set them manually.", missing)
	}

	return Config{
		DBUser:     os.Getenv("DB_USER"),
		DBPassword: os.Getenv("DB_PASSWORD"),
		DBName:     os.Getenv("DB_NAME"),
		DBHost:     os.Getenv("DB_HOST"),
		DBPort:     os.Getenv("DB_PORT"),
		DBSSLMode:  os.Getenv("DB_SSLMODE"),
		ServerPort: os.Getenv("SERVER_PORT"),
	}
}
