// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'lottie_art.dart';

/// 会根据真实时间变化的全屏天空背景：
/// 白天 = 渐变天空 + 太阳光晕 + 漂浮云朵；
/// 黄昏 = 蜜桃渐变 + 低垂夕阳 + 云朵；
/// 夜晚 = 深靛夜空 + 月亮 + 闪烁星星。
///
/// 整体节奏很慢（云朵 60s 漂过屏幕，星星 3-7s 呼吸一次）。
class SkyBackground extends StatefulWidget {
  final TripPalette palette;

  /// 是否绘制太阳/月亮/星星/云朵等装饰。
  final bool decorations;

  /// 装饰元素整体透明度，页面内容很满时调低。
  final double decorationOpacity;

  const SkyBackground({
    super.key,
    required this.palette,
    this.decorations = true,
    this.decorationOpacity = 1,
  });

  @override
  State<SkyBackground> createState() => _SkyBackgroundState();
}

class _SkyBackgroundState extends State<SkyBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    _stars = _makeStars();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 60))..repeat();
  }

  static List<_Star> _makeStars() {
    final rnd = math.Random(7);
    return List.generate(70, (_) {
      return _Star(
        x: rnd.nextDouble(),
        y: rnd.nextDouble() * 0.72,
        r: 0.9 + rnd.nextDouble() * 1.9,
        speed: 0.35 + rnd.nextDouble() * 1.5,
        phase: rnd.nextDouble() * math.pi * 2,
      );
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return AnimatedContainer(
      duration: AppMotion.theme,
      curve: Curves.easeInOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: p.skyGradient,
          stops: const [0, 0.36, 0.72, 1],
        ),
      ),
      child: widget.decorations
          ? IgnorePointer(
              child: AnimatedSwitcher(
                duration: AppMotion.slow,
                child: AnimatedBuilder(
                  key: ValueKey(p.phase),
                  animation: _ctrl,
                  builder: (context, _) {
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        if (p.phase == TimePhase.night)
                          CustomPaint(
                            painter: _StarPainter(stars: _stars, t: _ctrl.value,
                                opacity: widget.decorationOpacity),
                          ),
                        ..._celestial(p),
                        if (p.phase != TimePhase.night)
                          CustomPaint(
                            painter: _CloudPainter(t: _ctrl.value, isDark: false,
                                opacity: 0.55 * widget.decorationOpacity),
                          )
                        else
                          CustomPaint(
                            painter: _CloudPainter(t: _ctrl.value, isDark: true,
                                opacity: 0.16 * widget.decorationOpacity),
                          ),
                      ],
                    );
                  },
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  /// 太阳 / 落日 / 月亮。
  List<Widget> _celestial(TripPalette p) {
    final o = widget.decorationOpacity;
    if (p.phase == TimePhase.night) {
      return [
        Positioned(
          top: 34,
          right: 26,
          child: _Glow(
            size: 158,
            color: const Color(0xFFFDF4C8),
            glowAlpha: 0.18 * o,
            child: Opacity(
              opacity: o,
              child: const LottieArt('moon', size: 96),
            ),
          ),
        ),
      ];
    }
    final sunset = p.phase == TimePhase.dusk;
    return [
      // 漂浮的笑脸云朵（Lottie）
      Positioned(
        left: -6,
        top: 12,
        child: Opacity(opacity: 0.85 * o, child: const LottieArt('cloud', size: 138)),
      ),
      Positioned(
        right: -4,
        top: 150,
        child: Opacity(opacity: 0.68 * o, child: const LottieArt('cloud', size: 106)),
      ),
      Positioned(
        top: sunset ? 90 : 52,
        right: sunset ? 54 : 42,
        child: _Glow(
          size: sunset ? 210 : 190,
          color: sunset ? const Color(0xFFFFC29A) : const Color(0xFFFFF3C4),
          glowAlpha: (sunset ? 0.38 : 0.5) * o,
          child: Container(
            width: sunset ? 78 : 88,
            height: sunset ? 78 : 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: sunset
                    ? const [Color(0xFFFFE3BC), Color(0xFFFFB48A)]
                    : const [Color(0xFFFFFBE4), Color(0xFFFFE9A8)],
              ),
              boxShadow: [
                BoxShadow(
                  color: (sunset ? const Color(0xFFFFB48A) : const Color(0xFFFFE29B))
                      .withValues(alpha: 0.55 * o),
                  blurRadius: 46,
                  spreadRadius: 10,
                ),
              ],
            ),
          ),
        ),
      ),
    ];
  }
}

