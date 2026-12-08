// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package handler

import (
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"

	"jilin_trip/backend/internal/service"
)

// Weather serves real-time weather for a coordinate.
type Weather struct {
	client *service.WeatherClient
}

func NewWeather(client *service.WeatherClient) *Weather {
	return &Weather{client: client}
}

// Now godoc
// @Summary 实时天气
// @Description 根据经纬度返回温度/湿度/天气状态，QWeather 未配置时返回 mock
// @Tags weather
// @Param lat query number true "纬度"
// @Param lng query number true "经度"
// @Success 200 {object} service.NowWeather
// @Router /api/weather [get]
func (w *Weather) Now(c *gin.Context) {
	lat, err1 := strconv.ParseFloat(c.Query("lat"), 64)
	lng, err2 := strconv.ParseFloat(c.Query("lng"), 64)
	if err1 != nil || err2 != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "lat and lng are required numbers"})
		return
	}
	data, err := w.client.Now(c.Request.Context(), lat, lng)
	if err != nil {
		c.JSON(http.StatusBadGateway, gin.H{"error": err.Error()})
		return
	}
	c.JSON(http.StatusOK, data)
}