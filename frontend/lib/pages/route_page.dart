// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/illustrations.dart';
import '../widgets/sky_background.dart';
import '../widgets/soft_widgets.dart';

/// AI route generation: pick days / themes / budget, then ask the backend.
class RoutePage extends StatefulWidget {
  const RoutePage({super.key});

  @override
  State<RoutePage> createState() => _RoutePageState();
}

class _RoutePageState extends State<RoutePage> {
  final ApiService _api = ApiService();

  int _days = 2;
  final Set<String> _themes = {};
  String _budget = '中等';

  bool _loading = false;
  String? _result;
  String? _error;

  static const List<String> _themeOptions = ['滑雪', '雾凇', '亲子', '美食', '人文古迹'];
  static const List<String> _budgetOptions = ['经济', '中等', '舒适'];

  Future<void> _generate() async {
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final theme = _themes.join('、');
      final text = await _api.aiRoute(days: _days, theme: theme, budget: _budget);
      if (mounted) setState(() => _result = text);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return SkyScaffold(
      decorationOpacity: 0.65,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('AI 智能路线'),
            const SizedBox(height: 2),
            Text('告诉小吉你的偏好，慢慢规划',
                style: TextStyle(fontSize: 11, letterSpacing: 1.1, color: p.textSecondary)),
          ],
        ),
        toolbarHeight: 64,
        actions: const [PhaseChip(), SizedBox(width: 16)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
        children: [
          FadeInUp(
            child: Floaty(
              distance: 5,
              child: const MoonCloudScene(height: 124),
            ),
          ),
          const SizedBox(height: 18),
          FadeInUp(
            delay: const Duration(milliseconds: 90),
            child: SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SoftSectionTitle('玩几天'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var d = 1; d <= 5; d++)
                        _pill(p, '$d 天', _days == d, () => setState(() => _days = d)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const SoftSectionTitle('主题偏好（可多选）'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in _themeOptions)
                        _pill(p, t, _themes.contains(t), () {
                          setState(() {
                            if (_themes.contains(t)) {
                              _themes.remove(t);
                            } else {
                              _themes.add(t);
                            }
                          });
                        }),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const SoftSectionTitle('预算档位'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final b in _budgetOptions)
                        _pill(p, b, _budget == b, () => setState(() => _budget = b)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FadeInUp(
            delay: const Duration(milliseconds: 160),
            child: Breathe(
              scale: 1.015,
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  onPressed: _loading ? null : _generate,
                  icon: _loading
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.auto_awesome_rounded, size: 19),
                  label: Text(_loading ? '小吉正在规划…' : '生成路线'),
                ),
              ),
            ),
          ),
          if (_loading)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                '思考型模型生成长路线约需 30-60 秒，请稍候',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: p.textSecondary),
              ),
            ),
          const SizedBox(height: 20),
          if (_error != null) _errorBox(p),
          if (_result != null) _resultBox(p),
        ],
      ),
    );
  }

  /// 圆角胶囊选择按钮：未选中是淡底描边，选中是主色填充。
  Widget _pill(TripPalette p, String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? p.accent : (p.isDark ? p.surfaceAlt : Colors.white.withValues(alpha: 0.8)),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: selected ? p.accent : p.border, width: 1.2),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: p.accent.withValues(alpha: 0.42),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            letterSpacing: 0.4,
            fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
            color: selected
                ? (p.isDark ? const Color(0xFF241F45) : Colors.white)
                : p.textPrimary.withValues(alpha: 0.85),
          ),
        ),
      ),
    );
  }

  Widget _errorBox(TripPalette p) => SoftCard(
        padding: const EdgeInsets.all(18),
        color: p.isDark ? const Color(0x33E29A9A) : const Color(0xFFFFF1F1),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Color(0xFFE29A9A)),
            const SizedBox(width: 10),
            Expanded(
              child: Text('生成失败：$_error',
                  style: const TextStyle(fontSize: 13, color: Color(0xFFCE8A8A))),
            ),
          ],
        ),
      );

  Widget _resultBox(TripPalette p) => SoftCard(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const SketchFace(size: 28),
                const SizedBox(width: 10),
                Text('小吉为你规划的路线',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.6,
                      color: p.textPrimary,
                    )),
              ],
            ),
            const SizedBox(height: 14),
            SelectableText(
              _result!,
              style: TextStyle(fontSize: 14, height: 1.9, color: p.textPrimary.withValues(alpha: 0.92)),
            ),
          ],
        ),
      );
}