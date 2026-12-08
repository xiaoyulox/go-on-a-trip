// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 手绘风小木屋插画卡片：夜空 / 黄昏 / 白天三套底色，
/// 窗户透暖光，屋顶是圆角三角，脚下一条小路与几棵云朵树。
class CabinScene extends StatelessWidget {
  final double height;
  final bool showMoon;

  const CabinScene({super.key, this.height = 150, this.showMoon = true});

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    final night = p.phase == TimePhase.night;
    final dusk = p.phase == TimePhase.dusk;
    final colors = night
        ? const [Color(0xFF3A3468), Color(0xFF4E4585), Color(0xFF6A5A9C)]
        : dusk
            ? const [Color(0xFFFFD6B8), Color(0xFFFFC8C6), Color(0xFFE7C4E6)]
            : const [Color(0xFFCFE8FF), Color(0xFFE6EFFF), Color(0xFFFFF0F6)];
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _CabinPainter(colors: colors, showMoon: showMoon, dusk: dusk),
        ),
      ),
    );
  }
}

class _CabinPainter extends CustomPainter {
  final List<Color> colors;
  final bool showMoon;
  final bool dusk;

  _CabinPainter({required this.colors, required this.showMoon, required this.dusk});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 天空
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // 月亮 / 太阳
    if (showMoon) {
      final c = Offset(w * 0.16, h * 0.24);
      final r = h * 0.12;
      final outer = Path()..addOval(Rect.fromCircle(center: c, radius: r));
      final cut = Path()
        ..addOval(Rect.fromCircle(center: c.translate(r * 0.5, -r * 0.28), radius: r * 0.9));
      canvas.drawPath(
        Path.combine(PathOperation.difference, outer, cut),
        Paint()..color = const Color(0xFFFFF7DC),
      );
      // 光晕
      canvas.drawCircle(
        c,
        r * 2.4,
        Paint()
          ..shader = RadialGradient(
            colors: [const Color(0xFFFFF7DC).withValues(alpha: 0.4), const Color(0x00000000)],
          ).createShader(Rect.fromCircle(center: c, radius: r * 2.4)),
      );
    }

