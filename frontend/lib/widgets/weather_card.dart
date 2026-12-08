// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'package:material_ui/material_ui.dart';

import '../models/weather.dart';
import '../theme/app_theme.dart';

/// 悬浮在地图右上角的天气卡片：暖色玻璃底 + 大圆角 + 淡色软阴影。
class WeatherCard extends StatelessWidget {
  final NowWeather? weather;

  /// Set when the weather request failed.
  final String? error;

  const WeatherCard({super.key, this.weather, this.error});

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return AnimatedContainer(
      duration: AppMotion.normal,
      curve: AppMotion.curve,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: p.isDark ? Colors.white.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: p.border),
        boxShadow: p.softShadow(blur: 24, dy: 10, alpha: 0.22),
      ),
      child: _content(context, p),
    );
  }

  Widget _content(BuildContext context, TripPalette p) {
    final w = weather;
    if (error != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 18, color: Color(0xFFEFA98F)),
          const SizedBox(width: 6),
          Text('天气获取失败', style: TextStyle(fontSize: 12, color: p.textSecondary)),
        ],
      );
    }
    if (w == null) {
      return const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 8),
          Text('加载天气…', style: TextStyle(fontSize: 12)),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(w.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 6),
            Text('${w.temp}°',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: p.textPrimary,
                )),
            const SizedBox(width: 6),
            Text(w.text, style: TextStyle(fontSize: 12.5, color: p.textSecondary)),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.water_drop_rounded, size: 12, color: p.accent),
            const SizedBox(width: 3),
            Text('湿度 ${w.humidity}%', style: TextStyle(fontSize: 10.5, color: p.textSecondary)),
            const SizedBox(width: 10),
            Icon(Icons.air_rounded, size: 12, color: p.textSecondary),
            const SizedBox(width: 3),
            Text('${w.windDir}${w.windScale}级',
                style: TextStyle(fontSize: 10.5, color: p.textSecondary)),
          ],
        ),
        if (w.mock)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text('示例数据',
                style: TextStyle(fontSize: 9, color: p.textSecondary.withValues(alpha: 0.7))),
          ),
      ],
    );
  }
}