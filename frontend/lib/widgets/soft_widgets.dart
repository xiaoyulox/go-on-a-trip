// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 卡片统一的柔和容器：大圆角 + 淡色软阴影 + 极淡描边。
class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Color? color;
  final List<Color>? gradient;
  final bool shadow;
  final BoxBorder? border;
  final VoidCallback? onTap;

  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.radius = AppRadius.card,
    this.color,
    this.gradient,
    this.shadow = true,
    this.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    final content = AnimatedContainer(
      duration: AppMotion.normal,
      curve: AppMotion.curve,
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? p.surface) : null,
        gradient: gradient == null
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradient!,
              ),
        borderRadius: BorderRadius.circular(radius),
        border: border ?? Border.all(color: p.border, width: 1),
        boxShadow: shadow ? p.softShadow() : null,
      ),
      child: child,
    );
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: onTap == null
          ? content
          : GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: content),
    );
  }
}

/// 缓慢淡入 + 轻微上浮。用于页面内容依次出现。
class FadeInUp extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offset;

  const FadeInUp({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.slow,
    this.offset = 16,
  });

  @override
  State<FadeInUp> createState() => _FadeInUpState();
}

class _FadeInUpState extends State<FadeInUp> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    Future<void>.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _ctrl, curve: AppMotion.curve);
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) => Opacity(
        opacity: curved.value,
        child: Transform.translate(
          offset: Offset(0, widget.offset * (1 - curved.value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// 缓慢呼吸缩放（播放按钮、主 CTA）。
class Breathe extends StatefulWidget {
  final Widget child;
  final double scale;
  final Duration period;

  const Breathe({
    super.key,
    required this.child,
    this.scale = 1.04,
    this.period = const Duration(milliseconds: 3600),
  });

  @override
  State<Breathe> createState() => _BreatheState();
}

class _BreatheState extends State<Breathe> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: widget.period)..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final v = Curves.easeInOutSine.transform(_ctrl.value);
        return Transform.scale(scale: 1 + (widget.scale - 1) * v, child: child);
      },
      child: widget.child,
    );
  }
}

/// 上下轻飘（装饰插画、云朵卡片）。
class Floaty extends StatefulWidget {
  final Widget child;
  final double distance;
  final Duration period;
  final Duration delay;

  const Floaty({
    super.key,
    required this.child,
    this.distance = 8,
    this.period = const Duration(milliseconds: 4200),
    this.delay = Duration.zero,
  });

  @override
  State<Floaty> createState() => _FloatyState();
}

class _FloatyState extends State<Floaty> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: widget.period);

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final v = Curves.easeInOutSine.transform(_ctrl.value);
        return Transform.translate(
          offset: Offset(0, (v * 2 - 1) * widget.distance),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// 微光闪烁（小星星、小点缀）。
class Twinkle extends StatefulWidget {
  final Widget child;
  final double minOpacity;
  final Duration period;
  final Duration delay;

  const Twinkle({
    super.key,
    required this.child,
    this.minOpacity = 0.35,
    this.period = const Duration(milliseconds: 2600),
    this.delay = Duration.zero,
  });

  @override
  State<Twinkle> createState() => _TwinkleState();
}

class _TwinkleState extends State<Twinkle> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: widget.period);

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final v = Curves.easeInOutSine.transform(_ctrl.value);
        return Opacity(
          opacity: widget.minOpacity + (1 - widget.minOpacity) * v,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// 段落小标题：左侧小圆点 + 轻字重标题。
class SoftSectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SoftSectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: p.accent,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(color: p.accent.withValues(alpha: 0.5), blurRadius: 10, spreadRadius: 1),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.8,
                color: p.textPrimary,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// 柔和胶囊标签。
class SoftTag extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color? color;

  const SoftTag(this.text, {super.key, this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    final c = color ?? p.accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: c.withValues(alpha: p.isDark ? 0.22 : 0.18),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: c),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(fontSize: 12, color: c, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

/// 手绘感圆形贴纸头像：柔和渐变底 + 简笔表情。
class StickerAvatar extends StatelessWidget {
  final double size;
  final String emoji;
  final List<Color> colors;

  const StickerAvatar({
    super.key,
    this.size = 40,
    this.emoji = '🌙',
    this.colors = const [Color(0xFFFFE6F0), Color(0xFFDCEBFF)],
  });

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: Colors.white.withValues(alpha: p.isDark ? 0.28 : 0.9), width: 2),
        boxShadow: [
          BoxShadow(color: p.shadow.withValues(alpha: 0.32), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: TextStyle(fontSize: size * 0.46)),
    );
  }
}

/// 装饰用小星星（四芒），可配合 [Twinkle] 使用。
class Sparkle extends StatelessWidget {
  final double size;
  final Color color;

  const Sparkle({super.key, this.size = 14, this.color = const Color(0xFFFFF2B8)});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _SparklePainter(color));
  }
}

