// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

package handler

import (
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"

	"jilin_trip/backend/internal/model"
)

// Places serves the hardcoded scenic spots. Later this can be backed by MySQL.
type Places struct{}

func NewPlaces() *Places { return &Places{} }

// 15 个景点，坐标取各景点入口/标志物附近的近似值。
var spots = []model.Attraction{
	{ID: 1, Name: "北山公园", Lat: 43.8486, Lng: 126.5518, Intro: "吉林北山风景区，集寺庙、园林于一体，春季赏玫瑰、冬季观雪景，是吉林市民休闲登高的首选地。", ImageURL: "", Recommendation: 4.6, Category: model.CategoryCityForest,
		Landmark: "揽月亭", LandmarkLat: 43.8492, LandmarkLng: 126.5527},
	{ID: 2, Name: "龙潭山公园", Lat: 43.8842, Lng: 126.5936, Intro: "松花江东岸的高丽古城遗址，山上有龙潭古池与清代牌楼，登高可俯瞰整条松花江。", ImageURL: "", Recommendation: 4.5, Category: model.CategoryCityForest,
		Landmark: "龙潭古池", LandmarkLat: 43.8848, LandmarkLng: 126.5942},
	{ID: 3, Name: "玄天岭文化公园", Lat: 43.8596, Lng: 126.5250, Intro: "城西的浅山公园，真武庙依山而建，林间步道平缓，是看落日与城市轮廓的好去处。", ImageURL: "", Recommendation: 4.4, Category: model.CategoryHeritage,
		Landmark: "真武庙山门", LandmarkLat: 43.8602, LandmarkLng: 126.5258},
	{ID: 4, Name: "吉林市天主教堂", Lat: 43.8437, Lng: 126.5368, Intro: "松花江畔的哥特式教堂，清水砖墙配尖顶钟楼，冬雪落在红砖上尤其好看。", ImageURL: "", Recommendation: 4.6, Category: model.CategoryHeritage,
		Landmark: "主教座堂钟楼", LandmarkLat: 43.8441, LandmarkLng: 126.5372},
	{ID: 5, Name: "吉林文庙", Lat: 43.8461, Lng: 126.5442, Intro: "东北地区规模最大的孔庙之一，黄瓦红墙、古柏成行，大成殿前常有汉服与写生的人。", ImageURL: "", Recommendation: 4.5, Category: model.CategoryHeritage,
		Landmark: "大成殿", LandmarkLat: 43.8465, LandmarkLng: 126.5446},
	{ID: 6, Name: "雾凇岛", Lat: 43.9389, Lng: 126.7655, Intro: "中国四大自然奇观之一雾凇的最佳观赏地，冬季沿江树木银装素裹、宛若仙境。", ImageURL: "", Recommendation: 4.9, Category: model.CategoryRime,
		Landmark: "观凇台", LandmarkLat: 43.9396, LandmarkLng: 126.7662},
	{ID: 7, Name: "万缕银丝", Lat: 43.8480, Lng: 126.5688, Intro: "松花江边的经典雾凇观赏带，水汽凝在枝条上如同银丝垂落，清晨最容易出片。", ImageURL: "", Recommendation: 4.7, Category: model.CategoryRime,
		Landmark: "江畔观凇长廊", LandmarkLat: 43.8482, LandmarkLng: 126.5694},
	{ID: 8, Name: "松花湖度假区", Lat: 43.7156, Lng: 126.7008, Intro: "丰满水电站形成的湖光山色，夏季乘船游湖、冬季滑雪与冰上捕鱼，四季都有玩法。", ImageURL: "", Recommendation: 4.7, Category: model.CategoryResort,
		Landmark: "丰满大坝观景台", LandmarkLat: 43.7202, LandmarkLng: 126.6852},
	{ID: 9, Name: "吉林市博物馆", Lat: 43.8337, Lng: 126.5537, Intro: "馆藏陨石、满族民俗与书画文物，镇馆的吉林陨石是必看展品，室内暖和多雪天首选。", ImageURL: "", Recommendation: 4.5, Category: model.CategoryMuseum,
		Landmark: "陨石馆", LandmarkLat: 43.8341, LandmarkLng: 126.5541},
	{ID: 10, Name: "长白岛湿地公园", Lat: 43.8698, Lng: 126.5748, Intro: "松花江中的湿地小岛，木栈道穿芦苇而过，冬天常见野鸭与雾气漫江的景致。", ImageURL: "", Recommendation: 4.4, Category: model.CategoryLeisure,
		Landmark: "湿地观鸟栈道", LandmarkLat: 43.8704, LandmarkLng: 126.5754},
	{ID: 11, Name: "江滨公园", Lat: 43.8296, Lng: 126.5288, Intro: "沿松花江南岸铺开的长条形公园，傍晚散步、看江面落日，是本地人的日常。", ImageURL: "", Recommendation: 4.4, Category: model.CategoryLeisure,
		Landmark: "江畔长廊", LandmarkLat: 43.8302, LandmarkLng: 126.5294},
	{ID: 12, Name: "江城广场", Lat: 43.8418, Lng: 126.5528, Intro: "市区中心的临江广场，江风吹过、灯火通明，夜里灯带倒映在江面上很热闹。", ImageURL: "", Recommendation: 4.3, Category: model.CategoryLeisure,
		Landmark: "江城广场雕塑", LandmarkLat: 43.8422, LandmarkLng: 126.5532},
	{ID: 13, Name: "阿什哈达摩崖石刻", Lat: 43.7886, Lng: 126.5862, Intro: "明代崖壁上留下的船厂题刻，江边巨石与碑亭相邻，人文与江景一次看完。", ImageURL: "", Recommendation: 4.3, Category: model.CategoryHeritage,
		Landmark: "摩崖石刻碑亭", LandmarkLat: 43.7892, LandmarkLng: 126.5868},
	{ID: 14, Name: "朱雀山国家森林公园", Lat: 43.7562, Lng: 126.6388, Intro: "松花湖南岸的森林山体，秋季红叶层叠，登顶能俯瞰湖湾与林海。", ImageURL: "", Recommendation: 4.6, Category: model.CategoryCityForest,
		Landmark: "朱雀山观景台", LandmarkLat: 43.7568, LandmarkLng: 126.6394},
	{ID: 15, Name: "北大湖滑雪场", Lat: 43.3621, Lng: 126.6332, Intro: "国内顶级滑雪胜地，雪质松软、雪道丰富，是冬季滑雪与赛事的热门目的地。", ImageURL: "", Recommendation: 4.8, Category: model.CategoryResort,
		Landmark: "滑雪场主峰观景台", LandmarkLat: 43.3629, LandmarkLng: 126.6340},
}

// findSpot returns a spot by id.
func findSpot(id int64) (model.Attraction, bool) {
	for _, s := range spots {
		if s.ID == id {
			return s, true
		}
	}
	return model.Attraction{}, false
}

// List returns all attractions.
func (p *Places) List(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{"places": spots})
}

// Get returns one attraction by id.
func (p *Places) Get(c *gin.Context) {
	idParam := c.Param("id")
	id, err := strconv.ParseInt(idParam, 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid id"})
		return
	}
	if s, ok := findSpot(id); ok {
		c.JSON(http.StatusOK, gin.H{"place": s})
		return
	}
	c.JSON(http.StatusNotFound, gin.H{"error": "place not found"})
}