    // 远处山丘
    final hillPaint = Paint()..color = const Color(0xFF8FA8D8).withValues(alpha: 0.35);
    final hill = Path()
      ..moveTo(0, h * 0.78)
      ..quadraticBezierTo(w * 0.22, h * 0.6, w * 0.46, h * 0.76)
      ..quadraticBezierTo(w * 0.7, h * 0.9, w, h * 0.72)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill, hillPaint);

    // 地面
    final ground = Paint()..color = const Color(0xFFB9C9E8).withValues(alpha: 0.55);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(0, h * 0.86, w, h * 0.14),
        topLeft: Radius.circular(h * 0.1),
        topRight: Radius.circular(h * 0.1),
      ),
      ground,
    );

    // 屋子主体
    final cabinW = w * 0.30;
    final cabinH = h * 0.34;
    final left = w * 0.52;
    final top = h * 0.50;
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, cabinW, cabinH),
      const Radius.circular(10),
    );
    // 暖光
    canvas.drawCircle(
      Offset(left + cabinW / 2, top + cabinH * 0.6),
      cabinW * 0.95,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFCF8A).withValues(alpha: dusk ? 0.5 : 0.34),
            const Color(0x00FFCF8A),
          ],
        ).createShader(Rect.fromCircle(
            center: Offset(left + cabinW / 2, top + cabinH * 0.6), radius: cabinW * 0.95)),
    );
    canvas.drawRRect(bodyRect, Paint()..color = const Color(0xFFFFF6EC));
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = const Color(0xFFB59C8C).withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // 屋顶（圆角三角）
    final roofTop = top - cabinH * 0.42;
    final roof = Path()
      ..moveTo(left - cabinW * 0.12, top + 4)
      ..lineTo(left + cabinW * 0.5, roofTop)
      ..lineTo(left + cabinW * 1.12, top + 4)
      ..quadraticBezierTo(left + cabinW * 1.12, top + 12, left + cabinW * 0.98, top + 12)
      ..lineTo(left + cabinW * 0.02, top + 12)
      ..quadraticBezierTo(left - cabinW * 0.12, top + 12, left - cabinW * 0.12, top + 4)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFE8A48F));
    canvas.drawPath(
      roof,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 窗（暖黄）
    final winPaint = Paint()..color = const Color(0xFFFFD79A);
    final winW = cabinW * 0.22;
    final winH = cabinH * 0.24;
    for (final dx in [0.18, 0.6]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left + cabinW * dx, top + cabinH * 0.22, winW, winH),
          const Radius.circular(6),
        ),
        winPaint,
      );
    }
    // 门
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left + cabinW * 0.4, top + cabinH * 0.6, cabinW * 0.2, cabinH * 0.4),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFC9947A),
    );

    // 小路
    final path = Path()
      ..moveTo(left + cabinW * 0.5, h * 0.95)
      ..quadraticBezierTo(left + cabinW * 0.1, h * 0.92, w * 0.30, h)
      ..lineTo(w * 0.62, h)
      ..quadraticBezierTo(left + cabinW * 0.75, h * 0.93, left + cabinW * 0.56, h * 0.95)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white.withValues(alpha: 0.42));

    // 云朵树：几团柔圆
    final treeColor = const Color(0xFFA9C4E6).withValues(alpha: 0.75);
    for (final t in [
      Offset(w * 0.18, h * 0.74),
      Offset(w * 0.30, h * 0.80),
      Offset(w * 0.86, h * 0.78),
    ]) {
      canvas.drawCircle(t, h * 0.075, Paint()..color = treeColor);
      canvas.drawCircle(t.translate(-h * 0.055, h * 0.035), h * 0.055, Paint()..color = treeColor);
      canvas.drawCircle(t.translate(h * 0.06, h * 0.03), h * 0.05, Paint()..color = treeColor);
    }

    // 萤火 / 雪点
    final rnd = math.Random(3);
    final spark = Paint()..color = const Color(0xFFFFF6D0).withValues(alpha: 0.85);
    for (var i = 0; i < 9; i++) {
      final dx = w * (0.1 + rnd.nextDouble() * 0.85);
      final dy = h * (0.12 + rnd.nextDouble() * 0.55);
      canvas.drawCircle(Offset(dx, dy), h * 0.012 + rnd.nextDouble() * 1.2, spark);
    }
  }

  @override
  bool shouldRepaint(covariant _CabinPainter old) =>
      old.colors != colors || old.showMoon != showMoon || old.dusk != dusk;
}

/// 月亮 + 云朵 + 星星的横幅插画（用于首页顶部欢迎卡）。
class MoonCloudScene extends StatelessWidget {
  final double height;
  const MoonCloudScene({super.key, this.height = 132});

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _MoonCloudPainter(isDark: p.isDark)),
      ),
    );
  }
}

class _MoonCloudPainter extends CustomPainter {
  final bool isDark;
  _MoonCloudPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bg = isDark
        ? const [Color(0xFF4A4380), Color(0xFF6B5FA8), Color(0xFF9E8FD0)]
        : const [Color(0xFFB9E0FF), Color(0xFFD9E9FF), Color(0xFFF5E8FF)];
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bg,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // 月亮
    final c = Offset(w * 0.78, h * 0.34);
    final r = h * 0.2;
    final outer = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    final cut = Path()
      ..addOval(Rect.fromCircle(center: c.translate(r * 0.55, -r * 0.3), radius: r * 0.92));
    canvas.drawPath(Path.combine(PathOperation.difference, outer, cut),
        Paint()..color = const Color(0xFFFFF6D4));
    canvas.drawCircle(
      c,
      r * 2.6,
      Paint()
        ..shader = RadialGradient(
          colors: [const Color(0xFFFFF6D4).withValues(alpha: 0.32), const Color(0x00FFF6D4)],
        ).createShader(Rect.fromCircle(center: c, radius: r * 2.6)),
    );

