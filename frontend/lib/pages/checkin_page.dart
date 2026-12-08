// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/attraction.dart';
import '../models/checkin.dart';
import '../services/api_service.dart';
import '../services/user_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/lottie_art.dart';
import '../widgets/mood_dial.dart';
import '../widgets/sky_background.dart';
import '../widgets/soft_widgets.dart';
import 'poster_page.dart';

/// 打卡范围：距地标 500 米以内才能打卡。
const double kCheckinRadius = 500;

/// 打卡页：地图放大到景点标志性建筑，到达后可拍照打卡。
class CheckinPage extends StatefulWidget {
  const CheckinPage({super.key, required this.spot});

  final Attraction spot;

  @override
  State<CheckinPage> createState() => _CheckinPageState();
}

class _CheckinPageState extends State<CheckinPage> {
  final ApiService _api = ApiService();
  final MapController _mapController = MapController();

  LatLng? _userLocation;
  double? _distance;
  bool _locating = true;
  String _locError = '';

  List<Checkin> _checkins = const [];
  bool _loadingList = true;
  bool _uploading = false;
  bool _picking = false;

  LatLng get _landmark => LatLng(
        widget.spot.landmarkLat == 0 ? widget.spot.lat : widget.spot.landmarkLat,
        widget.spot.landmarkLng == 0 ? widget.spot.lng : widget.spot.landmarkLng,
      );

  bool get _inRange => _distance != null && _distance! <= kCheckinRadius;

