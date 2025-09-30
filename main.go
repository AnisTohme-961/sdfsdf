package main

import (
	"context"
	"log"
	"time"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"

	"flutter_project_backend/routes"
	"flutter_project_backend/seed"
)

func main() {
	clientOptions := options.Client().ApplyURI("mongodb://localhost:27017")
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	client, err := mongo.Connect(ctx, clientOptions)
	if err != nil {
		log.Fatal(err)
	}

	db := client.Database("Egoty")
	languageCollection := db.Collection("languages")
	countryCollection := db.Collection("countries")
	// translationCollection := db.Collection("translations")

	if err := seed.SeedLanguages(languageCollection); err != nil {
		log.Fatal("Failed to seed languages:", err)
	}

	if err := seed.SeedCountries(countryCollection); err != nil {
		log.Fatal("Failed to seed countries:", err)
	}
	// Create Gin engine
	r := gin.Default()

	// --- CORS middleware ---
	r.Use(cors.New(cors.Config{
		AllowOrigins:     []string{"http://localhost:50279"},
		AllowMethods:     []string{"GET", "POST", "PUT", "DELETE"},
		AllowHeaders:     []string{"Origin", "Content-Type", "Accept"},
		AllowCredentials: true,
	}))
	// ----------------------

	// Register routes with collections
	routes.LanguageRoutes(r, languageCollection)
	routes.CountryRoutes(r, countryCollection)
	routes.CodeRoutes(r)

	r.Static("/flags", "./assets/images/flags")
	r.Static("/flags2", "./assets/images/flags2")

	r.Run(":8080")
}
