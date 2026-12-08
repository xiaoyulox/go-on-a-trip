// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'package:material_ui/material_ui.dart';

import '../models/checkin.dart';
import '../services/api_service.dart';
import '../services/user_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/illustrations.dart';
import '../widgets/sky_background.dart';
import '../widgets/soft_widgets.dart';
import 'poster_page.dart';

/// 个人主页：昵称 + 照片墙（自己拍的打卡照片，其他人也能看到）。
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ApiService _api = ApiService();

  String _nickname = '';
  List<Checkin> _checkins = const [];
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final name = await UserProfile.getNickname();
      final list = name.isEmpty
          ? <Checkin>[]
          : await _api.fetchUserCheckins(name);
      if (!mounted) return;
      setState(() {
        _nickname = name;
        _checkins = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _editNickname() async {
    final controller = TextEditingController(text: _nickname);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('给自己起个名字'),
        content: SizedBox(
          width: 280,
          child: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 20,
            decoration: const InputDecoration(hintText: '例如：小吉的旅伴'),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            onPressed: () {
              final v = controller.text.trim();
              Navigator.pop(ctx, v.isEmpty ? null : v);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (name == null) return;
    await UserProfile.setNickname(name);
    await _load();
  }

  void _previewPhoto(Checkin ck) {
    final p = TimeThemeScope.paletteOf(context);
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          child: Container(
            color: p.isDark ? const Color(0xFF322D5C) : const Color(0xFFFFFDFB),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.network(
                    ApiService.mediaUrl(ck.photoUrl),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: p.surfaceAlt,
                      child: Icon(Icons.broken_image_rounded,
                          color: p.textSecondary.withValues(alpha: 0.6)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${ck.placeName} · ${ck.landmark}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.6,
                          color: p.textPrimary,
                        ),
                      ),
                      if (ck.note.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(ck.note,
                            style: TextStyle(
                                fontSize: 13.5,
                                height: 1.7,
                                color: p.textPrimary.withValues(alpha: 0.88))),
                      ],
                      const SizedBox(height: 8),
                      Text(ck.createdAt,
                          style: TextStyle(fontSize: 11.5, color: p.textSecondary)),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                          label: const Text('生成 AI 海报'),
                          onPressed: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => PosterPage(checkin: ck)),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    final visited = _checkins.map((c) => c.placeId).toSet().length;
    return SkyScaffold(
      decorationOpacity: 0.6,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('我的'),
            const SizedBox(height: 2),
            Text('把走过的路都收进照片里',
                style: TextStyle(fontSize: 11, letterSpacing: 1.1, color: p.textSecondary)),
          ],
        ),
        toolbarHeight: 64,
        actions: [
          IconButton(
            tooltip: '修改昵称',
            icon: const Icon(Icons.edit_rounded),
            onPressed: _editNickname,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            _buildHeader(p, visited),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
              child: SoftSectionTitle(
                '我的照片墙',
                trailing: Text('${_checkins.length} 张',
                    style: TextStyle(fontSize: 12, color: p.textSecondary)),
              ),
            ),
            _buildBody(p),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(TripPalette p, int visited) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: FadeInUp(
        child: SoftCard(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
          child: Column(
            children: [
              Row(
                children: [
                  StickerAvatar(
                    size: 66,
                    emoji: _nickname.isEmpty ? '🌷' : _nickname.substring(0, 1),
                    colors: const [Color(0xFFFFE6EF), Color(0xFFDCEBFF)],
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _nickname.isEmpty ? '还没有昵称' : _nickname,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.8,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '打卡 $visited 个景点 · ${_checkins.length} 张照片',
                          style: TextStyle(fontSize: 12.5, color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(child: _stat(p, '$visited', '去过的景点', const Color(0xFFA9C7F0))),
                  const SizedBox(width: 12),
                  Expanded(child: _stat(p, '${_checkins.length}', '留下的照片', const Color(0xFFF0B3B8))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(TripPalette p, String value, String label, Color tint) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: p.isDark ? 0.22 : 0.2),
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: p.textPrimary,
              )),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11.5, color: p.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildBody(TripPalette p) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text('加载失败：$_error', style: TextStyle(color: p.textSecondary)),
        ),
      );
    }
    if (_checkins.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 40),
        child: Column(
          children: [
            const TravelerScene(height: 150),
            const SizedBox(height: 16),
            Text(
              '照片墙还是空的\n去景点地标拍照打卡，照片会出现在这里',
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textSecondary, height: 1.8, fontSize: 12.5),
            ),
          ],
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _checkins.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (ctx, i) {
        final ck = _checkins[i];
        return FadeInUp(
          delay: Duration(milliseconds: 50 * i.clamp(0, 8)),
          child: GestureDetector(
            onTap: () => _previewPhoto(ck),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.small),
                boxShadow: p.softShadow(blur: 18, dy: 8, alpha: 0.16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.small),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      ApiService.mediaUrl(ck.photoUrl),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: p.surfaceAlt,
                        child: Icon(Icons.broken_image_rounded,
                            color: p.textSecondary.withValues(alpha: 0.6)),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.45),
                            ],
                          ),
                        ),
                        child: Text(
                          ck.placeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 10, letterSpacing: 0.4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}