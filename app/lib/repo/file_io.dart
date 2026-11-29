import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';

/// 时间邮票，例如 20261112-091100
String timeStamp([DateTime? now]) {
  final t = now ?? DateTime.now();
  String p(int n) => n.toString().padLeft(2, '0');
  return '${t.year}${p(t.month)}${p(t.day)}-${p(t.hour)}${p(t.minute)}${p(t.second)}';
}

/// 文件名非法字符替换为下划线（保留字母数字与中日韩字符）
String sanitizeFileName(String s) {
  final buf = StringBuffer();
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    if (RegExp(r'[\w一-鿿]').hasMatch(ch)) {
      buf.write(ch);
    } else {
      buf.write('_');
    }
  }
  final out = buf.toString();
  return out.isEmpty ? '角色' : out;
}

/// 默认文件名（不含扩展名），形如「星命物语-备份-20261112-091100」
String defaultExportName(String base) => '星命物语-$base-${timeStamp()}';

/// 把 JSON 导出到本机一个「用户可访问」的位置：
/// 优先写入公共「下载 / Download / 星命物语」目录（Android 10+ 无需存储权限，
/// 文件管理器与 USB 均可访问）；若该方式不可用（旧版 Android 等），
/// 回退到系统保存对话框（SAF），由用户自行选择位置。
/// 返回用户友好的保存位置描述；用户取消返回 null。
Future<String?> saveJsonFile({
  required String baseName,
  required String content,
}) async {
  final name = defaultExportName(baseName);
  final bytes = Uint8List.fromList(utf8.encode(content));
  String? saved;
  try {
    saved = await FileSaver.instance.saveToDownloads(
      name: name,
      bytes: bytes,
      fileExtension: 'json',
      mimeType: MimeType.json,
      subfolder: '星命物语',
    );
  } catch (_) {
    saved = null;
  }
  saved ??= await FileSaver.instance.saveAs(
    name: name,
    bytes: bytes,
    fileExtension: 'json',
    mimeType: MimeType.json,
    dialogTitle: '保存角色卡备份',
  );
  if (saved == null) return null;
  return '下载/星命物语/$name.json';
}

/// 弹出系统文件选择器，让用户选择一个 JSON / 文本备份文件并读取其内容。
/// 返回文件文本（utf-8），取消或读取失败返回 null。
Future<String?> pickJsonText() async {
  final res = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['json', 'txt'],
  );
  if (res.isEmpty) return null;
  final f = res.first;
  if (f.path != null) {
    try {
      return await File(f.path!).readAsString();
    } catch (_) {
      return null;
    }
  }
  return null;
}
