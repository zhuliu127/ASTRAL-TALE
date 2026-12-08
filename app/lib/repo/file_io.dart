import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';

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
  saved ??= await _saveAsSafe(name, bytes);
  if (saved == null) return null;
  // 返回插件给出的真实路径；拿不到具体路径时只给目录/文件名描述
  final real = saved.trim();
  if (real.isEmpty) return '下载/星命物语/$name.json';
  if (real.contains('/') || real.contains('\\')) return real;
  return '下载/星命物语/$name.json';
}

Future<String?> _saveAsSafe(String name, Uint8List bytes) async {
  try {
    return await FileSaver.instance.saveAs(
      name: name,
      bytes: bytes,
      fileExtension: 'json',
      mimeType: MimeType.json,
      dialogTitle: '保存角色卡备份',
    );
  } catch (e) {
    debugPrint('saveAs failed: $e');
    return null;
  }
}

/// 去掉可能存在的 UTF-8 BOM（Windows 记事本保存的 UTF-8 文本会带 BOM，
/// 直接 jsonDecode 会因开头的 U+FEFF 抛 FormatException）
String stripBom(String s) =>
    s.isNotEmpty && s.codeUnitAt(0) == 0xFEFF ? s.substring(1) : s;

/// 弹出系统文件选择器，让用户选择一个 JSON / 文本备份文件并读取其内容。
/// 返回文件文本（utf-8），取消或读取失败返回 null。
///
/// 注意：此前用 [FileType.custom] + allowedExtensions 过滤，但部分 Android
/// 文件提供者（如某些网盘、下载管理器）把 .json 报成 application/octet-stream，
/// 会被 MIME 过滤挡掉，导致「看不到文件」。改为 [FileType.any] 让所有文件都
/// 可见，再按内容在应用内校验，规避该问题。
Future<String?> pickJsonText({void Function(String message)? onError}) async {
  final PlatformFile? f;
  try {
    f = await FilePicker.pickFile(type: FileType.any);
  } catch (e) {
    onError?.call('无法打开文件选择器：$e');
    return null;
  }
  if (f == null) return null;
  // 优先读字节（对 SAF / 云盘最稳），失败再回退 path
  try {
    final data = await f.readAsBytes();
    return stripBom(utf8.decode(data, allowMalformed: true));
  } catch (_) {
    final p = f.path;
    if (p != null) {
      try {
        return stripBom(await File(p).readAsString());
      } catch (e) {
        onError?.call('读取文件失败：$e');
        return null;
      }
    }
    onError?.call('无法读取所选文件（没有可访问路径）');
    return null;
  }
}
