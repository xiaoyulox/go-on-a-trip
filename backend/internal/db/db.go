// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package db

import (
	"database/sql"
	"time"

	_ "github.com/go-sql-driver/mysql"
)

// Open connects to MySQL and ensures the schema exists.
func Open(dsn string) (*sql.DB, error) {
	conn, err := sql.Open("mysql", dsn)
	if err != nil {
		return nil, err
	}
	conn.SetMaxOpenConns(10)
	conn.SetMaxIdleConns(5)
	conn.SetConnMaxLifetime(time.Hour)

	if err := conn.Ping(); err != nil {
		return nil, err
	}
	if err := migrate(conn); err != nil {
		return nil, err
	}
	return conn, nil
}

func migrate(conn *sql.DB) error {
	const reviews = `CREATE TABLE IF NOT EXISTS reviews (
		id BIGINT AUTO_INCREMENT PRIMARY KEY,
		place_id BIGINT NOT NULL,
		user_name VARCHAR(64) NOT NULL,
		rating TINYINT NOT NULL,
		content TEXT NOT NULL,
		created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
		INDEX idx_place (place_id, created_at)
	) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`
	if _, err := conn.Exec(reviews); err != nil {
		return err
	}

	const checkins = `CREATE TABLE IF NOT EXISTS checkins (
		id BIGINT AUTO_INCREMENT PRIMARY KEY,
		place_id BIGINT NOT NULL,
		landmark VARCHAR(64) NOT NULL DEFAULT '',
		user_name VARCHAR(64) NOT NULL,
		photo_url VARCHAR(255) NOT NULL,
		note VARCHAR(500) NOT NULL DEFAULT '',
		lat DOUBLE NOT NULL DEFAULT 0,
		lng DOUBLE NOT NULL DEFAULT 0,
		demo TINYINT(1) NOT NULL DEFAULT 0,
		created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
		INDEX idx_place (place_id, created_at),
		INDEX idx_user (user_name, created_at)
	) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`
	_, err := conn.Exec(checkins)
	return err
}