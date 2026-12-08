// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package handler

import (
	"database/sql"
	"fmt"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/gin-gonic/gin"

	"jilin_trip/backend/internal/model"
)

// Checkins stores photo check-ins taken at a spot's landmark.
type Checkins struct {
	db *sql.DB
}

func NewCheckins(db *sql.DB) *Checkins { return &Checkins{db: db} }

// uploadDir is relative to the process working directory (project root).
const uploadDir = "./uploads"

const checkinColumns = `id, place_id, landmark, user_name, photo_url, note, lat, lng, demo,
	DATE_FORMAT(created_at, '%Y-%m-%d %H:%i')`

func scanCheckin(sc interface{ Scan(...any) error }) (model.Checkin, error) {
	var ck model.Checkin
	err := sc.Scan(&ck.ID, &ck.PlaceID, &ck.Landmark, &ck.UserName,
		&ck.PhotoURL, &ck.Note, &ck.Lat, &ck.Lng, &ck.Demo, &ck.CreatedAt)
	if spot, ok := findSpot(ck.PlaceID); ok {
		ck.PlaceName = spot.Name
	}
	return ck, err
}

// Create accepts a multipart photo plus metadata and saves a check-in.
func (h *Checkins) Create(c *gin.Context) {
	placeID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid place id"})
		return
	}
	spot, ok := findSpot(placeID)
	if !ok {
		c.JSON(http.StatusNotFound, gin.H{"error": "place not found"})
		return
	}

	file, err := c.FormFile("photo")
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "photo is required"})
		return
	}
	if file.Size > 15<<20 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "photo too large (max 15MB)"})
		return
	}
	ext := strings.ToLower(filepath.Ext(file.Filename))
	switch ext {
	case ".jpg", ".jpeg", ".png", ".webp", ".gif":
	default:
		c.JSON(http.StatusBadRequest, gin.H{"error": "unsupported image type"})
		return
	}

	userName := strings.TrimSpace(c.PostForm("user_name"))
	if userName == "" {
		userName = "匿名游客"
	}
	if len([]rune(userName)) > 20 {
		userName = string([]rune(userName)[:20])
	}
	note := strings.TrimSpace(c.PostForm("note"))
	if len([]rune(note)) > 200 {
		note = string([]rune(note)[:200])
	}
	lat, _ := strconv.ParseFloat(c.PostForm("lat"), 64)
	lng, _ := strconv.ParseFloat(c.PostForm("lng"), 64)
	demo := c.PostForm("demo") == "1" || c.PostForm("demo") == "true"

	if err := os.MkdirAll(uploadDir, 0o755); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	name := fmt.Sprintf("p%d_%d%s", placeID, time.Now().UnixNano(), ext)
	dst := filepath.Join(uploadDir, name)
	if err := c.SaveUploadedFile(file, dst); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	photoURL := "/uploads/" + name

	res, err := h.db.Exec(
		`INSERT INTO checkins (place_id, landmark, user_name, photo_url, note, lat, lng, demo)
		 VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
		placeID, spot.Landmark, userName, photoURL, note, lat, lng, demo)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	id, _ := res.LastInsertId()

	ck, err := scanCheckin(h.db.QueryRow(
		`SELECT `+checkinColumns+` FROM checkins WHERE id = ?`, id))
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	c.JSON(http.StatusCreated, gin.H{"checkin": ck})
}

// ListByPlace returns all check-ins of one spot (visible to everyone).
func (h *Checkins) ListByPlace(c *gin.Context) {
	placeID, err := strconv.ParseInt(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid place id"})
		return
	}
	rows, err := h.db.Query(
		`SELECT `+checkinColumns+` FROM checkins WHERE place_id = ?
		 ORDER BY created_at DESC LIMIT 100`, placeID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	defer rows.Close()

	list := make([]model.Checkin, 0)
	for rows.Next() {
		ck, err := scanCheckin(rows)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}
		list = append(list, ck)
	}
	c.JSON(http.StatusOK, gin.H{"checkins": list, "count": len(list)})
}

// ListByUser returns the photo wall of one nickname.
// Empty user_name returns the latest check-ins of all users.
func (h *Checkins) ListByUser(c *gin.Context) {
	userName := strings.TrimSpace(c.Query("user_name"))

	var (
		rows *sql.Rows
		err  error
	)
	if userName == "" {
		rows, err = h.db.Query(
			`SELECT ` + checkinColumns + ` FROM checkins ORDER BY created_at DESC LIMIT 100`)
	} else {
		rows, err = h.db.Query(
			`SELECT `+checkinColumns+` FROM checkins WHERE user_name = ?
			 ORDER BY created_at DESC LIMIT 100`, userName)
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	defer rows.Close()

	list := make([]model.Checkin, 0)
	for rows.Next() {
		ck, err := scanCheckin(rows)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}
		list = append(list, ck)
	}
	c.JSON(http.StatusOK, gin.H{"checkins": list, "count": len(list)})
}