  @override
  void initState() {
    super.initState();
    _locate();
    _loadCheckins();
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _locError = '';
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('定位服务未开启');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('定位权限被拒绝');
      }
      final pos = await Geolocator.getCurrentPosition();
      final loc = LatLng(pos.latitude, pos.longitude);
      final dist = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        _landmark.latitude,
        _landmark.longitude,
      );
      if (!mounted) return;
      setState(() {
        _userLocation = loc;
        _distance = dist;
        _locating = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _locError = '$e'.replaceFirst('Exception: ', '');
        _locating = false;
      });
    }
  }

  Future<void> _loadCheckins() async {
    setState(() => _loadingList = true);
    try {
      final list = await _api.fetchPlaceCheckins(widget.spot.id);
      if (!mounted) return;
      setState(() {
        _checkins = list;
        _loadingList = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingList = false);
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /// 选照片 -> 填备注 -> 上传。
  Future<void> _startCheckin({required bool demo}) async {
    // Web 端「拍照」和「相册」都是同一个文件选择器，直接打开可以少一次异步跳转，
    // 避免部分浏览器因为丢失用户手势而阻塞文件选择框。
    ImageSource? source;
    if (!kIsWeb) {
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('拍照'),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('从相册选择'),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
      if (source == null) return;
    }

    setState(() => _picking = true);
    XFile? picked;
    try {
      picked = await ImagePicker()
          .pickImage(
            source: source ?? ImageSource.gallery,
            maxWidth: 1600,
            imageQuality: 85,
          )
          // 浏览器里取消或被拦截时，插件可能一直不返回，这里兜底超时。
          .timeout(const Duration(seconds: 60));
    } on TimeoutException {
      _toast('选择照片超时（可能被浏览器拦截），请重试');
      return;
    } catch (e) {
      _toast('打开相机/相册失败: $e');
      return;
    } finally {
      if (mounted) setState(() => _picking = false);
      debugPrint('[checkin] photo pick done, picked=${picked != null}');
    }
    if (picked == null) {
      _toast('未选择照片');
      return;
    }
    final XFile file = picked;

    Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (e) {
      _toast('读取照片失败: $e');
      return;
    }
    if (bytes.isEmpty) {
      _toast('照片内容为空，请重新选择');
      return;
    }

    final note = await _askNote(bytes);
    if (note == null) return;

    setState(() => _uploading = true);
    try {
      if (!mounted) return;
      final nickname = await UserProfile.ensureNickname(context);
      if (!mounted) return;
      debugPrint('[checkin] uploading photo (${bytes.lengthInBytes} bytes) as $nickname');
      final created = await _api.createCheckin(
        placeId: widget.spot.id,
        userName: nickname,
        photoBytes: bytes,
        fileName: file.name.isEmpty ? 'photo.jpg' : file.name,
        note: note,
        lat: _userLocation?.latitude ?? 0,
        lng: _userLocation?.longitude ?? 0,
        demo: demo,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('打卡成功，照片已上传到你的照片墙')),
      );
      await _loadCheckins();
      if (!mounted) return;
      final goPoster = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('打卡成功'),
          content: const Text('要用这张照片生成一张 AI 旅行海报吗？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('稍后'),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const Text('生成海报'),
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );
      if (goPoster == true && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PosterPage(checkin: created)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('打卡失败: $e')));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  /// 照片预览 + 情绪表盘 + 写一句打卡备注。返回 null 表示取消。
  Future<String?> _askNote(Uint8List bytes) {
    final controller = TextEditingController();
    double mood = 0.7;
    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final palette = TimeThemeScope.paletteOf(ctx);
          return AlertDialog(
            title: const Text('记录这一刻'),
            // AlertDialog 内部用 IntrinsicWidth 计算宽度，内容里若有
            // width: double.infinity 的图片，intrinsic 宽度会变成无穷大并触发
            // "input.isFinite is not true" 断言导致弹窗渲染失败，所以这里给固定宽度。
            content: SizedBox(
              width: 300,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.small),
                      child: Image.memory(
                        bytes,
                        height: 140,
                        errorBuilder: (_, _, _) => Container(
                          height: 140,
                          color: const Color(0xFFEFF1F7),
                          alignment: Alignment.center,
                          child: const Icon(Icons.broken_image_rounded,
                              color: Color(0xFFB9C0D4)),
                        ),
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '此刻的心情',
                      style: TextStyle(
                        fontSize: 12.5,
                        letterSpacing: 1,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    MoodDial(
                      value: mood,
                      width: 290,
                      height: 150,
                      onChanged: (v) => setDialogState(() => mood = v),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('一点点',
                              style: TextStyle(
                                  fontSize: 10.5, color: palette.textSecondary)),
                          Text('非常多',
                              style: TextStyle(
                                  fontSize: 10.5, color: palette.textSecondary)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller,
                      maxLength: 100,
                      decoration: const InputDecoration(
                        hintText: '例如：终于到这里了！',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: () {
                  final text = controller.text.trim();
                  final emoji = MoodDial.emojiOf(mood);
                  Navigator.pop(ctx, text.isEmpty ? emoji : '$emoji $text');
                },
                child: const Text('发布打卡'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return SkyScaffold(
      decorationOpacity: 0.6,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${widget.spot.name} · 打卡'),
            const SizedBox(height: 2),
            Text(
              '走到地标旁，留下一张照片吧',
              style: TextStyle(fontSize: 11, letterSpacing: 1.1, color: p.textSecondary),
            ),
          ],
        ),
        toolbarHeight: 64,
        actions: [
          IconButton(
            tooltip: '重新定位',
            icon: const Icon(Icons.my_location_rounded),
            onPressed: _locating ? null : _locate,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: FadeInUp(
              child: Container(
                height: 260,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.sheet),
                  boxShadow: p.softShadow(blur: 30, dy: 14, alpha: 0.26),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sheet),
                  child: _buildMap(p),
                ),
              ),
            ),
          ),
          _buildStatusPanel(p),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 8),
            child: SoftSectionTitle('这里大家的打卡 · ${_checkins.length}'),
          ),
          _buildPhotoGrid(p),
        ],
      ),
    );
  }

  Widget _buildMap(TripPalette p) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _landmark,
            initialZoom: 16,
            minZoom: 4,
            maxZoom: 18,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.de/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.jilin.trip',
              tileBuilder: (context, tileWidget, tile) => ColorFiltered(
                colorFilter: ColorFilter.matrix(mapColorMatrix(p)),
                child: tileWidget,
              ),
            ),
            // 注意：flutter_map 8.3.2 的 CircleLayer（useRadiusInMeter）在 zoom 16
            // 会触发 "Infinite loop going beyond 30 for world width" 断言并每帧抛异常，
            // 导致页面卡死，因此这里不再绘制 500 米圆圈，改为在状态栏用文字提示距离。
            MarkerLayer(
              markers: [
                // 标志性建筑
                Marker(
                  point: _landmark,
                  width: 170,
                  height: 74,
                  alignment: Alignment.topCenter,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          boxShadow: [
                            BoxShadow(
                              color: p.accent.withValues(alpha: 0.4),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          widget.spot.landmark.isEmpty
                              ? widget.spot.name
                              : widget.spot.landmark,
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF5A6480)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: p.accent.withValues(alpha: 0.6), width: 1.6),
                          boxShadow: [
                            BoxShadow(
                                color: p.accent.withValues(alpha: 0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4)),
                          ],
                        ),
                        child: const Icon(Icons.account_balance_rounded,
                            size: 16, color: Color(0xFFE2A08C)),
                      ),
                    ],
                  ),
                ),
                // 我的位置
                if (_userLocation != null)
                  Marker(
                    point: _userLocation!,
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.accent.withValues(alpha: 0.25),
                        border: Border.all(color: p.accent.withValues(alpha: 0.55)),
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: p.accent),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        // 雾面柔化，统一插画色调
        IgnorePointer(
          child: Container(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ],
    );
  }

  Widget _buildStatusPanel(TripPalette p) {
    final landmarkName = widget.spot.landmark.isEmpty
        ? widget.spot.name
        : widget.spot.landmark;

    String statusText;
    Color statusColor;
    IconData statusIcon;
    if (_locating) {
      statusText = '正在定位…';
      statusColor = p.accent;
      statusIcon = Icons.gps_fixed_rounded;
    } else if (_distance != null) {
      if (_inRange) {
        statusText = '已到达 $landmarkName，可以打卡啦（${_distance!.round()} 米）';
        statusColor = const Color(0xFF7FBF9B);
        statusIcon = Icons.check_circle_rounded;
      } else {
        statusText = '距离 $landmarkName 还有 ${_distance!.round()} 米，慢慢走过去吧';
        statusColor = const Color(0xFFE9A183);
        statusIcon = Icons.directions_walk_rounded;
      }
    } else {
      statusText = _locError.isEmpty ? '未获取到定位' : '定位失败：$_locError';
      statusColor = const Color(0xFFE29A9A);
      statusIcon = Icons.location_off_rounded;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: FadeInUp(
        delay: const Duration(milliseconds: 120),
        child: SoftCard(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusColor.withValues(alpha: p.isDark ? 0.3 : 0.16),
                    ),
                    child: Icon(statusIcon, color: statusColor, size: 17),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.6,
                          color: p.textPrimary.withValues(alpha: 0.88),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: FilledButton.icon(
                      icon: (_uploading || _picking)
                          ? const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.camera_alt_rounded, size: 18),
                      label: Text(
                        _uploading
                            ? '上传中…'
                            : (_picking ? '打开相册…' : '拍照打卡'),
                      ),
                      onPressed: (_uploading || _picking || !_inRange)
                          ? null
                          : () => _startCheckin(demo: false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // 本机不在吉林也可体验流程（上线前删除）。
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      onPressed: (_uploading || _picking)
                          ? null
                          : () => _startCheckin(demo: true),
                      child: const Text('演示打卡'),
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

  Widget _buildPhotoGrid(TripPalette p) {
    if (_loadingList) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 30),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_checkins.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          children: [
            Opacity(opacity: 0.95, child: const LottieArt('cabin', size: 200)),
            const SizedBox(height: 14),
            Text('还没有人在这里打卡，来做第一个吧',
                style: TextStyle(fontSize: 13, color: p.textSecondary)),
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
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (ctx, i) => FadeInUp(
        delay: Duration(milliseconds: 60 * i.clamp(0, 6)),
        child: _CheckinTile(checkin: _checkins[i]),
      ),
    );
  }
}

/// 单张打卡卡片：照片 + 昵称 + 备注 + 时间，大圆角 + 软阴影。
class _CheckinTile extends StatelessWidget {
  const _CheckinTile({required this.checkin});

  final Checkin checkin;

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return Container(
      decoration: BoxDecoration(
        color: p.surfaceSolid,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: p.border),
        boxShadow: p.softShadow(blur: 22, dy: 10, alpha: 0.18),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Image.network(
                ApiService.mediaUrl(checkin.photoUrl),
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: p.surfaceAlt,
                  child: Icon(Icons.broken_image_rounded,
                      color: p.textSecondary.withValues(alpha: 0.6)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          checkin.userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      if (checkin.demo) const SoftTag('演示'),
                    ],
                  ),
                  if (checkin.note.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        checkin.note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: p.textPrimary.withValues(alpha: 0.8)),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      checkin.createdAt,
                      style: TextStyle(
                          fontSize: 10, color: p.textSecondary.withValues(alpha: 0.85)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}