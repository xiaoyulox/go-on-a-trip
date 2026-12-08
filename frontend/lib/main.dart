// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'package:material_ui/material_ui.dart';

import 'pages/map_page.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const JilinTripApp());
}

class JilinTripApp extends StatefulWidget {
  const JilinTripApp({super.key});

  @override
  State<JilinTripApp> createState() => _JilinTripAppState();
}

class _JilinTripAppState extends State<JilinTripApp> {
  /// 跟随真实时间自动切换白天 / 黄昏 / 夜晚三套马卡龙主题。
  final TimeThemeController _theme = TimeThemeController();

  @override
  void dispose() {
    _theme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TimeThemeScope(
      controller: _theme,
      child: AnimatedBuilder(
        animation: _theme,
        builder: (context, _) {
          return MaterialApp(
            title: '吉林市文旅',
            debugShowCheckedModeBanner: false,
            theme: buildTripTheme(_theme.palette),
            // 主题切换时 MaterialApp 内部会用 AnimatedTheme 做平滑过渡。
            themeAnimationDuration: AppMotion.theme,
            themeAnimationCurve: Curves.easeInOutCubic,
            home: const MapPage(),
          );
        },
      ),
    );
  }
}