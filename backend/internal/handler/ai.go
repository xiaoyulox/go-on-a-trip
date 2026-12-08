// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package handler

import (
	"encoding/json"
	"errors"
	"net/http"
	"strconv"
	"strings"

	"github.com/gin-gonic/gin"

	"jilin_trip/backend/internal/service"
)

// errPosterCopy 表示模型输出无法解析成海报文案。
var errPosterCopy = errors.New("cannot parse poster copy")

const guideSystemPrompt = `你是"吉林市文旅"的AI导游，专门为游客介绍吉林市的景点、美食、交通和出行建议。
景点可参考：城市山林（北山公园、龙潭山公园、朱雀山国家森林公园）、人文古迹（玄天岭文化公园、吉林市天主教堂、吉林文庙、阿什哈达摩崖石刻）、雾凇观景（雾凇岛、万缕银丝）、旅游度假（松花湖度假区、北大湖滑雪场）、文博展馆（吉林市博物馆）、城市休闲（长白岛湿地公园、江滨公园、江城广场）。
请用简洁、热情、口语化的中文回答。当游客问路线时，请按天数或半天为单位给出可执行的安排，包含交通方式和预计时长。
如果游客问题与旅游无关，也请友好地引导回吉林市旅游话题。`

// AI handles chat and route-generation requests.
type AI struct {
	xing *service.XingClient
}

func NewAI(xing *service.XingClient) *AI {
	return &AI{xing: xing}
}

type chatReq struct {
	Message string `json:"message" binding:"required"`
}

// Chat godoc
// @Summary AI导游问答
// @Description 转发到天翼星辰 Xing4.1-Preview
// @Tags ai
// @Param body body chatReq true "用户消息"
// @Success 200 {object} object
// @Router /api/ai/chat [post]
func (a *AI) Chat(c *gin.Context) {
	var req chatReq
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "message is required"})
		return
	}
	msgs := []service.Message{
		{Role: "system", Content: guideSystemPrompt},
		{Role: "user", Content: req.Message},
	}
	// Simple Q&A: disable thinking for low latency.
	reply, err := a.xing.Chat(c.Request.Context(), msgs,
		service.WithThinking(false),
		service.WithMaxTokens(1024),
		service.WithTemperature(0.7),
	)
	if err != nil {
		c.JSON(http.StatusBadGateway, gin.H{"error": err.Error()})
		return
	}
	c.JSON(http.StatusOK, gin.H{"reply": reply})
}

type routeReq struct {
	Days   int    `json:"days"`
	Theme  string `json:"theme"`
	Budget string `json:"budget"`
}

// Route godoc
// @Summary AI生成旅游路线
// @Description 根据天数/主题/预算生成吉林市游玩路线
// @Tags ai
// @Param body body routeReq true "路线参数"
// @Success 200 {object} object
// @Router /api/ai/route [post]
func (a *AI) Route(c *gin.Context) {
	var req routeReq
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid body"})
		return
	}
	if req.Days <= 0 {
		req.Days = 1
	}
	prompt := buildRoutePrompt(req)
	msgs := []service.Message{
		{Role: "system", Content: guideSystemPrompt},
		{Role: "user", Content: prompt},
	}
	// Route generation: keep thinking on but cap output to avoid very long waits.
	reply, err := a.xing.Chat(c.Request.Context(), msgs,
		service.WithThinking(true),
		service.WithMaxTokens(2048),
		service.WithTemperature(0.7),
	)
	if err != nil {
		c.JSON(http.StatusBadGateway, gin.H{"error": err.Error()})
		return
	}
	c.JSON(http.StatusOK, gin.H{"route": reply})
}

func buildRoutePrompt(req routeReq) string {
	s := "请为我定制一条吉林市的旅游路线。"
	s += "天数：" + strconv.Itoa(req.Days) + "天。"
	if req.Theme != "" {
		s += "主题偏好：" + req.Theme + "。"
	}
	if req.Budget != "" {
		s += "预算档位：" + req.Budget + "。"
	}
	s += "请按天拆分，每天列出景点（北山公园/龙潭山公园/吉林文庙/雾凇岛/松花湖度假区等）、交通方式、用餐建议和预计用时。"
	return s
}

