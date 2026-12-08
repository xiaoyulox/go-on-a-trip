// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/lottie_art.dart';
import '../widgets/sky_background.dart';
import '../widgets/soft_widgets.dart';

class AiChatPage extends StatefulWidget {
  /// Optional question to pre-fill, e.g. when opened from a place detail.
  final String? prefill;
  const AiChatPage({super.key, this.prefill});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final ApiService _api = ApiService();
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<_Msg> _msgs = [];
  bool _busy = false;

  static const List<String> _suggestions = [
    '吉林市两天怎么玩？',
    '雾凇岛什么时候去最好？',
    '推荐几家本地人爱吃的店',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.prefill != null && widget.prefill!.isNotEmpty) {
      _ctrl.text = widget.prefill!;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 80,
        duration: AppMotion.normal,
        curve: AppMotion.curve,
      );
    });
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _msgs.add(_Msg(role: 'user', text: text));
      _busy = true;
      _ctrl.clear();
    });
    _scrollToEnd();
    try {
      final reply = await _api.aiChat(text);
      if (mounted) {
        setState(() => _msgs.add(_Msg(role: 'ai', text: reply)));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _msgs.add(_Msg(role: 'ai', text: '请求失败：$e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    _scrollToEnd();
  }

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return SkyScaffold(
      decorationOpacity: 0.7,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('AI 导游'),
            const SizedBox(height: 2),
            Text('小吉陪你慢慢逛',
                style: TextStyle(fontSize: 11, letterSpacing: 1.2, color: p.textSecondary)),
          ],
        ),
        toolbarHeight: 62,
        actions: const [PhaseChip(), SizedBox(width: 16)],
      ),
      body: Column(
        children: [
          Expanded(
            child: _msgs.isEmpty ? _emptyState(p) : _list(),
          ),
          _composer(p),
        ],
      ),
    );
  }

  Widget _list() {
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
      itemCount: _msgs.length + (_busy ? 1 : 0),
      itemBuilder: (_, i) {
        if (i >= _msgs.length) return const _TypingBubble();
        return FadeInUp(
          key: ValueKey('${i}_${_msgs[i].hashCode}'),
          duration: AppMotion.normal,
          offset: 10,
          child: _bubble(_msgs[i]),
        );
      },
    );
  }

  Widget _emptyState(TripPalette p) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Column(
        children: [
          const SizedBox(height: 8),
          FadeInUp(
            child: Floaty(
              distance: 6,
              child: SizedBox(
                width: 118,
                height: 118,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: p.isDark
                              ? const [Color(0x59B0A4F5), Color(0x336E62C8)]
                              : const [Color(0xFFFFE9F2), Color(0xFFDCEBFF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                    const SketchFace(size: 74),
                    Positioned(
                      right: -4,
                      top: 0,
                      child: const LottieArt('star', size: 40),
                    ),
                    Positioned(
                      left: -6,
                      bottom: 10,
                      child: Opacity(
                        opacity: 0.85,
                        child: const LottieArt('star', size: 28),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '问我吉林市的景点、美食、路线吧',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              letterSpacing: 0.8,
              color: p.textPrimary.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 6),
          Text('小吉会给你慢慢讲',
              style: TextStyle(fontSize: 12, color: p.textSecondary, letterSpacing: 0.8)),
          const SizedBox(height: 26),
          for (var i = 0; i < _suggestions.length; i++)
            FadeInUp(
              delay: Duration(milliseconds: 160 + i * 110),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _suggestionChip(p, _suggestions[i]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _suggestionChip(TripPalette p, String text) {
    return SoftCard(
      radius: AppRadius.pill,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      onTap: () => _send(text),
      child: Row(
        children: [
          Icon(Icons.chat_bubble_outline_rounded, size: 16, color: p.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: TextStyle(fontSize: 13.5, color: p.textPrimary.withValues(alpha: 0.9))),
          ),
          Icon(Icons.chevron_right_rounded, size: 18, color: p.textSecondary.withValues(alpha: 0.6)),
        ],
      ),
    );
  }

  Widget _bubble(_Msg m) {
    final p = TimeThemeScope.paletteOf(context);
    final isUser = m.role == 'user';
    final bubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 7),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.74),
      decoration: BoxDecoration(
        color: isUser ? null : p.bubbleAi,
        gradient: isUser
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: p.isDark
                    ? const [Color(0x66B0A4F5), Color(0x4DB0A4F5)]
                    : const [Color(0xFFDCEBFF), Color(0xFFEEDCFF)],
              )
            : null,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isUser ? AppRadius.card : 10),
          topRight: Radius.circular(isUser ? 10 : AppRadius.card),
          bottomLeft: const Radius.circular(AppRadius.card),
          bottomRight: const Radius.circular(AppRadius.card),
        ),
        border: Border.all(color: p.border),
        boxShadow: p.softShadow(blur: 22, dy: 10, alpha: 0.16),
      ),
      child: Text(
        m.text,
        style: TextStyle(
          fontSize: 14.5,
          height: 1.75,
          color: isUser ? (p.isDark ? p.textPrimary : const Color(0xFF48566F)) : p.textPrimary,
        ),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (!isUser) ...[
          const StickerAvatar(size: 36, emoji: '🌙', colors: [Color(0xFFE6DDFF), Color(0xFFD5E9FF)]),
          const SizedBox(width: 10),
        ],
        Flexible(child: bubble),
        if (isUser) ...[
          const SizedBox(width: 10),
          const StickerAvatar(size: 36, emoji: '🍑', colors: [Color(0xFFFFE6EF), Color(0xFFFFF0DA)]),
        ],
      ],
    );
  }

  Widget _composer(TripPalette p) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF2B2750).withValues(alpha: 0.86) : Colors.white.withValues(alpha: 0.7),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              minLines: 1,
              maxLines: 4,
              style: TextStyle(fontSize: 14, color: p.textPrimary),
              decoration: const InputDecoration(
                hintText: '想问什么？例如：两天怎么玩？',
              ),
              onSubmitted: (_) => _send(),
            ),
          ),
          const SizedBox(width: 10),
          Breathe(
            scale: 1.06,
            period: const Duration(milliseconds: 3200),
            child: GestureDetector(
              onTap: _busy ? null : () => _send(),
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: p.isDark
                        ? const [Color(0xFFB0A4F5), Color(0xFF8E7FE0)]
                        : const [Color(0xFFB7D5F8), Color(0xFFD3C4F7)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: p.accent.withValues(alpha: 0.5),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(Icons.arrow_upward_rounded,
                    size: 22, color: p.isDark ? const Color(0xFF2A2552) : Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// AI 正在输入：三个缓慢呼吸的小圆点。
class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return Row(
      children: [
        const StickerAvatar(size: 36, emoji: '🌙', colors: [Color(0xFFE6DDFF), Color(0xFFD5E9FF)]),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: p.bubbleAi,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: p.border),
          ),
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.accent.withValues(
                        alpha: 0.35 +
                            0.55 *
                                (0.5 +
                                    0.5 *
                                        math.sin((_ctrl.value * 2 * math.pi) - i * 0.9)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Msg {
  final String role;
  final String text;
  _Msg({required this.role, required this.text});
}