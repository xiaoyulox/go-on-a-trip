// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// 一天中的三个时段，对应三套马卡龙配色。
enum TimePhase { day, dusk, night }

extension TimePhaseX on TimePhase {
  /// 时段中文名，用于顶部提示。
  String get label => switch (this) {
        TimePhase.day => '风和日丽',
        TimePhase.dusk => '落日黄昏',
        TimePhase.night => '星空夜曲',
      };

  /// 时段小图标。
  IconData get icon => switch (this) {
        TimePhase.day => Icons.wb_sunny_rounded,
        TimePhase.dusk => Icons.wb_twilight_rounded,
        TimePhase.night => Icons.nightlight_round,
      };

  /// 根据当前小时推断时段。
  /// 白天 7:00-15:59 / 黄昏 16:00-18:59 / 夜晚 19:00-6:59。
  static TimePhase fromHour(int hour) {
    if (hour >= 7 && hour < 16) return TimePhase.day;
    if (hour >= 16 && hour < 19) return TimePhase.dusk;
    return TimePhase.night;
  }
}

/// 超大圆角规范：卡片 28，弹层 32，胶囊 999。
class AppRadius {
  static const double small = 20;
  static const double card = 28;
  static const double sheet = 32;
  static const double pill = 999;
}

/// 动画时长规范：整体节奏偏慢（400-800ms）。
class AppMotion {
  static const Duration fast = Duration(milliseconds: 400);
  static const Duration normal = Duration(milliseconds: 600);
  static const Duration slow = Duration(milliseconds: 800);
  static const Duration theme = Duration(milliseconds: 900);
  static const Curve curve = Curves.easeOutCubic;
}

/// 一套「马卡龙低饱和」配色。
class TripPalette {
  final TimePhase phase;

  /// 背景大渐变（天空 / 页面底色）。
  final List<Color> skyGradient;

  /// 内容区柔和底色（卡片下方列表用）。
  final List<Color> pageGradient;

  /// 卡片底色（半透明玻璃感）。
  final Color surface;

  /// 次级填充：标签、输入框、气泡。
  final Color surfaceAlt;

  /// 卡片描边色（很淡）。
  final Color border;

  final Color textPrimary;
  final Color textSecondary;

  /// 主强调色（按钮、选中态）。
  final Color accent;

  /// 强调色的浅色版本（浅底按钮、标签底）。
  final Color accentSoft;

  /// 柔和阴影色：用主色淡色，绝不用黑色。
  final Color shadow;

  /// 用户气泡 / AI 气泡。
  final Color bubbleMine;
  final Color bubbleAi;

  bool get isDark => phase == TimePhase.night;

  /// 不透明的卡片底色：放照片的卡片必须用它，避免半透明玻璃底把浅色文字
  /// 叠到亮色照片上导致看不清。
  Color get surfaceSolid => isDark ? const Color(0xFF332E5E) : const Color(0xFFFFFDFB);

  const TripPalette({
    required this.phase,
    required this.skyGradient,
    required this.pageGradient,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentSoft,
    required this.shadow,
    required this.bubbleMine,
    required this.bubbleAi,
  });

  /// 白天：风和日丽，天蓝 → 浅紫 → 淡粉。
  static const TripPalette day = TripPalette(
    phase: TimePhase.day,
    skyGradient: [
      Color(0xFFBDDFFF),
      Color(0xFFD8EDFF),
      Color(0xFFEDE9FF),
      Color(0xFFFFF1F6),
    ],
    pageGradient: [
      Color(0xFFF2F9FF),
      Color(0xFFF6F3FF),
      Color(0xFFFFF7FA),
    ],
    surface: Color(0xF2FFFFFF),
    surfaceAlt: Color(0xFFEAF4FF),
    border: Color(0x8CD6E7FF),
    textPrimary: Color(0xFF4A556F),
    textSecondary: Color(0xFF8E9AB5),
    accent: Color(0xFF8FB9EE),
    accentSoft: Color(0xFFDCEBFF),
    shadow: Color(0xFFAAC9EA),
    bubbleMine: Color(0xFFD9EAFF),
    bubbleAi: Color(0xF2FFFFFF),
  );

