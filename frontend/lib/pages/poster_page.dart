// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../models/checkin.dart';
import '../models/poster.dart';
import '../services/api_service.dart';
import '../services/poster_saver.dart';
import '../theme/app_theme.dart';
import '../widgets/sky_background.dart';

/// 海报模板风格：底色统一用柔和深色，避免纯黑硬对比。
class _PosterStyle {
  const _PosterStyle(this.name, this.gradientColor, this.accent);

  final String name;
  final Color gradientColor;
  final Color accent;
}

const List<_PosterStyle> _styles = [
  _PosterStyle('奶油云', Color(0xFF5C6E92), Color(0xFFFFE3EC)),
  _PosterStyle('蜜桃霞', Color(0xFF7A5A64), Color(0xFFFFD9C4)),
  _PosterStyle('星空紫', Color(0xFF2E2A55), Color(0xFFC9BEF5)),
];

const List<String> _vibes = ['治愈', '文艺', '热血', '幽默'];

/// AI 海报页：用打卡照片 + AI 文案排版成海报，可保存 PNG 到本地。
class PosterPage extends StatefulWidget {
  const PosterPage({super.key, required this.checkin});

  final Checkin checkin;

  @override
  State<PosterPage> createState() => _PosterPageState();
}

class _PosterPageState extends State<PosterPage> {
  static const double _posterWidth = 360;
  static const double _posterHeight = 480;

  final ApiService _api = ApiService();
  final GlobalKey _posterKey = GlobalKey();

  PosterCopy? _copy;
  bool _loadingCopy = true;
  String _error = '';
  int _styleIndex = 0;
  String _vibe = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  Future<void> _generate() async {
    setState(() {
      _loadingCopy = true;
      _error = '';
    });
    try {
      final copy = await _api.aiPoster(
        placeName: widget.checkin.placeName,
        landmark: widget.checkin.landmark,
        note: widget.checkin.note,
        vibe: _vibe,
      );
      if (!mounted) return;
      setState(() {
        _copy = copy;
        _loadingCopy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _copy = PosterCopy.fallback(widget.checkin.placeName);
        _error = '文案生成失败，已用本地模板文案';
        _loadingCopy = false;
      });
    }
  }

  Future<void> _savePoster() async {
    setState(() => _saving = true);
    try {
      final boundary =
          _posterKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw Exception('海报渲染失败');
      final ok = await savePngToLocal(
        data.buffer.asUint8List(),
        'jilin_poster_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ok ? '海报已保存到本地下载目录' : '当前平台暂不支持直接保存')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('保存失败: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return SkyScaffold(
      decorationOpacity: 0.55,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('AI 旅行海报'),
            const SizedBox(height: 2),
            Text('把这一天的记忆做成一张卡片',
                style: TextStyle(fontSize: 11, letterSpacing: 1.1, color: p.textSecondary)),
          ],
        ),
        toolbarHeight: 64,
        actions: [
          IconButton(
            tooltip: '换一批文案',
            icon: const Icon(Icons.auto_awesome_rounded),
            onPressed: _loadingCopy ? null : _generate,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.sheet),
                      boxShadow: [
                        BoxShadow(
                          color: p.shadow.withValues(alpha: 0.42),
                          blurRadius: 44,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sheet),
                      child: RepaintBoundary(
                        key: _posterKey,
                        child: SizedBox(
                          width: _posterWidth,
                          height: _posterHeight,
                          child: _buildPoster(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          _buildControls(p),
        ],
      ),
    );
  }

  Widget _buildPoster() {
    final style = _styles[_styleIndex];
    final copy = _copy;
    final date = widget.checkin.createdAt.split(' ').first;

    return Stack(
      fit: StackFit.expand,
      children: [
        // 主图：用户打卡照片
        Image.network(
          ApiService.mediaUrl(widget.checkin.photoUrl),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            color: const Color(0xFF3B3560),
            child: const Icon(Icons.image_not_supported_rounded,
                color: Colors.white24, size: 48),
          ),
        ),
        // 底部压暗，保证文字可读（不用纯黑）
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.35, 0.62, 1.0],
              colors: [
                Colors.transparent,
                Colors.transparent,
                style.gradientColor.withValues(alpha: 0.5),
                style.gradientColor.withValues(alpha: 0.94),
              ],
            ),
          ),
        ),
        // 顶部品牌标
        Positioned(
          top: 18,
          left: 18,
          right: 18,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: style.accent.withValues(alpha: 0.7)),
                ),
                child: Text(
                  '吉林市文旅',
                  style: TextStyle(
                    fontSize: 10,
                    color: style.accent,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                date,
                style: TextStyle(
                    fontSize: 10, color: Colors.white.withValues(alpha: 0.7)),
              ),
            ],
          ),
        ),
        // 底部文案区
        Positioned(
          left: 20,
          right: 20,
          bottom: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_loadingCopy)
                Text('正在生成文案…',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55), fontSize: 13)),
              if (!_loadingCopy && copy != null) ...[
                if (copy.quote.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Text(
                      copy.quote,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: style.accent.withValues(alpha: 0.92),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                Text(
                  copy.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 26,
                    height: 1.18,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  copy.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Colors.white.withValues(alpha: 0.84),
                  ),
                ),
                if (copy.tags.isNotEmpty) ...[
                  const SizedBox(height: 11),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final t in copy.tags.take(3))
                        Container(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.42)),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            '#$t',
                            style: const TextStyle(fontSize: 9.5, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 13),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.22),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        [
                          widget.checkin.placeName,
                          if (widget.checkin.landmark.isNotEmpty)
                            widget.checkin.landmark,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 10, color: Colors.white.withValues(alpha: 0.74)),
                      ),
                    ),
                    Text(
                      'AI 生成',
                      style: TextStyle(
                          fontSize: 9, color: Colors.white.withValues(alpha: 0.42)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls(TripPalette p) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: p.isDark
                ? const Color(0xFF322D5C).withValues(alpha: 0.94)
                : Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(AppRadius.sheet),
            border: Border.all(color: p.border),
            boxShadow: p.softShadow(blur: 30, dy: 12, alpha: 0.22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(_error,
                      style: TextStyle(fontSize: 11, color: p.textSecondary)),
                ),
              // 文案风格
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _vibes.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (ctx, i) {
                    final v = _vibes[i];
                    return _pill(p, v, _vibe == v, () {
                      setState(() => _vibe = v);
                      _generate();
                    }, enabled: !_loadingCopy);
                  },
                ),
              ),
              const SizedBox(height: 10),
              // 模板配色
              Row(
                children: [
                  Text('配色', style: TextStyle(fontSize: 12, color: p.textSecondary)),
                  const SizedBox(width: 10),
                  for (var i = 0; i < _styles.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _pill(p, _styles[i].name, _styleIndex == i,
                          () => setState(() => _styleIndex = i)),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('换文案'),
                      onPressed: _loadingCopy ? null : _generate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      icon: _saving
                          ? const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.download_rounded, size: 18),
                      label: Text(_saving ? '保存中…' : '保存海报'),
                      onPressed: (_saving || _loadingCopy) ? null : _savePoster,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(TripPalette p, String label, bool selected, VoidCallback onTap,
      {bool enabled = true}) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? p.accent
              : (p.isDark ? p.surfaceAlt : Colors.white.withValues(alpha: 0.75)),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: selected ? p.accent : p.border, width: 1.2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 0.3,
            color: selected
                ? (p.isDark ? const Color(0xFF241F45) : Colors.white)
                : p.textPrimary.withValues(alpha: enabled ? 0.82 : 0.4),
          ),
        ),
      ),
    );
  }
}