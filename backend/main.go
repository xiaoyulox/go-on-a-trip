// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package main

import (
	"log"

	"jilin_trip/backend/internal/config"
	"jilin_trip/backend/internal/db"
	"jilin_trip/backend/internal/router"
)

func main() {
	cfg := config.Load()

	conn, err := db.Open(cfg.MySQLDSN)
	if err != nil {
		log.Fatalf("mysql connect failed: %v", err)
	}
	defer conn.Close()

	r := router.Build(cfg, conn)
	addr := ":" + cfg.Port
	log.Printf("Jilin Trip backend listening on %s", addr)
	if err := r.Run(addr); err != nil {
		log.Fatalf("server failed: %v", err)
	}
}
