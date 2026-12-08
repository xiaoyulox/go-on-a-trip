// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'package:material_ui/material_ui.dart';

import '../models/attraction.dart';
import '../models/review.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/lottie_art.dart';
import '../widgets/sky_background.dart';
import '../widgets/soft_widgets.dart';

/// Guide & rating list for one attraction, with a write-review sheet.
class ReviewsPage extends StatefulWidget {
  final Attraction place;
  const ReviewsPage({super.key, required this.place});

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  final ApiService _api = ApiService();
  ReviewSummary? _summary;
  bool _loading = true;
  String? _error;

  static const List<List<Color>> _avatarColors = [
    [Color(0xFFFFE6EF), Color(0xFFFFF0DA)],
    [Color(0xFFDDE9FF), Color(0xFFE9E2FF)],
    [Color(0xFFDDF3EA), Color(0xFFE3F1FF)],
    [Color(0xFFFFEADC), Color(0xFFF7DFF0)],
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final s = await _api.fetchReviews(widget.place.id);
      if (mounted) setState(() => _summary = s);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openWriteSheet() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WriteReviewSheet(placeId: widget.place.id),
    );
    if (ok == true) _load();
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
            Text('${widget.place.name} · 攻略'),
            const SizedBox(height: 2),
            Text('看看大家怎么说',
                style: TextStyle(fontSize: 11, letterSpacing: 1.1, color: p.textSecondary)),
          ],
        ),
        toolbarHeight: 64,
      ),
      floatingActionButton: GestureDetector(
        onTap: _openWriteSheet,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: p.isDark
                  ? const [Color(0xFFB0A4F5), Color(0xFF8E7FE0)]
                  : const [Color(0xFFB7D5F8), Color(0xFFD3C4F7)],
            ),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            boxShadow: [
              BoxShadow(
                color: p.accent.withValues(alpha: 0.5),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.edit_rounded,
                  size: 17, color: p.isDark ? const Color(0xFF241F45) : Colors.white),
              const SizedBox(width: 8),
              Text(
                '写评价',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.6,
                  color: p.isDark ? const Color(0xFF241F45) : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
      body: _buildBody(p),
    );
  }

  Widget _buildBody(TripPalette p) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('加载失败：$_error', style: TextStyle(color: p.textSecondary)),
            const SizedBox(height: 14),
            FilledButton(onPressed: _load, child: const Text('重试')),
          ],
        ),
      );
    }
    final s = _summary!;
    if (s.reviews.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LottieArt('cabin', size: 210),
            const SizedBox(height: 16),
            Text('还没有评价，来写第一条攻略吧',
                style: TextStyle(fontSize: 13, color: p.textSecondary)),
          ],
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        FadeInUp(child: _summaryHeader(p, s)),
        const SizedBox(height: 16),
        for (var i = 0; i < s.reviews.length; i++)
          FadeInUp(
            delay: Duration(milliseconds: 70 * i.clamp(0, 6)),
            child: _reviewTile(p, s.reviews[i], i),
          ),
      ],
    );
  }

  Widget _summaryHeader(TripPalette p, ReviewSummary s) => SoftCard(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
        child: Row(
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: p.isDark
                      ? const [Color(0x59B0A4F5), Color(0x336E62C8)]
                      : const [Color(0xFFFFE9F2), Color(0xFFDCEBFF)],
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                s.average.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: p.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 18),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _stars(p, s.average.round(), 18),
                const SizedBox(height: 6),
                Text('${s.count} 条评价 · 来自旅途中的朋友',
                    style: TextStyle(fontSize: 12, color: p.textSecondary)),
              ],
            ),
          ],
        ),
      );

  Widget _reviewTile(TripPalette p, Review r, int index) {
    final colors = _avatarColors[index % _avatarColors.length];
    return SoftCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StickerAvatar(
                size: 40,
                emoji: r.userName.isEmpty ? '🌸' : r.userName.substring(0, 1),
                colors: colors,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.userName,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: p.textPrimary,
                      ),
                    ),
                    Text(r.createdAt,
                        style: TextStyle(fontSize: 11, color: p.textSecondary)),
                  ],
                ),
              ),
              _stars(p, r.rating, 14),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            r.content,
            style: TextStyle(
                fontSize: 13.5, height: 1.85, color: p.textPrimary.withValues(alpha: 0.9)),
          ),
        ],
      ),
    );
  }

  Widget _stars(TripPalette p, int n, double size) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++)
            Padding(
              padding: const EdgeInsets.only(right: 2),
              child: Icon(
                i < n ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: size,
                color: i < n
                    ? const Color(0xFFF3A78C)
                    : p.textSecondary.withValues(alpha: 0.4),
              ),
            ),
        ],
      );
}

/// Bottom sheet form to submit a review.
class _WriteReviewSheet extends StatefulWidget {
  final int placeId;
  const _WriteReviewSheet({required this.placeId});

  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  final ApiService _api = ApiService();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _contentCtrl = TextEditingController();
  int _rating = 5;
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final content = _contentCtrl.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请写点内容再提交')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await _api.createReview(
        placeId: widget.placeId,
        userName: _nameCtrl.text.trim().isEmpty ? '匿名游客' : _nameCtrl.text.trim(),
        rating: _rating,
        content: content,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('提交失败：$e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return Container(
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF322D5C) : const Color(0xFFFFFDFB),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        boxShadow: [
          BoxShadow(
            color: (p.isDark ? const Color(0xFF0F0D22) : p.shadow).withValues(alpha: 0.3),
            blurRadius: 36,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 22,
          right: 22,
          top: 14,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: p.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            Text('写攻略评价',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1,
                  color: p.textPrimary,
                )),
            const SizedBox(height: 14),
            Row(
              children: [
                Text('喜欢程度', style: TextStyle(fontSize: 13, color: p.textSecondary)),
                const SizedBox(width: 10),
                for (var i = 1; i <= 5; i++)
                  GestureDetector(
                    onTap: () => setState(() => _rating = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Icon(
                        i <= _rating ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        size: 22,
                        color: i <= _rating
                            ? const Color(0xFFF3A78C)
                            : p.textSecondary.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(hintText: '昵称（可留空）'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentCtrl,
              minLines: 3,
              maxLines: 6,
              maxLength: 1000,
              decoration: const InputDecoration(
                hintText: '例如：什么时候去最好、怎么去、有什么要注意的…',
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('发布评价'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}