  /// 黄昏：落日夕阳，蜜桃 → 藕粉 → 淡紫。
  static const TripPalette dusk = TripPalette(
    phase: TimePhase.dusk,
    skyGradient: [
      Color(0xFFFFD9BE),
      Color(0xFFFFC9C6),
      Color(0xFFEAC7E3),
      Color(0xFFC9C0EC),
    ],
    pageGradient: [
      Color(0xFFFFF4EC),
      Color(0xFFFFF0F2),
      Color(0xFFF6EFFF),
    ],
    surface: Color(0xF5FFF9F4),
    surfaceAlt: Color(0xFFFFE9DC),
    border: Color(0x8CFFD5C2),
    textPrimary: Color(0xFF6B4C59),
    textSecondary: Color(0xFFA3828F),
    accent: Color(0xFFF3A78C),
    accentSoft: Color(0xFFFFE3D6),
    shadow: Color(0xFFEFB9A6),
    bubbleMine: Color(0xFFFFE2D2),
    bubbleAi: Color(0xF5FFF9F4),
  );

  /// 夜晚：星空，深靛 → 暗紫，点缀月光青。
  static const TripPalette night = TripPalette(
    phase: TimePhase.night,
    skyGradient: [
      Color(0xFF221F44),
      Color(0xFF2C2857),
      Color(0xFF3B3468),
      Color(0xFF4C4279),
    ],
    pageGradient: [
      Color(0xFF262244),
      Color(0xFF2E2A55),
      Color(0xFF3A3366),
    ],
    surface: Color(0x2EFFFFFF),
    surfaceAlt: Color(0x1FFFFFFF),
    border: Color(0x38FFFFFF),
    textPrimary: Color(0xFFF1EEFF),
    textSecondary: Color(0xFFB4AEDD),
    accent: Color(0xFFB0A4F5),
    accentSoft: Color(0x59B0A4F5),
    shadow: Color(0xFF12102C),
    bubbleMine: Color(0x66B0A4F5),
    bubbleAi: Color(0x24FFFFFF),
  );

  static TripPalette of(TimePhase phase) => switch (phase) {
        TimePhase.day => day,
        TimePhase.dusk => dusk,
        TimePhase.night => night,
      };

  /// 柔和阴影：大 blurRadius + 低透明度 + 主色淡色。
  List<BoxShadow> softShadow({double blur = 30, double dy = 14, double alpha = 0.28}) => [
        BoxShadow(
          color: shadow.withValues(alpha: alpha),
          blurRadius: blur,
          offset: Offset(0, dy),
          spreadRadius: dy > 20 ? 2 : 0,
        ),
        BoxShadow(
          color: shadow.withValues(alpha: alpha * 0.35),
          blurRadius: blur * 0.45,
          offset: const Offset(0, 4),
        ),
      ];
}