class _SparklePainter extends CustomPainter {
  final Color color;
  _SparklePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final path = Path();
    // 四芒星：短边用二次贝塞尔做柔和收腰
    path.moveTo(c.dx, c.dy - r);
    path.quadraticBezierTo(c.dx + r * 0.14, c.dy - r * 0.14, c.dx + r, c.dy);
    path.quadraticBezierTo(c.dx + r * 0.14, c.dy + r * 0.14, c.dx, c.dy + r);
    path.quadraticBezierTo(c.dx - r * 0.14, c.dy + r * 0.14, c.dx - r, c.dy);
    path.quadraticBezierTo(c.dx - r * 0.14, c.dy - r * 0.14, c.dx, c.dy - r);
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SparklePainter old) => old.color != color;
}

/// 顶部时段胶囊：显示「风和日丽 / 落日黄昏 / 星空夜曲」，点击切换三个时段预览。
class PhaseChip extends StatelessWidget {
  const PhaseChip({super.key});

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    final controller = TimeThemeScope.controllerOf(context);
    return GestureDetector(
      onTap: controller.cyclePhase,
      // 长按回到「跟随真实时间」
      onLongPress: controller.followClock,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: p.isDark ? Colors.white.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: p.border),
          boxShadow: p.softShadow(blur: 20, dy: 8, alpha: 0.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(p.phase.icon, size: 15, color: p.accent),
            const SizedBox(width: 6),
            Text(
              p.phase.label,
              style: TextStyle(fontSize: 12.5, color: p.textPrimary.withValues(alpha: 0.85)),
            ),
            const SizedBox(width: 4),
            Icon(Icons.autorenew_rounded,
                size: 13, color: p.textSecondary.withValues(alpha: 0.7)),
          ],
        ),
      ),
    );
  }
}

/// 简笔手绘小表情：用于 AI 头像等。表情随闭眼/微笑变化。
class SketchFace extends StatelessWidget {
  final double size;
  final bool smiling;

  const SketchFace({super.key, this.size = 36, this.smiling = true});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _SketchFacePainter(smiling));
  }
}

class _SketchFacePainter extends CustomPainter {
  final bool smiling;
  _SketchFacePainter(this.smiling);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final c = Offset(w / 2, w / 2);
    // 脸
    canvas.drawCircle(
      c,
      w * 0.44,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF3E2), Color(0xFFFFE0EC)],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.44)),
    );
    // 头发
    final hair = Path()
      ..moveTo(c.dx - w * 0.45, c.dy - w * 0.06)
      ..quadraticBezierTo(c.dx - w * 0.46, c.dy - w * 0.52, c.dx, c.dy - w * 0.5)
      ..quadraticBezierTo(c.dx + w * 0.46, c.dy - w * 0.52, c.dx + w * 0.45, c.dy - w * 0.06)
      ..quadraticBezierTo(c.dx + w * 0.3, c.dy - w * 0.3, c.dx, c.dy - w * 0.28)
      ..quadraticBezierTo(c.dx - w * 0.3, c.dy - w * 0.3, c.dx - w * 0.45, c.dy - w * 0.06)
      ..close();
    canvas.drawPath(hair, Paint()..color = const Color(0xFF6E6486));

    final eye = Paint()
      ..color = const Color(0xFF5A5470)
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // 眼睛（闭眼弯弧）
    final left = Rect.fromCenter(
        center: Offset(c.dx - w * 0.15, c.dy + w * 0.02),
        width: w * 0.16,
        height: w * 0.11);
    final right = Rect.fromCenter(
        center: Offset(c.dx + w * 0.15, c.dy + w * 0.02),
        width: w * 0.16,
        height: w * 0.11);
    canvas.drawArc(left, math.pi * 1.1, math.pi * 0.8, false, eye);
    canvas.drawArc(right, math.pi * 1.1, math.pi * 0.8, false, eye);

    // 腮红
    final blush = Paint()..color = const Color(0xFFFFB6C8).withValues(alpha: 0.55);
    canvas.drawCircle(Offset(c.dx - w * 0.26, c.dy + w * 0.14), w * 0.07, blush);
    canvas.drawCircle(Offset(c.dx + w * 0.26, c.dy + w * 0.14), w * 0.07, blush);

    // 嘴
    final mouth = Rect.fromCenter(
        center: Offset(c.dx, c.dy + w * 0.17),
        width: w * 0.14,
        height: w * 0.1);
    canvas.drawArc(mouth, math.pi * 0.15, math.pi * 0.7, false, eye..strokeWidth = w * 0.04);
  }

  @override
  bool shouldRepaint(covariant _SketchFacePainter old) => old.smiling != smiling;
}