    // 星星
    final rnd = math.Random(11);
    for (var i = 0; i < 14; i++) {
      final dx = w * (0.05 + rnd.nextDouble() * 0.85);
      final dy = h * (0.08 + rnd.nextDouble() * 0.5);
      canvas.drawCircle(
        Offset(dx, dy),
        0.8 + rnd.nextDouble() * 1.6,
        Paint()..color = Colors.white.withValues(alpha: 0.45 + rnd.nextDouble() * 0.5),
      );
    }

    // 云朵
    final cloud = Paint()..color = Colors.white.withValues(alpha: isDark ? 0.42 : 0.86);
    for (final c0 in [
      Offset(w * 0.18, h * 0.62),
      Offset(w * 0.52, h * 0.44),
      Offset(w * 0.62, h * 0.78),
    ]) {
      canvas.drawOval(Rect.fromCenter(center: c0, width: w * 0.26, height: h * 0.16), cloud);
      canvas.drawCircle(c0.translate(-w * 0.05, -h * 0.06), h * 0.11, cloud);
      canvas.drawCircle(c0.translate(w * 0.035, -h * 0.04), h * 0.09, cloud);
    }
  }

  @override
  bool shouldRepaint(covariant _MoonCloudPainter old) => old.isDark != isDark;
}

/// 手绘风小人 + 小行李箱（社区/个人页头图）。
class TravelerScene extends StatelessWidget {
  final double height;
  const TravelerScene({super.key, this.height = 150});

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _TravelerPainter(isDark: p.isDark)),
      ),
    );
  }
}

class _TravelerPainter extends CustomPainter {
  final bool isDark;
  _TravelerPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bg = isDark
        ? const [Color(0xFF3B3568), Color(0xFF57508E), Color(0xFF8779BE)]
        : const [Color(0xFFFFE7C9), Color(0xFFFFDDE4), Color(0xFFE7DDF9)];
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bg,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // 背景大圆（夕阳 / 光晕）
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.36),
      h * 0.34,
      Paint()..color = const Color(0xFFFFF2CF).withValues(alpha: isDark ? 0.18 : 0.65),
    );

    // 地平线
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w * 0.1, h * 0.82, w * 1.2, h * 0.3),
        const Radius.circular(24),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.4),
    );

    // 小人：头 + 身体 + 围巾
    final cx = w * 0.34;
    final headR = h * 0.14;
    final head = Offset(cx, h * 0.44);
    // 头发
    canvas.drawCircle(head.translate(0, -headR * 0.18), headR * 1.08, Paint()..color = const Color(0xFF6E6486));
    // 脸
    canvas.drawCircle(head.translate(0, headR * 0.05), headR * 0.9, Paint()..color = const Color(0xFFFFEEDD));
    // 眼睛
    final eye = Paint()
      ..color = const Color(0xFF5A5470)
      ..strokeWidth = headR * 0.16
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
        Rect.fromCenter(center: head.translate(-headR * 0.3, headR * 0.05), width: headR * 0.34, height: headR * 0.24),
        math.pi * 1.08,
        math.pi * 0.84,
        false,
        eye);
    canvas.drawArc(
        Rect.fromCenter(center: head.translate(headR * 0.3, headR * 0.05), width: headR * 0.34, height: headR * 0.24),
        math.pi * 1.08,
        math.pi * 0.84,
        false,
        eye);
    // 腮红
    canvas.drawCircle(head.translate(-headR * 0.55, headR * 0.3), headR * 0.16,
        Paint()..color = const Color(0xFFFFB6C8).withValues(alpha: 0.6));
    canvas.drawCircle(head.translate(headR * 0.55, headR * 0.3), headR * 0.16,
        Paint()..color = const Color(0xFFFFB6C8).withValues(alpha: 0.6));

    // 身体（斗篷）
    final body = Path()
      ..moveTo(cx - h * 0.22, h * 0.96)
      ..quadraticBezierTo(cx - h * 0.20, h * 0.62, cx, h * 0.60)
      ..quadraticBezierTo(cx + h * 0.20, h * 0.62, cx + h * 0.22, h * 0.96)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFA9C4E6));
    // 围巾
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - h * 0.14, h * 0.60, h * 0.28, h * 0.08),
        Radius.circular(h * 0.04),
      ),
      Paint()..color = const Color(0xFFFFC7A8),
    );

    // 行李箱
    final caseRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.56, h * 0.62, w * 0.14, h * 0.28),
      const Radius.circular(10),
    );
    canvas.drawRRect(caseRect, Paint()..color = const Color(0xFFFFD9A8));
    canvas.drawRRect(
      caseRect,
      Paint()
        ..color = const Color(0xFFE0AC77)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawLine(Offset(w * 0.56, h * 0.74), Offset(w * 0.70, h * 0.74),
        Paint()
          ..color = const Color(0xFFE0AC77)
          ..strokeWidth = 1.4);
    // 把手
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.63, h * 0.60), width: w * 0.06, height: h * 0.08),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFE0AC77)
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke,
    );

    // 飘浮的小星星
    final rnd = math.Random(5);
    for (var i = 0; i < 8; i++) {
      canvas.drawCircle(
        Offset(w * (0.06 + rnd.nextDouble() * 0.88), h * (0.1 + rnd.nextDouble() * 0.4)),
        1 + rnd.nextDouble() * 1.6,
        Paint()..color = Colors.white.withValues(alpha: 0.4 + rnd.nextDouble() * 0.5),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TravelerPainter old) => old.isDark != isDark;
}

