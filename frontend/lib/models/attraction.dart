// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'package:material_ui/material_ui.dart';

/// 景点分类。每个分类配一个图标 + 柔和色，用于在地图上区分 marker。
enum SpotCategory {
  cityForest('城市山林', Icons.park_rounded, Color(0xFF7FBF9B)),
  heritage('人文古迹', Icons.temple_buddhist_rounded, Color(0xFFD89A78)),
  rime('雾凇观景', Icons.ac_unit_rounded, Color(0xFF86A8E0)),
  resort('旅游度假', Icons.luggage_rounded, Color(0xFFDDAE5B)),
  museum('文博展馆', Icons.museum_rounded, Color(0xFFA79AE0)),
  leisure('城市休闲', Icons.local_florist_rounded, Color(0xFFE094A8));

  const SpotCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  /// 后端传的是中文分类名，未知分类回落到「城市休闲」。
  static SpotCategory fromLabel(String? label) => values.firstWhere(
        (c) => c.label == label,
        orElse: () => SpotCategory.leisure,
      );
}

/// Scenic spot model, mirrors the backend Attraction.
class Attraction {
  final int id;
  final String name;
  final double lat;
  final double lng;
  final String intro;
  final String imageUrl;
  final double recommendation;
  /// 打卡目标：标志性建筑名称与坐标。
  final String landmark;
  final double landmarkLat;
  final double landmarkLng;
  /// 景点分类，决定地图上 marker 的图标。
  final SpotCategory category;

  const Attraction({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.intro,
    required this.imageUrl,
    required this.recommendation,
    required this.category,
    this.landmark = '',
    this.landmarkLat = 0,
    this.landmarkLng = 0,
  });

  factory Attraction.fromJson(Map<String, dynamic> json) => Attraction(
        id: json['id'] as int,
        name: json['name'] as String,
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
        intro: json['intro'] as String? ?? '',
        imageUrl: json['image_url'] as String? ?? '',
        recommendation: (json['recommendation'] as num?)?.toDouble() ?? 0,
        landmark: json['landmark'] as String? ?? '',
        landmarkLat: (json['landmark_lat'] as num?)?.toDouble() ?? 0,
        landmarkLng: (json['landmark_lng'] as num?)?.toDouble() ?? 0,
        category: SpotCategory.fromLabel(json['category'] as String?),
      );
}

