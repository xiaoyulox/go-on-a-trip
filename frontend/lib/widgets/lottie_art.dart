// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

/// 手绘风 Lottie 素材的统一入口。
///
/// 四个素材都是矢量重画的透明底动画（30fps / 3s 循环）：
/// - `star`  涂鸦星星，呼吸 + 微光闪烁
/// - `moon`  满月，缓慢漂浮 + 光晕呼吸
/// - `cloud` 笑脸云朵，缓慢漂移 + 星星眨眼
/// - `cabin` 红顶小屋，窗户暖光呼吸
class LottieArt extends StatelessWidget {
  /// 素材名：star / moon / cloud / cabin。
  final String name;
  final double size;
  final bool repeat;

  const LottieArt(this.name, {super.key, this.size = 100, this.repeat = true});

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      'assets/lottie/$name.json',
      width: size,
      height: size,
      fit: BoxFit.contain,
      repeat: repeat,
      // 动画本身很慢（3s 一循环），这里不再额外降速。
    );
  }
}