/// 聊天气泡小手绘贴纸：把 [StickerAvatar] 换成一块柔和小画（云朵/小屋/月亮）。
class SceneSticker extends StatelessWidget {
  final double size;
  final String kind; // cloud / cabin / moon

  const SceneSticker({super.key, this.size = 44, this.kind = 'cloud'});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.3),
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _StickerPainter(kind)),
      ),
    );
  }
}

class _StickerPainter extends CustomPainter {
  final String kind;
  _StickerPainter(this.kind);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bg = switch (kind) {
      'cabin' => const [Color(0xFFFFE3C9), Color(0xFFFFD3D8)],
      'moon' => const [Color(0xFFDCD6FF), Color(0xFFB9D8FF)],
      _ => const [Color(0xFFD8ECFF), Color(0xFFEFF0FF)],
    };
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bg,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    final white = Paint()..color = Colors.white.withValues(alpha: 0.9);
    switch (kind) {
      case 'cabin':
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.2, h * 0.62)
            ..lineTo(w * 0.5, h * 0.34)
            ..lineTo(w * 0.8, h * 0.62)
            ..close(),
          Paint()..color = const Color(0xFFE8A48F),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.28, h * 0.6, w * 0.44, h * 0.28),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFFFFF6EC),
        );
        canvas.drawCircle(Offset(w * 0.5, h * 0.74), w * 0.05, Paint()..color = const Color(0xFFFFD79A));
        break;
      case 'moon':
        final c = Offset(w * 0.5, h * 0.46);
        final r = w * 0.2;
        final outer = Path()..addOval(Rect.fromCircle(center: c, radius: r));
        final cut = Path()..addOval(Rect.fromCircle(center: c.translate(r * 0.5, -r * 0.3), radius: r * 0.9));
        canvas.drawPath(Path.combine(PathOperation.difference, outer, cut),
            Paint()..color = const Color(0xFFFFF6D4));
        canvas.drawCircle(Offset(w * 0.72, h * 0.26), w * 0.03, white);
        canvas.drawCircle(Offset(w * 0.3, h * 0.3), w * 0.022, white);
        break;
      default:
        canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.5, h * 0.56), width: w * 0.6, height: h * 0.26), white);
        canvas.drawCircle(Offset(w * 0.42, h * 0.46), w * 0.14, white);
        canvas.drawCircle(Offset(w * 0.6, h * 0.5), w * 0.11, white);
    }
  }

  @override
  bool shouldRepaint(covariant _StickerPainter old) => old.kind != kind;
}