// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package config

import (
	"os"
	"strings"
)

// Config holds all runtime configuration loaded from environment / .env
type Config struct {
	Port         string
	XingBaseURL  string
	XingAPIKey   string
	XingModel    string
	MySQLDSN     string
	StaticToken  string

	// QWeather (和风天气). Host is the developer's dedicated API host from the
	// QWeather console (Settings -> API Host), e.g. "abc123.re.qweatherapi.com".
	QWeatherHost string
	QWeatherKey  string
}

// Load reads environment variables. A minimal .env parser is used so we do not
// add a heavy dependency; values already present in the real environment win.
func Load() *Config {
	loadDotEnv("backend/.env")
	loadDotEnv(".env")

	return &Config{
		Port:         getEnv("PORT", "8080"),
		XingBaseURL:   getEnv("XING_BASE_URL", "https://api-maas.teleai.com.cn/v1/chat/completions"),
		XingAPIKey:    getEnv("XING_API_KEY", ""),
		XingModel:     getEnv("XING_MODEL", "Xing4.1-Preview"),
		MySQLDSN:      getEnv("MYSQL_DSN", "root@tcp(127.0.0.1:3306)/jilin_trip?charset=utf8mb4&parseTime=True&loc=Local"),
		StaticToken:   getEnv("STATIC_TOKEN", "dev-static-token-2026"),
		QWeatherHost:  getEnv("QWEATHER_HOST", ""),
		QWeatherKey:   getEnv("QWEATHER_KEY", ""),
	}
}

func getEnv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

// loadDotEnv parses a KEY=VALUE file if it exists. It never overrides vars
// already set in the process environment.
func loadDotEnv(path string) {
	data, err := os.ReadFile(path)
	if err != nil {
		return
	}
	for _, line := range strings.Split(string(data), "\n") {
		line = strings.TrimSpace(line)
		if line == "" || strings.HasPrefix(line, "#") {
			continue
		}
		eq := strings.IndexByte(line, '=')
		if eq < 0 {
			continue
		}
		key := strings.TrimSpace(line[:eq])
		val := strings.TrimSpace(line[eq+1:])
		if _, ok := os.LookupEnv(key); !ok {
			_ = os.Setenv(key, val)
		}
	}
}