/// 圆形柔光容器：外层大范围光晕。
class _Glow extends StatelessWidget {
  final double size;
  final Color color;
  final double glowAlpha;
  final Widget child;

  const _Glow({
    required this.size,
    required this.color,
    required this.glowAlpha,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [color.withValues(alpha: glowAlpha), color.withValues(alpha: 0)],
                  stops: const [0, 1],
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _Star {
  final double x;
  final double y;
  final double r;
  final double speed;
  final double phase;
  _Star({required this.x, required this.y, required this.r, required this.speed, required this.phase});
}

/// 星星：缓慢明暗呼吸 + 偶尔四芒闪光。
class _StarPainter extends CustomPainter {
  final List<_Star> stars;
  final double t;
  final double opacity;

  _StarPainter({required this.stars, required this.t, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final s in stars) {
      final breath = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(t * math.pi * 2 * s.speed + s.phase));
      paint.color = Colors.white.withValues(alpha: breath * 0.85 * opacity);
      canvas.drawCircle(Offset(s.x * size.width, s.y * size.height), s.r, paint);

      // 更大的星星加一点十字微光
      if (s.r > 2.2) {
        final glow = Paint()
          ..color = const Color(0xFFFFF6D8).withValues(alpha: breath * 0.5 * opacity)
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round;
        final c = Offset(s.x * size.width, s.y * size.height);
        canvas.drawLine(c.translate(-s.r * 2.4, 0), c.translate(s.r * 2.4, 0), glow);
        canvas.drawLine(c.translate(0, -s.r * 2.4), c.translate(0, s.r * 2.4), glow);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter old) => old.t != t || old.opacity != opacity;
}

/// 云朵：几团柔化圆 + 极慢横向漂移。
class _CloudPainter extends CustomPainter {
  final double t;
  final bool isDark;
  final double opacity;

  _CloudPainter({required this.t, required this.isDark, required this.opacity});

  static const List<List<double>> _clouds = [
    // [起始x, y, 缩放, 漂移速度]
    [0.04, 0.10, 1.0, 1.0],
    [0.42, 0.20, 0.72, 0.65],
    [0.66, 0.06, 1.22, 0.85],
    [0.18, 0.34, 0.55, 1.25],
    [0.78, 0.30, 0.86, 0.5],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final c in _clouds) {
      final speed = c[3];
      final x = ((c[0] + t * 0.12 * speed) % 1.5) - 0.28;
      final y = c[1] + 0.012 * math.sin(t * math.pi * 2 * 0.6 + c[0] * 9);
      final scale = c[2] * (size.width / 900).clamp(0.55, 1.35);
      _drawCloud(canvas, Offset(x * size.width, y * size.height), scale);
    }
  }

  void _drawCloud(Canvas canvas, Offset center, double scale) {
    final base = isDark ? const Color(0xFF9C93D6) : Colors.white;
    final paint = Paint()
      ..color = base.withValues(alpha: opacity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 12 * scale);

    final w = 110 * scale;
    final h = 34 * scale;
    canvas.drawOval(Rect.fromCenter(center: center, width: w, height: h), paint);
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(-w * 0.26, -h * 0.42), width: w * 0.6, height: h * 1.5),
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(w * 0.2, -h * 0.55), width: w * 0.5, height: h * 1.7),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CloudPainter old) => old.t != t || old.opacity != opacity;
}

/// 统一页面骨架：透明 Scaffold 浮在天空渐变之上。
class SkyScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool decorations;
  final double decorationOpacity;
  final bool resizeToAvoidBottomInset;

  const SkyScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.decorations = true,
    this.decorationOpacity = 1,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette = TimeThemeScope.paletteOf(context);
    return AnimatedContainer(
      duration: AppMotion.theme,
      curve: Curves.easeInOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: palette.pageGradient,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          SkyBackground(
            palette: palette,
            decorations: decorations,
            decorationOpacity: decorationOpacity,
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: appBar,
            floatingActionButton: floatingActionButton,
            bottomNavigationBar: bottomNavigationBar,
            resizeToAvoidBottomInset: resizeToAvoidBottomInset,
            body: body,
          ),
        ],
      ),
    );
  }
}