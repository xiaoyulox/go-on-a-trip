// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 情绪表盘：半圆刻度弧 + 柔光渐变进度 + 可拖动的小圆钮，
/// 表情贴着弧线均匀分布，选中的那个会放大并带上柔光。
///
/// 取值 0.0（一点点）到 1.0（非常多）。
class MoodDial extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final double width;
  final double height;

  const MoodDial({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 300,
    this.height = 168,
  });

  /// 五档心情：从低落到超开心。
  static const List<String> emojis = ['😔', '😐', '🙂', '😊', '😄'];

  /// 当前档位对应的表情。
  static String emojiOf(double value) =>
      emojis[(value * (emojis.length - 1)).round().clamp(0, emojis.length - 1)];

  @override
  State<MoodDial> createState() => _MoodDialState();
}

class _MoodDialState extends State<MoodDial> {
  static const double _radius = 104;

  Offset get _center => Offset(widget.width / 2, widget.height - 24);

  void _updateFrom(Offset local) {
    final v = local - _center;
    if (v.distance < 6) return;
    var a = math.atan2(v.dy, v.dx); // [-pi, pi]
    if (a < 0) a += math.pi * 2; // [0, 2pi]
    double t;
    if (a < math.pi) {
      // 在圆心下方：吸附到较近的一端
      t = a < math.pi / 2 ? 1.0 : 0.0;
    } else {
      t = (a - math.pi) / math.pi;
    }
    widget.onChanged(t.clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    final value = widget.value.clamp(0.0, 1.0);
    final angle = math.pi + value * math.pi;
    final knob = Offset(
      _center.dx + math.cos(angle) * _radius,
      _center.dy + math.sin(angle) * _radius,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanDown: (d) => _updateFrom(d.localPosition),
      onPanUpdate: (d) => _updateFrom(d.localPosition),
      onTapDown: (d) => _updateFrom(d.localPosition),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _DialPainter(
                  value: value,
                  radius: _radius,
                  center: _center,
                  accent: p.accent,
                  track: p.isDark ? Colors.white.withValues(alpha: 0.16) : p.accentSoft,
                  tick: p.textSecondary.withValues(alpha: 0.35),
                  knobShadow: p.shadow,
                ),
              ),
            ),
            // 表情沿弧线排布
            for (var i = 0; i < MoodDial.emojis.length; i++)
              _emoji(p, i, value),
            // 圆钮
            Positioned(
              left: knob.dx - 15,
              top: knob.dy - 15,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.isDark ? const Color(0xFFEFEBFF) : Colors.white,
                  border: Border.all(color: p.accent.withValues(alpha: 0.55), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: p.accent.withValues(alpha: 0.45),
                      blurRadius: 18,
                      spreadRadius: 1,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emoji(TripPalette p, int i, double value) {
    final t = i / (MoodDial.emojis.length - 1);
    final angle = math.pi + t * math.pi;
    final r = _radius - 40;
    final pos = Offset(
      _center.dx + math.cos(angle) * r,
      _center.dy + math.sin(angle) * r,
    );
    final selected = (value * (MoodDial.emojis.length - 1) - i).abs() < 0.5;
    final size = selected ? 34.0 : 24.0;
    return Positioned(
      left: pos.dx - size / 2,
      top: pos.dy - size / 2,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected
              ? (p.isDark ? Colors.white.withValues(alpha: 0.18) : Colors.white)
              : Colors.transparent,
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: p.accent.withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          MoodDial.emojis[i],
          style: TextStyle(fontSize: size * 0.58),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  final double value;
  final double radius;
  final Offset center;
  final Color accent;
  final Color track;
  final Color tick;
  final Color knobShadow;

  _DialPainter({
    required this.value,
    required this.radius,
    required this.center,
    required this.accent,
    required this.track,
    required this.tick,
    required this.knobShadow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: center, radius: radius);

    // 底色弧
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );

    // 进度弧（柔和渐变）
    if (value > 0.001) {
      canvas.drawArc(
        rect,
        math.pi,
        math.pi * value,
        false,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [accent.withValues(alpha: 0.55), accent],
          ).createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );
    }

    // 刻度
    const ticks = 21;
    for (var i = 0; i < ticks; i++) {
      final t = i / (ticks - 1);
      final a = math.pi + t * math.pi;
      final long = i % 5 == 0;
      final r1 = radius + 12;
      final r2 = radius + (long ? 22 : 17);
      final p1 = Offset(center.dx + math.cos(a) * r1, center.dy + math.sin(a) * r1);
      final p2 = Offset(center.dx + math.cos(a) * r2, center.dy + math.sin(a) * r2);
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = t <= value ? accent.withValues(alpha: 0.85) : tick
          ..strokeWidth = long ? 2.6 : 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DialPainter old) =>
      old.value != value || old.accent != accent || old.track != track;
}