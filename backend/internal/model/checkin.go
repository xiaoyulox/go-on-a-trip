// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package model

// Checkin is a photo check-in taken by a user at a landmark of a scenic spot.
type Checkin struct {
	ID        int64   `json:"id"`
	PlaceID   int64   `json:"place_id"`
	PlaceName string  `json:"place_name"`
	Landmark  string  `json:"landmark"`
	UserName  string  `json:"user_name"`
	PhotoURL  string  `json:"photo_url"`
	Note      string  `json:"note"`
	Lat       float64 `json:"lat"`
	Lng       float64 `json:"lng"`
	Demo      bool    `json:"demo"`
	CreatedAt string  `json:"created_at"`
}