// posterReq 是海报文案生成请求。
type posterReq struct {
	PlaceName string `json:"place_name"`
	Landmark  string `json:"landmark"`
	Note      string `json:"note"`
	Vibe      string `json:"vibe"` // 可选：风格倾向，如“文艺”“热血”“治愈”
}

// posterCopy 是前端海报模板需要的文案字段。
type posterCopy struct {
	Title    string   `json:"title"`
	Subtitle string   `json:"subtitle"`
	Tags     []string `json:"tags"`
	Quote    string   `json:"quote"`
}

const posterSystemPrompt = `你是旅行海报文案设计师，为"吉林市文旅"App 生成中文海报文案。
只输出一个 JSON 对象，不要 markdown 代码块，不要任何解释文字。
JSON 格式：{"title":"主标题","subtitle":"副标题","tags":["标签1","标签2","标签3"],"quote":"一句短句"}
要求：主标题不超过 12 字；副标题不超过 26 字；标签 3 个，每个不超过 6 字；短句不超过 20 字；
语言有画面感和东北冰雪旅行气息；不要使用 emoji 和英文引号。`

// Poster 生成 AI 海报文案（纯文本，前端负责排版成图）。
func (a *AI) Poster(c *gin.Context) {
	var req posterReq
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid body"})
		return
	}
	req.PlaceName = strings.TrimSpace(req.PlaceName)
	if req.PlaceName == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "place_name is required"})
		return
	}

	prompt := "景点：" + req.PlaceName + "。"
	if req.Landmark != "" {
		prompt += "打卡地标：" + req.Landmark + "。"
	}
	if req.Note != "" {
		prompt += "游客配文：" + req.Note + "。"
	}
	if req.Vibe != "" {
		prompt += "风格倾向：" + req.Vibe + "。"
	}
	prompt += "请据此生成海报文案。"

	msgs := []service.Message{
		{Role: "system", Content: posterSystemPrompt},
		{Role: "user", Content: prompt},
	}
	reply, err := a.xing.Chat(c.Request.Context(), msgs,
		service.WithThinking(false),
		service.WithMaxTokens(512),
		service.WithTemperature(0.9),
	)
	if err != nil {
		c.JSON(http.StatusBadGateway, gin.H{"error": err.Error()})
		return
	}

	copy, err := parsePosterCopy(reply)
	if err != nil {
		c.JSON(http.StatusOK, gin.H{"poster": fallbackPosterCopy(req), "fallback": true})
		return
	}
	c.JSON(http.StatusOK, gin.H{"poster": copy, "fallback": false})
}

// parsePosterCopy 容错解析模型返回的 JSON（可能带 ```json 包裹或前后多余文字）。
func parsePosterCopy(raw string) (posterCopy, error) {
	start := strings.Index(raw, "{")
	end := strings.LastIndex(raw, "}")
	if start < 0 || end <= start {
		return posterCopy{}, errPosterCopy
	}
	var pc posterCopy
	if err := json.Unmarshal([]byte(raw[start:end+1]), &pc); err != nil {
		return posterCopy{}, err
	}
	if strings.TrimSpace(pc.Title) == "" {
		return posterCopy{}, errPosterCopy
	}
	if len(pc.Tags) > 4 {
		pc.Tags = pc.Tags[:4]
	}
	return pc, nil
}

// fallbackPosterCopy 在模型输出不可解析时给出可直接用的兜底文案。
func fallbackPosterCopy(req posterReq) posterCopy {
	return posterCopy{
		Title:    "我在" + req.PlaceName,
		Subtitle: "把吉林的冬天，留在这张照片里",
		Tags:     []string{"吉林市", req.PlaceName, "旅行打卡"},
		Quote:    "来都来了，拍一张再走",
	}
}
