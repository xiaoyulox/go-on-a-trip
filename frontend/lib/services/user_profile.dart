// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 本地昵称：首次使用时由用户输入并保存在 SharedPreferences，
/// 评价 / 打卡 / 照片墙都以这个昵称作为身份标识。
class UserProfile {
  static const String _key = 'local_nickname';

  /// 读取本地昵称，未设置时返回空字符串。
  static Future<String> getNickname() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key) ?? '';
  }

  /// 保存本地昵称。
  static Future<void> setNickname(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, name.trim());
  }

  /// 确保有昵称：没有时弹出输入框（不可取消），返回最终昵称。
  static Future<String> ensureNickname(BuildContext context) async {
    final existing = await getNickname();
    if (existing.isNotEmpty) return existing;
    if (!context.mounted) return '';

    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('给自己起个昵称'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('昵称会显示在你的评价和打卡照片上。',
                style: TextStyle(fontSize: 13, color: Colors.black54)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              maxLength: 20,
              decoration: const InputDecoration(
                hintText: '例如：雾凇小王子',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              final v = controller.text.trim();
              Navigator.pop(ctx, v.isEmpty ? '游客${DateTime.now().millisecondsSinceEpoch % 10000}' : v);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
    final finalName = (name == null || name.isEmpty)
        ? '游客${DateTime.now().millisecondsSinceEpoch % 10000}'
        : name;
    await setNickname(finalName);
    return finalName;
  }
}