// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package service

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"time"

	"jilin_trip/backend/internal/config"
)

// Message is one chat turn.
type Message struct {
	Role    string `json:"role"`
	Content string `json:"content"`
}

// chatRequest follows the OpenAI-compatible schema required by Tianyi Xing.
type chatRequest struct {
	Model       string    `json:"model"`
	Messages    []Message `json:"messages"`
	Stream      bool      `json:"stream"`
	MaxTokens   int       `json:"max_tokens,omitempty"`
	Temperature float64   `json:"temperature,omitempty"`
	Thinking    *thinking `json:"thinking,omitempty"`
}

// thinking toggles the model's chain-of-thought. Disabling it greatly
// reduces latency for simple route/chat tasks.
type thinking struct {
	Type string `json:"type"` // enabled | disabled
}

type xingResponse struct {
	Choices []struct {
		Message Message `json:"message"`
	} `json:"choices"`
	Error *struct {
		Message string `json:"message"`
		Code    any    `json:"code"`
	} `json:"error"`
}

// XingClient proxies requests to Tianyi Xing OpenAI-compatible endpoint.
type XingClient struct {
	cfg    *config.Config
	client *http.Client
}

func NewXingClient(cfg *config.Config) *XingClient {
	return &XingClient{
		cfg: cfg,
		client: &http.Client{
			// Thinking model can take a while on long route generation.
			Timeout: 180 * time.Second,
		},
	}
}

// ChatOption tunes a single request.
type ChatOption func(*chatRequest)

// WithThinking enables/disables chain-of-thought. Disabling speeds up simple answers.
func WithThinking(enabled bool) ChatOption {
	return func(r *chatRequest) {
		t := "disabled"
		if enabled {
			t = "enabled"
		}
		r.Thinking = &thinking{Type: t}
	}
}

// WithMaxTokens caps the output length.
func WithMaxTokens(n int) ChatOption {
	return func(r *chatRequest) {
		r.MaxTokens = n
	}
}

// WithTemperature sets sampling temperature.
func WithTemperature(v float64) ChatOption {
	return func(r *chatRequest) {
		r.Temperature = v
	}
}

// Chat sends messages and returns the assistant reply text.
func (x *XingClient) Chat(ctx context.Context, messages []Message, opts ...ChatOption) (string, error) {
	reqBody := chatRequest{
		Model:    x.cfg.XingModel,
		Messages: messages,
		Stream:   false,
	}
	for _, o := range opts {
		o(&reqBody)
	}
	buf, err := json.Marshal(reqBody)
	if err != nil {
		return "", fmt.Errorf("marshal request: %w", err)
	}

	req, err := http.NewRequestWithContext(ctx, http.MethodPost, x.cfg.XingBaseURL, bytes.NewReader(buf))
	if err != nil {
		return "", err
	}
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("Authorization", "Bearer "+x.cfg.XingAPIKey)
	// Tianyi docs recommend a UA to avoid the WAF rejecting plain clients.
	req.Header.Set("User-Agent", "JilinTrip-Backend/1.0")

	resp, err := x.client.Do(req)
	if err != nil {
		return "", fmt.Errorf("call xing: %w", err)
	}
	defer resp.Body.Close()

	raw, _ := io.ReadAll(resp.Body)
	if resp.StatusCode != http.StatusOK {
		return "", fmt.Errorf("xing returned status %d: %s", resp.StatusCode, string(raw))
	}

	var xr xingResponse
	if err := json.Unmarshal(raw, &xr); err != nil {
		return "", fmt.Errorf("decode xing response: %w (body: %s)", err, string(raw))
	}
	if xr.Error != nil {
		return "", fmt.Errorf("xing error: %s", xr.Error.Message)
	}
	if len(xr.Choices) == 0 {
		return "", fmt.Errorf("xing returned no choices: %s", string(raw))
	}
	return xr.Choices[0].Message.Content, nil
}
