// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package service

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"strings"
	"time"

	"jilin_trip/backend/internal/config"
)

// NowWeather is the normalized real-time weather returned to the client.
type NowWeather struct {
	Temp      string `json:"temp"`       // 温度 ℃
	FeelsLike string `json:"feels_like"` // 体感温度
	Humidity  string `json:"humidity"`   // 相对湿度 %
	Text      string `json:"text"`       // 天气状况文字，如 "晴"
	Icon      string `json:"icon"`       // 和风天气图标代码
	WindDir   string `json:"wind_dir"`   // 风向
	WindScale string `json:"wind_scale"` // 风力等级
	ObsTime   string `json:"obs_time"`   // 观测时间
	Mock      bool   `json:"mock"`       // true 表示当前返回的是占位数据
}

// WeatherClient proxies QWeather real-time weather.
type WeatherClient struct {
	cfg    *config.Config
	client *http.Client
}

func NewWeatherClient(cfg *config.Config) *WeatherClient {
	return &WeatherClient{
		cfg:    cfg,
		client: &http.Client{Timeout: 15 * time.Second},
	}
}

type qweatherNowResp struct {
	Code string `json:"code"`
	Now  struct {
		ObsTime   string `json:"obsTime"`
		Temp      string `json:"temp"`
		FeelsLike string `json:"feelsLike"`
		Icon      string `json:"icon"`
		Text      string `json:"text"`
		WindDir   string `json:"windDir"`
		WindScale string `json:"windScale"`
		Humidity  string `json:"humidity"`
	} `json:"now"`
}

// Now fetches real-time weather for a coordinate. When QWEATHER_HOST is not
// configured it returns mock data so the UI stays functional.
func (w *WeatherClient) Now(ctx context.Context, lat, lng float64) (*NowWeather, error) {
	if w.cfg.QWeatherHost == "" || w.cfg.QWeatherKey == "" {
		return mockWeather(), nil
	}

	host := strings.TrimPrefix(strings.TrimPrefix(w.cfg.QWeatherHost, "https://"), "http://")
	endpoint := fmt.Sprintf("https://%s/v7/weather/now", host)
	q := url.Values{}
	q.Set("location", fmt.Sprintf("%.2f,%.2f", lng, lat))
	q.Set("key", w.cfg.QWeatherKey)
	q.Set("lang", "zh")
	q.Set("unit", "m")

	req, err := http.NewRequestWithContext(ctx, http.MethodGet, endpoint+"?"+q.Encode(), nil)
	if err != nil {
		return nil, err
	}
	// Go's transport negotiates gzip automatically and decompresses for us,
	// so we must NOT set Accept-Encoding manually here.
	resp, err := w.client.Do(req)
	if err != nil {
		return nil, fmt.Errorf("call qweather: %w", err)
	}
	defer resp.Body.Close()

	raw, err := io.ReadAll(resp.Body)
	if err != nil {
		return nil, err
	}
	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("qweather status %d: %s", resp.StatusCode, string(raw))
	}

	var qr qweatherNowResp
	if err := json.Unmarshal(raw, &qr); err != nil {
		return nil, fmt.Errorf("decode qweather: %w (body: %s)", err, string(raw))
	}
	if qr.Code != "200" {
		return nil, fmt.Errorf("qweather code %s", qr.Code)
	}

	return &NowWeather{
		Temp:      qr.Now.Temp,
		FeelsLike: qr.Now.FeelsLike,
		Humidity:  qr.Now.Humidity,
		Text:      qr.Now.Text,
		Icon:      qr.Now.Icon,
		WindDir:   qr.Now.WindDir,
		WindScale: qr.Now.WindScale,
		ObsTime:   qr.Now.ObsTime,
		Mock:      false,
	}, nil
}

// mockWeather returns plausible winter data for Jilin City.
func mockWeather() *NowWeather {
	return &NowWeather{
		Temp:      "-6",
		FeelsLike: "-11",
		Humidity:  "72",
		Text:      "小雪",
		Icon:      "400",
		WindDir:   "西北风",
		WindScale: "3",
		ObsTime:   time.Now().Format("2006-01-02T15:04-07:00"),
		Mock:      true,
	}
}