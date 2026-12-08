// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/attraction.dart';
import '../models/weather.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/illustrations.dart';
import '../widgets/sky_background.dart';
import '../widgets/snow_overlay.dart';
import '../widgets/soft_widgets.dart';
import '../widgets/weather_card.dart';
import 'ai_chat_page.dart';
import 'checkin_page.dart';
import 'profile_page.dart';
import 'reviews_page.dart';
import 'route_page.dart';

/// Jilin City geographic center.
const LatLng jilinCenter = LatLng(43.84, 126.54);

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();
  final ApiService _api = ApiService();

  List<Attraction> _spots = kFallbackSpots;
  LatLng? _userLocation;
  bool _locating = false;
  String _locError = '';

  NowWeather? _weather;
  String? _weatherError;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
    _determinePosition();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    try {
      final w = await _api.fetchWeather(jilinCenter.latitude, jilinCenter.longitude);
      if (mounted) setState(() => _weather = w);
    } catch (e) {
      if (mounted) setState(() => _weatherError = '$e');
    }
  }

  Future<void> _loadPlaces() async {
    try {
      final places = await _api.fetchPlaces();
      if (mounted && places.isNotEmpty) {
        setState(() => _spots = places);
      }
    } catch (_) {
      // Keep fallback spots already in memory.
    }
  }

  /// geolocator permission flow: check service -> permission -> position.
  Future<void> _determinePosition() async {
    setState(() {
      _locating = true;
      _locError = '';
    });
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _locError = '定位服务未开启';
        _locating = false;
      });
      return;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _locError = '定位权限被拒绝';
          _locating = false;
        });
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _locError = '定位权限被永久拒绝，请在设置中开启';
        _locating = false;
      });
      return;
    }
    try {
      final pos = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _userLocation = LatLng(pos.latitude, pos.longitude);
          _locating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _locError = '定位失败: $e';
          _locating = false;
        });
      }
    }
  }

  void _openPlaceDetail(Attraction spot) {
    final p = TimeThemeScope.paletteOf(context);
    showModalBottomSheet(
      context: context,
      showDragHandle: false,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: p.isDark ? const Color(0xFF322D5C) : const Color(0xFFFFFDFB),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
          boxShadow: [
            BoxShadow(
              color: (p.isDark ? const Color(0xFF0F0D22) : p.shadow).withValues(alpha: 0.35),
              blurRadius: 40,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 22,
            right: 22,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 26,
            top: 14,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: p.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      spot.name,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                  SoftTag('${spot.recommendation.toStringAsFixed(1)} 分',
                      icon: Icons.favorite_rounded, color: const Color(0xFFF3A78C)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  SoftTag(spot.category.label,
                      icon: spot.category.icon, color: spot.category.color),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      spot.landmark.isEmpty ? '吉林市 · 打卡地标' : '打卡地标 · ${spot.landmark}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12.5, color: p.textSecondary, letterSpacing: 0.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Floaty(distance: 4, child: CabinScene(height: 130)),
              const SizedBox(height: 18),
              Text(spot.intro,
                  style: TextStyle(fontSize: 14.5, height: 1.85, color: p.textPrimary.withValues(alpha: 0.9))),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.rate_review_rounded, size: 18),
                      label: const Text('攻略评价'),
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ReviewsPage(place: spot)),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.camera_alt_rounded, size: 18),
                      label: const Text('地标打卡'),
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => CheckinPage(spot: spot)),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: p.accentSoft,
                      foregroundColor: p.isDark ? p.textPrimary : const Color(0xFF4A556F)),
                  icon: const Icon(Icons.smart_toy_rounded, size: 18),
                  label: const Text('问问 AI 导游'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AiChatPage(
                            prefill: '给我详细介绍一下${spot.name}，包括游玩建议和交通方式'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = TimeThemeScope.paletteOf(context);
    return SkyScaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('吉林市文旅'),
            const SizedBox(height: 2),
            Text(
              '${p.phase.label} · 慢慢走，慢慢看',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w400,
                color: p.textSecondary,
              ),
            ),
          ],
        ),
        toolbarHeight: 66,
        actions: [
          const PhaseChip(),
          const SizedBox(width: 16),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 108),
              child: FadeInUp(
                duration: AppMotion.slow,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.sheet),
                    boxShadow: p.softShadow(blur: 34, dy: 16, alpha: 0.3),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sheet),
                    child: Stack(
                      children: [
                        FlutterMap(
                          mapController: _mapController,
                          options: const MapOptions(
                            initialCenter: jilinCenter,
                            initialZoom: 10,
                            minZoom: 4,
                            maxZoom: 16,
                          ),
                          children: [
                            TileLayer(
                              // tile.openstreetmap.org is blocked in some networks; the
                              // official German mirror is reachable and stays WGS-84 aligned.
                              // 叠加淡色滤镜把写实地图压成柔和马卡龙色调。
                              urlTemplate: 'https://tile.openstreetmap.de/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.jilin.trip',
                              tileBuilder: (context, tileWidget, tile) => ColorFiltered(
                                colorFilter: ColorFilter.matrix(mapColorMatrix(p)),
                                child: tileWidget,
                              ),
                            ),
                            MarkerLayer(
                              markers: [
                                for (final s in _spots) _marker(s, p),
                                if (_userLocation != null) _userMarker(p),
                              ],
                            ),
                          ],
                        ),
                        // 让地图和插画风统一：整体压一层淡色雾面
                        IgnorePointer(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: p.isDark
                                    ? [
                                        const Color(0xFF211E42).withValues(alpha: 0.5),
                                        const Color(0xFF211E42).withValues(alpha: 0.24),
                                        const Color(0xFF211E42).withValues(alpha: 0.5),
                                      ]
                                    : p.phase == TimePhase.dusk
                                        ? [
                                            const Color(0xFFFFC9A6).withValues(alpha: 0.32),
                                            const Color(0xFFFFD3D8).withValues(alpha: 0.14),
                                            const Color(0xFFE6C9F0).withValues(alpha: 0.3),
                                          ]
                                        : [
                                            Colors.white.withValues(alpha: 0.22),
                                            Colors.white.withValues(alpha: 0.0),
                                            Colors.white.withValues(alpha: 0.26),
                                          ],
                              ),
                            ),
                          ),
                        ),
                        if (_weather == null || _weather!.isSnowy)
                          const SnowOverlay(count: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // 天气卡片（右上）
          Positioned(
            top: 12,
            right: 26,
            child: FadeInUp(
              delay: const Duration(milliseconds: 120),
              child: WeatherCard(weather: _weather, error: _weatherError),
            ),
          ),
          // 定位状态（左上）
          Positioned(
            top: 12,
            left: 26,
            child: FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: _buildStatusChip(p),
            ),
          ),
          // 回到吉林市（地图右下角圆钮）
          Positioned(
            right: 30,
            bottom: 122,
            child: _roundButton(
              p,
              icon: Icons.center_focus_strong_rounded,
              onTap: () => _mapController.move(jilinCenter, 10),
            ),
          ),
          // 底部导航卡片
          Positioned(
            left: 16,
            right: 16,
            bottom: 18,
            child: FadeInUp(
              delay: const Duration(milliseconds: 260),
              offset: 24,
              child: _buildNavBar(p),
            ),
          ),
        ],
      ),
    );
  }

  /// 用分类图标 + 分类色区分不同性质的景点。
  /// OSM 写实地图柔和下来的颜色矩阵见 [mapColorMatrix]。
  Marker _marker(Attraction s, TripPalette p) {
    final c = s.category;
    return Marker(
      point: LatLng(s.lat, s.lng),
      width: 46,
      height: 46,
      child: GestureDetector(
        onTap: () => _openPlaceDetail(s),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: p.isDark
                  ? [c.color.withValues(alpha: 0.95), c.color.withValues(alpha: 0.7)]
                  : [Colors.white, c.color.withValues(alpha: 0.34)],
            ),
            border: Border.all(color: c.color.withValues(alpha: 0.72), width: 1.6),
            boxShadow: [
              BoxShadow(
                color: c.color.withValues(alpha: 0.34),
                blurRadius: 14,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(c.icon, size: 17, color: p.isDark ? Colors.white : c.color),
        ),
      ),
    );
  }

  Marker _userMarker(TripPalette p) {
    return Marker(
      point: _userLocation!,
      width: 46,
      height: 46,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: p.accent.withValues(alpha: 0.22),
          border: Border.all(color: p.accent.withValues(alpha: 0.5), width: 1.4),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: p.accent,
            boxShadow: [
              BoxShadow(color: p.accent.withValues(alpha: 0.55), blurRadius: 12, spreadRadius: 2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roundButton(TripPalette p, {required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: p.isDark ? Colors.white.withValues(alpha: 0.14) : Colors.white.withValues(alpha: 0.9),
          border: Border.all(color: p.border),
          boxShadow: p.softShadow(blur: 20, dy: 8, alpha: 0.24),
        ),
        child: Icon(icon, size: 20, color: p.textPrimary.withValues(alpha: 0.75)),
      ),
    );
  }

  Widget _buildStatusChip(TripPalette p) {
    String text;
    IconData icon;
    Color color;
    if (_locating) {
      text = '正在定位…';
      icon = Icons.my_location_rounded;
      color = p.accent;
    } else if (_userLocation != null) {
      text = '已定位到你';
      icon = Icons.place_rounded;
      color = const Color(0xFF8BC7A8);
    } else if (_locError.isNotEmpty) {
      text = _locError;
      icon = Icons.info_outline_rounded;
      color = const Color(0xFFEFA98F);
    } else {
      text = '等待定位';
      icon = Icons.location_off_rounded;
      color = p.textSecondary;
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 190),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: p.isDark
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.82),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: p.border),
          boxShadow: p.softShadow(blur: 20, dy: 8, alpha: 0.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: p.textPrimary.withValues(alpha: 0.85)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavBar(TripPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF322D5C).withValues(alpha: 0.92) : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        border: Border.all(color: p.border),
        boxShadow: p.softShadow(blur: 32, dy: 14, alpha: 0.24),
      ),
      child: Row(
        children: [
          _navItem(p, Icons.route_rounded, '路线', const Color(0xFF9BB8F0), () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const RoutePage()));
          }),
          _navItem(p, Icons.my_location_rounded, '定位', const Color(0xFF9AD3C0),
              _locating ? null : _determinePosition),
          _navItem(p, Icons.smart_toy_rounded, 'AI 导游', const Color(0xFFC5B3EF), () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AiChatPage()));
          }),
          _navItem(p, Icons.photo_library_rounded, '照片墙', const Color(0xFFF0B3B8), () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
          }),
        ],
      ),
    );
  }

  Widget _navItem(TripPalette p, IconData icon, String label, Color tint, VoidCallback? onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tint.withValues(alpha: p.isDark ? 0.28 : 0.34),
                ),
                child: Icon(icon, size: 19, color: p.isDark ? p.textPrimary : tint.withValues(alpha: 1)),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  letterSpacing: 0.5,
                  color: p.textPrimary.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}