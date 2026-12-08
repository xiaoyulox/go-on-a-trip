// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package model

// Attraction is a static scenic spot in Jilin City.
type Attraction struct {
	ID             int64   `json:"id"`
	Name           string  `json:"name"`
	Lat            float64 `json:"lat"`
	Lng            float64 `json:"lng"`
	Intro          string  `json:"intro"`
	ImageURL       string  `json:"image_url"`
	Recommendation float64 `json:"recommendation"`
	// Category is one of the six spot categories (see Category* constants).
	Category string `json:"category"`
	// Landmark is the iconic building/tower used as the check-in target.
	Landmark    string  `json:"landmark"`
	LandmarkLat float64 `json:"landmark_lat"`
	LandmarkLng float64 `json:"landmark_lng"`
}

// Spot categories. The frontend maps each one to an icon.
const (
	CategoryCityForest = "城市山林"
	CategoryHeritage   = "人文古迹"
	CategoryRime       = "雾凇观景"
	CategoryResort     = "旅游度假"
	CategoryMuseum     = "文博展馆"
	CategoryLeisure    = "城市休闲"
)
