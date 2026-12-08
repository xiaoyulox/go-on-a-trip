// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/attraction.dart';
import '../models/checkin.dart';
import '../models/poster.dart';
import '../models/review.dart';
import '../models/weather.dart';

/// Thin client for the Gin backend.
///
/// - Web (Chrome on localhost): hits localhost:8080 directly.
/// - Android emulator: host loopback is mapped to 10.0.2.2.
/// - Real device: change to the PC's LAN IP.
class ApiService {
  // ignore: constant_identifier_names
  static String get _base {
    if (kIsWeb) {
      return 'http://localhost:8080/api';
    }
    return 'http://10.0.2.2:8080/api';
  }
  static const String _token = 'dev-static-token-2026';

  /// 静态资源（上传的照片）所在的服务根地址。
  static String get mediaOrigin => _base.replaceFirst(RegExp(r'/api$'), '');

  /// 把后端返回的相对路径（/uploads/xxx.jpg）拼成完整地址。
  static String mediaUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    return '$mediaOrigin$path';
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'X-Static-Token': _token,
      };

  /// Fetch the list of attractions.
  Future<List<Attraction>> fetchPlaces() async {
    final res = await http.get(Uri.parse('$_base/places'), headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('places failed: ${res.statusCode}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (data['places'] as List).cast<Map<String, dynamic>>();
    return list.map(Attraction.fromJson).toList();
  }

  /// AI guide Q&A. Returns the assistant reply text.
  Future<String> aiChat(String message) async {
    final res = await http.post(
      Uri.parse('$_base/ai/chat'),
      headers: _headers,
      body: jsonEncode({'message': message}),
    ).timeout(const Duration(seconds: 90));
    if (res.statusCode != 200) {
      throw Exception('ai chat failed: ${res.statusCode} ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['reply'] as String? ?? '(empty reply)';
  }

  /// AI route generation. [days], [theme], [budget] optional.
  Future<String> aiRoute({int days = 1, String theme = '', String budget = ''}) async {
    final res = await http.post(
      Uri.parse('$_base/ai/route'),
      headers: _headers,
      body: jsonEncode({
        'days': days,
        'theme': theme,
        'budget': budget,
      }),
    ).timeout(const Duration(seconds: 160));
    if (res.statusCode != 200) {
      throw Exception('ai route failed: ${res.statusCode} ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['route'] as String? ?? '(empty route)';
  }

  /// Real-time weather for a coordinate.
  Future<NowWeather> fetchWeather(double lat, double lng) async {
    final uri = Uri.parse('$_base/weather?lat=$lat&lng=$lng');
    final res = await http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('weather failed: ${res.statusCode}');
    }
    return NowWeather.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  /// Fetch reviews for a place plus average/count.
  Future<ReviewSummary> fetchReviews(int placeId) async {
    final res = await http.get(
      Uri.parse('$_base/places/$placeId/reviews'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('reviews failed: ${res.statusCode}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (data['reviews'] as List).cast<Map<String, dynamic>>();
    return ReviewSummary(
      reviews: list.map(Review.fromJson).toList(),
      average: (data['average'] as num?)?.toDouble() ?? 0,
      count: data['count'] as int? ?? 0,
    );
  }

  /// Create a review for a place.
  Future<Review> createReview({
    required int placeId,
    required String userName,
    required int rating,
    required String content,
  }) async {
    final res = await http.post(
      Uri.parse('$_base/places/$placeId/reviews'),
      headers: _headers,
      body: jsonEncode({
        'user_name': userName,
        'rating': rating,
        'content': content,
      }),
    );
    if (res.statusCode != 201) {
      throw Exception('create review failed: ${res.statusCode} ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return Review.fromJson(data['review'] as Map<String, dynamic>);
  }

  /// 某个景点的所有打卡（其他人也可见）。
  Future<List<Checkin>> fetchPlaceCheckins(int placeId) async {
    final res = await http.get(
      Uri.parse('$_base/places/$placeId/checkins'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('checkins failed: ${res.statusCode}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (data['checkins'] as List).cast<Map<String, dynamic>>();
    return list.map(Checkin.fromJson).toList();
  }

  /// 个人照片墙：按昵称查询自己的打卡记录。
  Future<List<Checkin>> fetchUserCheckins(String userName) async {
    final uri = Uri.parse('$_base/checkins')
        .replace(queryParameters: {'user_name': userName});
    final res = await http.get(uri, headers: _headers);
    if (res.statusCode != 200) {
      throw Exception('my checkins failed: ${res.statusCode}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (data['checkins'] as List).cast<Map<String, dynamic>>();
    return list.map(Checkin.fromJson).toList();
  }

  /// 上传照片打卡。返回新建的打卡记录。
  Future<Checkin> createCheckin({
    required int placeId,
    required String userName,
    required Uint8List photoBytes,
    required String fileName,
    String note = '',
    double lat = 0,
    double lng = 0,
    bool demo = false,
  }) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('$_base/places/$placeId/checkins'),
    );
    req.headers['X-Static-Token'] = _token;
    req.fields['user_name'] = userName;
    req.fields['note'] = note;
    req.fields['lat'] = lat.toString();
    req.fields['lng'] = lng.toString();
    req.fields['demo'] = demo ? '1' : '0';
    req.files.add(http.MultipartFile.fromBytes(
      'photo',
      photoBytes,
      filename: fileName,
    ));

    final streamed = await req.send().timeout(const Duration(seconds: 90));
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode != 201) {
      throw Exception('checkin failed: ${res.statusCode} ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return Checkin.fromJson(data['checkin'] as Map<String, dynamic>);
  }

  /// AI 生成海报文案（纯文本，前端负责排版成图）。
  Future<PosterCopy> aiPoster({
    required String placeName,
    String landmark = '',
    String note = '',
    String vibe = '',
  }) async {
    final res = await http.post(
      Uri.parse('$_base/ai/poster'),
      headers: _headers,
      body: jsonEncode({
        'place_name': placeName,
        'landmark': landmark,
        'note': note,
        'vibe': vibe,
      }),
    ).timeout(const Duration(seconds: 90));
    if (res.statusCode != 200) {
      throw Exception('ai poster failed: ${res.statusCode} ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return PosterCopy.fromJson(data['poster'] as Map<String, dynamic>);
  }
}
