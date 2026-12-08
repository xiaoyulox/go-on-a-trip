// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package handler

import (
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"

	"jilin_trip/backend/internal/model"
)

// Places serves the hardcoded scenic spots. Later this can be backed by MySQL.
type Places struct{}

func NewPlaces() *Places { return &Places{} }

var spots = []model.Attraction{
	{ID: 1, Name: "北山", Lat: 43.8486, Lng: 126.5518, Intro: "吉林北山风景区，集寺庙、园林于一体，春季赏玫瑰、冬季观雪景，是吉林市民休闲登高的首选地。", ImageURL: "", Recommendation: 4.6,
		Landmark: "揽月亭", LandmarkLat: 43.8492, LandmarkLng: 126.5527},
	{ID: 2, Name: "松花湖", Lat: 43.7184, Lng: 126.9442, Intro: "丰满水电站形成的大型人工湖，湖光山色、水产丰富，夏季乘船游湖、冬季冰上捕鱼。", ImageURL: "", Recommendation: 4.7,
		Landmark: "丰满大坝观景台", LandmarkLat: 43.7191, LandmarkLng: 126.9449},
	{ID: 3, Name: "北大湖", Lat: 43.3621, Lng: 126.6332, Intro: "北大湖滑雪场，国内顶级滑雪胜地，雪质松软、雪道丰富，是冬季滑雪与赛事的热门目的地。", ImageURL: "", Recommendation: 4.8,
		Landmark: "滑雪场主峰观景台", LandmarkLat: 43.3629, LandmarkLng: 126.6340},
	{ID: 4, Name: "雾凇岛", Lat: 43.9389, Lng: 126.7655, Intro: "雾凇岛是中国四大自然奇观之一雾凇的最佳观赏地，冬季沿江树木银装素裹、宛若仙境。", ImageURL: "", Recommendation: 4.9,
		Landmark: "观凇台", LandmarkLat: 43.9396, LandmarkLng: 126.7662},
}

// findSpot returns a spot by id.
func findSpot(id int64) (model.Attraction, bool) {
	for _, s := range spots {
		if s.ID == id {
			return s, true
		}
	}
	return model.Attraction{}, false
}

// List returns all attractions.
func (p *Places) List(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{"places": spots})
}

// Get returns one attraction by id.
func (p *Places) Get(c *gin.Context) {
	idParam := c.Param("id")
	id, err := strconv.ParseInt(idParam, 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid id"})
		return
	}
	if s, ok := findSpot(id); ok {
		c.JSON(http.StatusOK, gin.H{"place": s})
		return
	}
	c.JSON(http.StatusNotFound, gin.H{"error": "place not found"})
}