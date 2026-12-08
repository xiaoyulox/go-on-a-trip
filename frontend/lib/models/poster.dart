// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

/// AI 生成的海报文案（前端负责排版成图）。
class PosterCopy {
  final String title;
  final String subtitle;
  final String quote;
  final List<String> tags;

  const PosterCopy({
    required this.title,
    required this.subtitle,
    required this.quote,
    required this.tags,
  });

  factory PosterCopy.fromJson(Map<String, dynamic> json) => PosterCopy(
        title: json['title'] as String? ?? '吉林之旅',
        subtitle: json['subtitle'] as String? ?? '把吉林的冬天留在照片里',
        quote: json['quote'] as String? ?? '',
        tags: (json['tags'] as List?)?.cast<String>() ?? const [],
      );

  /// 接口不可用时的本地兜底文案。
  factory PosterCopy.fallback(String placeName) => PosterCopy(
        title: '我在$placeName',
        subtitle: '把吉林的冬天，留在这张照片里',
        quote: '来都来了，拍一张再走',
        tags: ['吉林市', placeName, '旅行打卡'],
      );
}