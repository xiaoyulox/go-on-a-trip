// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

/// A photo check-in taken at a spot's landmark.
class Checkin {
  final int id;
  final int placeId;
  final String placeName;
  final String landmark;
  final String userName;
  final String photoUrl;
  final String note;
  final double lat;
  final double lng;
  final bool demo;
  final String createdAt;

  const Checkin({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.landmark,
    required this.userName,
    required this.photoUrl,
    required this.note,
    required this.lat,
    required this.lng,
    required this.demo,
    required this.createdAt,
  });

  factory Checkin.fromJson(Map<String, dynamic> json) => Checkin(
        id: json['id'] as int,
        placeId: json['place_id'] as int,
        placeName: json['place_name'] as String? ?? '',
        landmark: json['landmark'] as String? ?? '',
        userName: json['user_name'] as String? ?? '匿名游客',
        photoUrl: json['photo_url'] as String? ?? '',
        note: json['note'] as String? ?? '',
        lat: (json['lat'] as num?)?.toDouble() ?? 0,
        lng: (json['lng'] as num?)?.toDouble() ?? 0,
        demo: json['demo'] == true || json['demo'] == 1,
        createdAt: json['created_at'] as String? ?? '',
      );
}