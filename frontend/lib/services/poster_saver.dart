// Tencent Copilot License Header (Apache 2.0)
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.

import 'dart:typed_data';

/// 把 PNG 保存到本地。Web 端触发浏览器下载，其他平台暂不支持。
/// 具体实现按平台条件导入：poster_saver_web.dart / poster_saver_stub.dart。
import 'poster_saver_stub.dart'
    if (dart.library.js_interop) 'poster_saver_web.dart' as impl;

Future<bool> savePngToLocal(Uint8List bytes, String fileName) =>
    impl.savePngToLocal(bytes, fileName);