// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

/// Real-time weather, mirrors backend service.NowWeather.
class NowWeather {
  final String temp;
  final String feelsLike;
  final String humidity;
  final String text;
  final String icon;
  final String windDir;
  final String windScale;
  final String obsTime;

  /// True when the backend had no QWeather host configured and returned mock data.
  final bool mock;

  const NowWeather({
    required this.temp,
    required this.feelsLike,
    required this.humidity,
    required this.text,
    required this.icon,
    required this.windDir,
    required this.windScale,
    required this.obsTime,
    required this.mock,
  });

  factory NowWeather.fromJson(Map<String, dynamic> json) => NowWeather(
        temp: json['temp'] as String? ?? '--',
        feelsLike: json['feels_like'] as String? ?? '--',
        humidity: json['humidity'] as String? ?? '--',
        text: json['text'] as String? ?? '未知',
        icon: json['icon'] as String? ?? '',
        windDir: json['wind_dir'] as String? ?? '',
        windScale: json['wind_scale'] as String? ?? '',
        obsTime: json['obs_time'] as String? ?? '',
        mock: json['mock'] as bool? ?? false,
      );

  /// Map QWeather icon code groups to an emoji for a compact display.
  String get emoji {
    final code = int.tryParse(icon) ?? 0;
    if (code == 100 || code == 150) return '☀️'; // 晴
    if (code >= 101 && code <= 103) return '⛅'; // 多云
    if (code >= 151 && code <= 153) return '🌙'; // 夜间多云/晴
    if (code == 104 || code == 154) return '☁️'; // 阴
    if (code >= 300 && code <= 399) return '🌧️'; // 雨
    if (code >= 400 && code <= 499) return '❄️'; // 雪
    if (code >= 500 && code <= 515) return '🌫️'; // 雾/霾
    return '🌤️';
  }

  /// Whether the current condition should trigger the snow overlay.
  bool get isSnowy {
    final code = int.tryParse(icon) ?? 0;
    return code >= 400 && code <= 499;
  }
}