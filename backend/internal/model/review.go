// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package model

// Review is a user's guide / rating for a scenic spot.
type Review struct {
	ID        int64  `json:"id"`
	PlaceID   int64  `json:"place_id"`
	UserName  string `json:"user_name"`
	Rating    int    `json:"rating"`
	Content   string `json:"content"`
	CreatedAt string `json:"created_at"`
}