/// 按真实时间自动切换主题的控制器，同时支持手动预览三个时段。
class TimeThemeController extends ChangeNotifier {
  TimeThemeController() {
    final forced = _forcedFromUrl();
    _manual = forced;
    _phase = forced ?? TimePhaseX.fromHour(DateTime.now().hour);
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _tick());
  }

  /// 演示/截图时可以带 `?phase=day|dusk|night` 直接锁定某个时段。
  static TimePhase? _forcedFromUrl() {
    switch (Uri.base.queryParameters['phase']) {
      case 'day':
        return TimePhase.day;
      case 'dusk':
        return TimePhase.dusk;
      case 'night':
        return TimePhase.night;
      default:
        return null;
    }
  }

  late TimePhase _phase;
  TimePhase? _manual;
  Timer? _timer;

  TimePhase get phase => _phase;
  TripPalette get palette => TripPalette.of(_phase);

  /// 是否处于手动预览（非跟随时间）。
  bool get isManual => _manual != null;

  void _tick() {
    if (_manual != null) return;
    final next = TimePhaseX.fromHour(DateTime.now().hour);
    if (next != _phase) {
      _phase = next;
      notifyListeners();
    }
  }

  /// 手动切换到下一个时段，方便演示三种主题。
  void cyclePhase() {
    final order = TimePhase.values;
    final current = _manual ?? _phase;
    final next = order[(order.indexOf(current) + 1) % order.length];
    _manual = next;
    _phase = next;
    notifyListeners();
  }

  /// 回到跟随真实时间。
  void followClock() {
    _manual = null;
    _phase = TimePhaseX.fromHour(DateTime.now().hour);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// 让整棵子树都能拿到当前配色。
class TimeThemeScope extends InheritedNotifier<TimeThemeController> {
  const TimeThemeScope({
    super.key,
    required TimeThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static TimeThemeController controllerOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TimeThemeScope>();
    assert(scope != null, 'TimeThemeScope 未挂载到 Widget 树');
    return scope!.notifier!;
  }

  static TripPalette paletteOf(BuildContext context) =>
      TripPalette.of(controllerOf(context).phase);

  /// 不建立依赖的读取（用于 onPressed 里切主题）。
  static TimeThemeController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<TimeThemeScope>();
    assert(scope != null, 'TimeThemeScope 未挂载到 Widget 树');
    return scope!.notifier!;
  }
}

/// 把写实的 OSM 地图瓦片压成柔和插画色调：降饱和 + 偏移染色，
/// 夜晚还会整体压暗，避免亮白地图破坏星空氛围。
List<double> mapColorMatrix(TripPalette p) {
  switch (p.phase) {
    case TimePhase.night:
      return const <double>[
        0.26, 0.05, 0.03, 0, 10,
        0.04, 0.27, 0.06, 0, 12,
        0.08, 0.08, 0.34, 0, 30,
        0, 0, 0, 1, 0,
      ];
    case TimePhase.dusk:
      return const <double>[
        0.74, 0.12, 0.04, 0, 30,
        0.10, 0.70, 0.10, 0, 22,
        0.12, 0.12, 0.74, 0, 26,
        0, 0, 0, 1, 0,
      ];
    case TimePhase.day:
      return const <double>[
        0.72, 0.16, 0.06, 0, 26,
        0.10, 0.74, 0.12, 0, 26,
        0.14, 0.14, 0.82, 0, 34,
        0, 0, 0, 1, 0,
      ];
  }
}

/// 根据配色生成 ThemeData：圆润字体、大圆角、软阴影、去掉深色硬边。
ThemeData buildTripTheme(TripPalette p) {
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: p.isDark ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: p.accent,
    onPrimary: p.isDark ? const Color(0xFF241F45) : Colors.white,
    secondary: p.accent,
    surface: p.surface,
    onSurface: p.textPrimary,
    surfaceContainerHighest: p.surfaceAlt,
    outline: p.border,
  );

  // CnFont 是可选字体族：pubspec 里注册了 assets/fonts 下的中文字体时才生效，
  // 没注册时 Flutter 自动回退到系统字体（PingFang SC / Noto Sans CJK），不影响构建。
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'CnFont');

  return base.copyWith(
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: Colors.transparent,
    splashFactory: InkSparkle.splashFactory,
    textTheme: base.textTheme
        .apply(
          fontFamily: 'CnFont',
          bodyColor: p.textPrimary,
          displayColor: p.textPrimary,
        )
        .copyWith(
          headlineMedium: TextStyle(
              fontFamily: 'CnFont',
              fontSize: 24,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.4,
              color: p.textPrimary),
          titleLarge: TextStyle(
              fontFamily: 'CnFont',
              fontSize: 19,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.4,
              color: p.textPrimary),
          bodyLarge: TextStyle(
              fontFamily: 'CnFont',
              fontSize: 16,
              height: 1.7,
              color: p.textPrimary),
          bodyMedium: TextStyle(
              fontFamily: 'CnFont',
              fontSize: 14,
              height: 1.65,
              color: p.textPrimary),
          bodySmall: TextStyle(
              fontFamily: 'CnFont',
              fontSize: 12,
              height: 1.6,
              color: p.textSecondary),
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      foregroundColor: p.textPrimary,
      titleTextStyle: TextStyle(
        fontFamily: 'CnFont',
        fontSize: 18,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.2,
        color: p.textPrimary,
      ),
      iconTheme: IconThemeData(color: p.textPrimary.withValues(alpha: 0.8), size: 21),
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: p.isDark ? const Color(0xFF241F45) : Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        textStyle: const TextStyle(
            fontFamily: 'CnFont', fontSize: 15, fontWeight: FontWeight.w500, letterSpacing: 0.6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.textPrimary,
        side: BorderSide(color: p.border, width: 1.2),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        textStyle: const TextStyle(
            fontFamily: 'CnFont', fontSize: 15, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.textPrimary,
        textStyle: const TextStyle(fontFamily: 'CnFont', fontSize: 14),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: p.textPrimary.withValues(alpha: 0.8),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.isDark ? p.surfaceAlt : Colors.white.withValues(alpha: 0.82),
      hintStyle: TextStyle(fontFamily: 'CnFont', color: p.textSecondary, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: BorderSide(color: p.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: BorderSide(color: p.accent.withValues(alpha: 0.8), width: 1.4),
      ),
    ),
    dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.isDark ? const Color(0xFF322D5C) : Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      dragHandleColor: p.border,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.isDark ? const Color(0xFF322D5C) : const Color(0xFFFFFDFB),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.isDark ? const Color(0xFF4A4278) : const Color(0xFF6E7C9B),
      contentTextStyle: const TextStyle(fontFamily: 'CnFont', color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.small)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: p.accent,
      linearTrackColor: p.accentSoft,
      circularTrackColor: p.accentSoft,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: p.surfaceAlt,
      side: BorderSide(color: p.border),
      labelStyle: TextStyle(fontFamily: 'CnFont', color: p.textPrimary, fontSize: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
    ),
  );
}