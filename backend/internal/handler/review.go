// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package handler

import (
	"database/sql"
	"net/http"
	"strconv"
	"strings"

	"github.com/gin-gonic/gin"

	"jilin_trip/backend/internal/model"
)

// Reviews handles guide/rating CRUD backed by MySQL.
type Reviews struct {
	db *sql.DB
}

func NewReviews(db *sql.DB) *Reviews { return &Reviews{db: db} }

// List returns reviews for a place plus the average rating and count.
func (h *Reviews) List(c *gin.Context) {
	placeID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid place id"})
		return
	}

	var avg float64
	var count int
	row := h.db.QueryRow(
		`SELECT COALESCE(AVG(rating),0), COUNT(*) FROM reviews WHERE place_id = ?`, placeID)
	if err := row.Scan(&avg, &count); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	rows, err := h.db.Query(
		`SELECT id, place_id, user_name, rating, content,
		        DATE_FORMAT(created_at, '%Y-%m-%d %H:%i')
		 FROM reviews WHERE place_id = ? ORDER BY created_at DESC LIMIT 100`, placeID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	defer rows.Close()

	reviews := make([]model.Review, 0)
	for rows.Next() {
		var r model.Review
		if err := rows.Scan(&r.ID, &r.PlaceID, &r.UserName, &r.Rating, &r.Content, &r.CreatedAt); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}
		reviews = append(reviews, r)
	}

	c.JSON(http.StatusOK, gin.H{
		"reviews": reviews,
		"average": avg,
		"count":   count,
	})
}

type createReviewReq struct {
	UserName string `json:"user_name"`
	Rating   int    `json:"rating"`
	Content  string `json:"content"`
}

// Create adds a review for a place.
func (h *Reviews) Create(c *gin.Context) {
	placeID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid place id"})
		return
	}
	var req createReviewReq
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid body"})
		return
	}

	req.Content = strings.TrimSpace(req.Content)
	req.UserName = strings.TrimSpace(req.UserName)
	if req.Content == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "content is required"})
		return
	}
	if req.UserName == "" {
		req.UserName = "匿名游客"
	}
	if len([]rune(req.UserName)) > 20 {
		req.UserName = string([]rune(req.UserName)[:20])
	}
	if len([]rune(req.Content)) > 1000 {
		req.Content = string([]rune(req.Content)[:1000])
	}
	if req.Rating < 1 {
		req.Rating = 1
	}
	if req.Rating > 5 {
		req.Rating = 5
	}

	res, err := h.db.Exec(
		`INSERT INTO reviews (place_id, user_name, rating, content) VALUES (?, ?, ?, ?)`,
		placeID, req.UserName, req.Rating, req.Content)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	id, _ := res.LastInsertId()

	var created model.Review
	err = h.db.QueryRow(
		`SELECT id, place_id, user_name, rating, content,
		        DATE_FORMAT(created_at, '%Y-%m-%d %H:%i')
		 FROM reviews WHERE id = ?`, id).
		Scan(&created.ID, &created.PlaceID, &created.UserName, &created.Rating, &created.Content, &created.CreatedAt)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	c.JSON(http.StatusCreated, gin.H{"review": created})
}