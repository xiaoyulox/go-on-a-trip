// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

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

  const Attraction({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.intro,
    required this.imageUrl,
    required this.recommendation,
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
      );
}

/// Hardcoded spots used as fallback when the backend is unreachable.
/// Coordinates match the backend exactly.
const List<Attraction> kFallbackSpots = [
  Attraction(
    id: 1,
    name: '北山',
    lat: 43.8486,
    lng: 126.5518,
    intro: '吉林北山风景区，集寺庙、园林于一体，春季赏玫瑰、冬季观雪景。',
    imageUrl: '',
    recommendation: 4.6,
    landmark: '揽月亭',
    landmarkLat: 43.8492,
    landmarkLng: 126.5527,
  ),
  Attraction(
    id: 2,
    name: '松花湖',
    lat: 43.7184,
    lng: 126.9442,
    intro: '丰满水电站形成的大型人工湖，湖光山色、水产丰富。',
    imageUrl: '',
    recommendation: 4.7,
    landmark: '丰满大坝观景台',
    landmarkLat: 43.7191,
    landmarkLng: 126.9449,
  ),
  Attraction(
    id: 3,
    name: '北大湖',
    lat: 43.3621,
    lng: 126.6332,
    intro: '北大湖滑雪场，国内顶级滑雪胜地，雪质松软、雪道丰富。',
    imageUrl: '',
    recommendation: 4.8,
    landmark: '滑雪场主峰观景台',
    landmarkLat: 43.3629,
    landmarkLng: 126.634,
  ),
  Attraction(
    id: 4,
    name: '雾凇岛',
    lat: 43.9389,
    lng: 126.7655,
    intro: '中国四大自然奇观之一雾凇的最佳观赏地，冬季宛若仙境。',
    imageUrl: '',
    recommendation: 4.9,
    landmark: '观凇台',
    landmarkLat: 43.9396,
    landmarkLng: 126.7662,
  ),
];
