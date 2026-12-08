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
	// Landmark is the iconic building/tower used as the check-in target.
	Landmark     string  `json:"landmark"`
	LandmarkLat  float64 `json:"landmark_lat"`
	LandmarkLng  float64 `json:"landmark_lng"`
}
