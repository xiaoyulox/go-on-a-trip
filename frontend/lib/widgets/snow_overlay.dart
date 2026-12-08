// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A lightweight animated snow / rime overlay stacked on top of the map.
///
/// Rendered as a [IgnorePointer] layer so it never blocks map gestures.
class SnowOverlay extends StatefulWidget {
  /// Number of falling particles.
  final int count;

  /// Snow (white flakes drifting down) or rime (soft frost shimmer).
  final bool showRime;

  const SnowOverlay({super.key, this.count = 60, this.showRime = false});

  @override
  State<SnowOverlay> createState() => _SnowOverlayState();
}

class _SnowOverlayState extends State<SnowOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  final math.Random _rnd = math.Random();
  late final List<_Flake> _flakes;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat();
    _flakes = List.generate(widget.count, (_) => _makeFlake());
  }

  _Flake _makeFlake() => _Flake(
        x: _rnd.nextDouble(),
        y: _rnd.nextDouble(),
        size: 4 + _rnd.nextDouble() * 8,
        speed: 0.2 + _rnd.nextDouble() * 0.6,
        drift: (_rnd.nextDouble() - 0.5) * 0.4,
      );

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          return CustomPaint(
            size: Size.infinite,
            painter: _SnowPainter(
              flakes: _flakes,
              t: _ctrl.value,
              showRime: widget.showRime,
            ),
          );
        },
      ),
    );
  }
}

class _Flake {
  double x; // 0..1 across screen
  double y; // 0..1 down screen
  final double size;
  final double speed;
  final double drift;
  _Flake({required this.x, required this.y, required this.size, required this.speed, required this.drift});
}

class _SnowPainter extends CustomPainter {
  final List<_Flake> flakes;
  final double t;
  final bool showRime;

  _SnowPainter({required this.flakes, required this.t, required this.showRime});

  @override
  void paint(Canvas canvas, Size size) {
    for (final f in flakes) {
      // Advance y by speed * t, wrap around top.
      final dy = (f.y + t * f.speed) % 1.0;
      final dx = (f.x + (t * f.drift)) % 1.0;
      final px = dx * size.width;
      final py = dy * size.height;

      final paint = Paint()
        ..color = showRime
            ? const Color(0xFFBDEBFF).withValues(alpha: 0.4)
            : Colors.white.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8);
      canvas.drawCircle(Offset(px, py), f.size / 3.6, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter old) => old.t != t;
}