/// Hardcoded spots used as fallback when the backend is unreachable.
/// Coordinates match the backend exactly.
const List<Attraction> kFallbackSpots = [
  Attraction(
    id: 1,
    name: '北山公园',
    lat: 43.8486,
    lng: 126.5518,
    intro: '吉林北山风景区，集寺庙、园林于一体，春季赏玫瑰、冬季观雪景。',
    imageUrl: '',
    recommendation: 4.6,
    category: SpotCategory.cityForest,
    landmark: '揽月亭',
    landmarkLat: 43.8492,
    landmarkLng: 126.5527,
  ),
  Attraction(
    id: 2,
    name: '龙潭山公园',
    lat: 43.8842,
    lng: 126.5936,
    intro: '松花江东岸的高丽古城遗址，山上有龙潭古池与清代牌楼，登高可俯瞰松花江。',
    imageUrl: '',
    recommendation: 4.5,
    category: SpotCategory.cityForest,
    landmark: '龙潭古池',
    landmarkLat: 43.8848,
    landmarkLng: 126.5942,
  ),
  Attraction(
    id: 3,
    name: '玄天岭文化公园',
    lat: 43.8596,
    lng: 126.525,
    intro: '城西的浅山公园，真武庙依山而建，林间步道平缓，适合看落日。',
    imageUrl: '',
    recommendation: 4.4,
    category: SpotCategory.heritage,
    landmark: '真武庙山门',
    landmarkLat: 43.8602,
    landmarkLng: 126.5258,
  ),
  Attraction(
    id: 4,
    name: '吉林市天主教堂',
    lat: 43.8437,
    lng: 126.5368,
    intro: '松花江畔的哥特式教堂，清水砖墙配尖顶钟楼，冬雪落在红砖上尤其好看。',
    imageUrl: '',
    recommendation: 4.6,
    category: SpotCategory.heritage,
    landmark: '主教座堂钟楼',
    landmarkLat: 43.8441,
    landmarkLng: 126.5372,
  ),
  Attraction(
    id: 5,
    name: '吉林文庙',
    lat: 43.8461,
    lng: 126.5442,
    intro: '东北地区规模最大的孔庙之一，黄瓦红墙、古柏成行，大成殿前常有写生的人。',
    imageUrl: '',
    recommendation: 4.5,
    category: SpotCategory.heritage,
    landmark: '大成殿',
    landmarkLat: 43.8465,
    landmarkLng: 126.5446,
  ),
  Attraction(
    id: 6,
    name: '雾凇岛',
    lat: 43.9389,
    lng: 126.7655,
    intro: '中国四大自然奇观之一雾凇的最佳观赏地，冬季宛若仙境。',
    imageUrl: '',
    recommendation: 4.9,
    category: SpotCategory.rime,
    landmark: '观凇台',
    landmarkLat: 43.9396,
    landmarkLng: 126.7662,
  ),
  Attraction(
    id: 7,
    name: '万缕银丝',
    lat: 43.848,
    lng: 126.5688,
    intro: '松花江边的经典雾凇观赏带，水汽凝在枝条上如同银丝垂落。',
    imageUrl: '',
    recommendation: 4.7,
    category: SpotCategory.rime,
    landmark: '江畔观凇长廊',
    landmarkLat: 43.8482,
    landmarkLng: 126.5694,
  ),
  Attraction(
    id: 8,
    name: '松花湖度假区',
    lat: 43.7156,
    lng: 126.7008,
    intro: '丰满水电站形成的湖光山色，夏季乘船游湖、冬季滑雪与冰上捕鱼。',
    imageUrl: '',
    recommendation: 4.7,
    category: SpotCategory.resort,
    landmark: '丰满大坝观景台',
    landmarkLat: 43.7202,
    landmarkLng: 126.6852,
  ),
  Attraction(
    id: 9,
    name: '吉林市博物馆',
    lat: 43.8337,
    lng: 126.5537,
    intro: '馆藏陨石、满族民俗与书画文物，镇馆的吉林陨石是必看展品。',
    imageUrl: '',
    recommendation: 4.5,
    category: SpotCategory.museum,
    landmark: '陨石馆',
    landmarkLat: 43.8341,
    landmarkLng: 126.5541,
  ),
  Attraction(
    id: 10,
    name: '长白岛湿地公园',
    lat: 43.8698,
    lng: 126.5748,
    intro: '松花江中的湿地小岛，木栈道穿芦苇而过，冬天常见野鸭与漫江雾气。',
    imageUrl: '',
    recommendation: 4.4,
    category: SpotCategory.leisure,
    landmark: '湿地观鸟栈道',
    landmarkLat: 43.8704,
    landmarkLng: 126.5754,
  ),
  Attraction(
    id: 11,
    name: '江滨公园',
    lat: 43.8296,
    lng: 126.5288,
    intro: '沿松花江南岸铺开的长条形公园，傍晚散步、看江面落日。',
    imageUrl: '',
    recommendation: 4.4,
    category: SpotCategory.leisure,
    landmark: '江畔长廊',
    landmarkLat: 43.8302,
    landmarkLng: 126.5294,
  ),
  Attraction(
    id: 12,
    name: '江城广场',
    lat: 43.8418,
    lng: 126.5528,
    intro: '市区中心的临江广场，夜里灯带倒映在江面上很热闹。',
    imageUrl: '',
    recommendation: 4.3,
    category: SpotCategory.leisure,
    landmark: '江城广场雕塑',
    landmarkLat: 43.8422,
    landmarkLng: 126.5532,
  ),
  Attraction(
    id: 13,
    name: '阿什哈达摩崖石刻',
    lat: 43.7886,
    lng: 126.5862,
    intro: '明代崖壁上留下的船厂题刻，江边巨石与碑亭相邻。',
    imageUrl: '',
    recommendation: 4.3,
    category: SpotCategory.heritage,
    landmark: '摩崖石刻碑亭',
    landmarkLat: 43.7892,
    landmarkLng: 126.5868,
  ),
  Attraction(
    id: 14,
    name: '朱雀山国家森林公园',
    lat: 43.7562,
    lng: 126.6388,
    intro: '松花湖南岸的森林山体，秋季红叶层叠，登顶可俯瞰湖湾与林海。',
    imageUrl: '',
    recommendation: 4.6,
    category: SpotCategory.cityForest,
    landmark: '朱雀山观景台',
    landmarkLat: 43.7568,
    landmarkLng: 126.6394,
  ),
  Attraction(
    id: 15,
    name: '北大湖滑雪场',
    lat: 43.3621,
    lng: 126.6332,
    intro: '国内顶级滑雪胜地，雪质松软、雪道丰富。',
    imageUrl: '',
    recommendation: 4.8,
    category: SpotCategory.resort,
    landmark: '滑雪场主峰观景台',
    landmarkLat: 43.3629,
    landmarkLng: 126.634,
  ),
];