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
const String kAppVersion = '1.16.0';

/// 去掉 'v' 前缀并逐段比较；返回 >0 表示 a 比 b 新。
int _compareVersions(String a, String b) {
  List<int> parse(String s) {
    final core = s.trim().replaceFirst(RegExp(r'^[vV]'), '').split('+').first;
    return core
        .split('.')
        .map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
  }

  final pa = parse(a);
  final pb = parse(b);
  final n = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < n; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x - y;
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
    final m = a as Map<String, dynamic>;
    final n = (m['name'] as String?) ?? '';
    if (n.toLowerCase().contains('arm64') && n.toLowerCase().endsWith('.apk')) {
      chosen = m;
      break;
    }
  }
  if (chosen == null) {
    for (final a in assets) {
      final m = a as Map<String, dynamic>;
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
  final uri = Uri.parse(url);
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
