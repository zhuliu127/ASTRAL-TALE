import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

/// 「检查更新」：读取 GitHub Release 最新版本，与当前版本比较，
/// 并提供下载 / 打开下载页。仓库改名后旧名会自动跳转，这里直接用新名。
class UpdateInfo {
  final String latestVersion; // 例如 1.15.0
  final String currentVersion; // 例如 1.14.0
  final String releaseName;
  final String releaseNotes;
  final String releasePageUrl;
  final String? apkUrl; // arm64 直接下载地址
  final String? apkName;
  final int? apkSizeBytes;

  UpdateInfo({
    required this.latestVersion,
    required this.currentVersion,
    required this.releaseName,
    required this.releaseNotes,
    required this.releasePageUrl,
    this.apkUrl,
    this.apkName,
    this.apkSizeBytes,
  });

  bool get hasUpdate => _compareVersions(latestVersion, currentVersion) > 0;
  String get apkSizeText {
    final b = apkSizeBytes;
    if (b == null) return '';
    return '${(b / 1024 / 1024).toStringAsFixed(1)} MB';
  }
}

const String kGithubOwner = 'zhuliu127';
const String kGithubRepo = 'ASTRAL-TALE';

/// 当前版本（无运行时插件时的兜底显示值）。
const String kAppVersion = '1.17.3';

/// 去掉 'v' 前缀并逐段比较；返回 >0 表示 a 比 b 新。
/// 支持 semver 预发布：`1.17.0-rc1` < `1.17.0`（正式版更新），
/// 同时兼容 `+build` 元数据（忽略）。
int _compareVersions(String a, String b) {
  ({List<int> core, List<String> pre}) parse(String raw) {
    var s = raw.trim().replaceFirst(RegExp(r'^[vV]'), '').split('+').first;
    var pre = '';
    final dash = s.indexOf('-');
    if (dash >= 0) {
      pre = s.substring(dash + 1);
      s = s.substring(0, dash);
    }
    final core = s
        .split('.')
        .map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    final preIds = pre.isEmpty ? <String>[] : pre.split('.');
    return (core: core, pre: preIds);
  }

  final a1 = parse(a);
  final b1 = parse(b);
  final n = a1.core.length > b1.core.length ? a1.core.length : b1.core.length;
  for (var i = 0; i < n; i++) {
    final x = i < a1.core.length ? a1.core[i] : 0;
    final y = i < b1.core.length ? b1.core[i] : 0;
    if (x != y) return x - y;
  }

  // 核心号相同：比较预发布标识。无预发布 > 有预发布（正式版高于同号预发布）。
  final pa = a1.pre;
  final pb = b1.pre;
  if (pa.isEmpty && pb.isEmpty) return 0;
  if (pa.isEmpty) return 1;
  if (pb.isEmpty) return -1;
  final m = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < m; i++) {
    if (i >= pa.length) return -1;
    if (i >= pb.length) return 1;
    final xi = int.tryParse(pa[i]);
    final yi = int.tryParse(pb[i]);
    if (xi != null && yi != null) {
      if (xi != yi) return xi - yi;
    } else if (xi != null) {
      return -1; // 数字标识 < 字母标识（semver 规则）
    } else if (yi != null) {
      return 1;
    } else {
      final c = pa[i].compareTo(pb[i]);
      if (c != 0) return c;
    }
  }
  return 0;
}

/// 查询最新 Release。失败抛异常，由调用方提示。
Future<UpdateInfo> checkForUpdate(String currentVersion) async {
  final uri = Uri.parse(
    'https://api.github.com/repos/$kGithubOwner/$kGithubRepo/releases/latest',
  );
  final resp = await http.get(uri, headers: {
    'Accept': 'application/vnd.github+json',
    'User-Agent': 'ASTRAL-TALE-updater',
  }).timeout(const Duration(seconds: 20));
  if (resp.statusCode != 200) {
    throw Exception('GitHub 返回 ${resp.statusCode}');
  }
  final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
  final tag = (data['tag_name'] as String?) ?? '';
  final latest = tag.replaceFirst(RegExp(r'^[vV]'), '');
  final name = (data['name'] as String?) ?? tag;
  final body = (data['body'] as String?) ?? '';
  final htmlUrl = (data['html_url'] as String?) ?? '';

  String? apkUrl;
  String? apkName;
  int? apkSize;
  final assets = (data['assets'] as List?) ?? const [];
  // 优先 arm64 包，其次任意 .apk
  Map<String, dynamic>? chosen;
  for (final a in assets) {
    if (a is! Map) continue;
    final m = Map<String, dynamic>.from(a);
    final n = (m['name'] as String?) ?? '';
    if (n.toLowerCase().contains('arm64') && n.toLowerCase().endsWith('.apk')) {
      chosen = m;
      break;
    }
  }
  if (chosen == null) {
    for (final a in assets) {
      if (a is! Map) continue;
      final m = Map<String, dynamic>.from(a);
      final n = (m['name'] as String?) ?? '';
      if (n.toLowerCase().endsWith('.apk')) {
        chosen = m;
        break;
      }
    }
  }
  if (chosen != null) {
    apkUrl = chosen['browser_download_url'] as String?;
    apkName = chosen['name'] as String?;
    apkSize = (chosen['size'] as num?)?.toInt();
  }

  return UpdateInfo(
    latestVersion: latest,
    currentVersion: currentVersion,
    releaseName: name,
    releaseNotes: body,
    releasePageUrl: htmlUrl,
    apkUrl: apkUrl,
    apkName: apkName,
    apkSizeBytes: apkSize,
  );
}

/// 用系统浏览器打开链接（下载 APK 或 Release 页）。
Future<bool> openUpdateUrl(String url) async {
  try {
    final uri = Uri.parse(url);
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
