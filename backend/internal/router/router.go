// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package router

import (
	"database/sql"
	"net/http"

	"github.com/gin-gonic/gin"

	"jilin_trip/backend/internal/config"
	"jilin_trip/backend/internal/handler"
	"jilin_trip/backend/internal/service"
)

// Build wires all handlers and middleware into a gin engine.
func Build(cfg *config.Config, db *sql.DB) *gin.Engine {
	gin.SetMode(gin.ReleaseMode)
	r := gin.Default()

	// CORS for the Flutter dev client (Android emulator hits 10.0.2.2).
	r.Use(corsMiddleware())

	xing := service.NewXingClient(cfg)
	ai := handler.NewAI(xing)
	places := handler.NewPlaces()
	weather := handler.NewWeather(service.NewWeatherClient(cfg))
	reviews := handler.NewReviews(db)
	checkins := handler.NewCheckins(db)

	r.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"status": "ok"})
	})

	api := r.Group("/api")
	api.Use(staticTokenMiddleware(cfg.StaticToken))
	{
		api.POST("/ai/chat", ai.Chat)
		api.POST("/ai/route", ai.Route)
		api.POST("/ai/poster", ai.Poster)
		api.GET("/places", places.List)
		api.GET("/places/:id", places.Get)
		api.GET("/weather", weather.Now)
		api.GET("/places/:id/reviews", reviews.List)
		api.POST("/places/:id/reviews", reviews.Create)
		api.GET("/places/:id/checkins", checkins.ListByPlace)
		api.POST("/places/:id/checkins", checkins.Create)
		api.GET("/checkins", checkins.ListByUser)
	}

	// Uploaded check-in photos. CORS middleware above already applies.
	r.Static("/uploads", "./uploads")

	return r
}

func corsMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		c.Header("Access-Control-Allow-Origin", "*")
		c.Header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
		c.Header("Access-Control-Allow-Headers", "Content-Type, Authorization, X-Static-Token")
		if c.Request.Method == http.MethodOptions {
			c.AbortWithStatus(http.StatusNoContent)
			return
		}
		c.Next()
	}
}

// staticTokenMiddleware is a placeholder auth until JWT lands.
func staticTokenMiddleware(expected string) gin.HandlerFunc {
	return func(c *gin.Context) {
		// Allow browser preflight & health without token.
		token := c.GetHeader("X-Static-Token")
		if token == "" {
			token = c.Query("token")
		}
		if token != expected {
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "unauthorized"})
			return
		}
		c.Next()
	}
}
