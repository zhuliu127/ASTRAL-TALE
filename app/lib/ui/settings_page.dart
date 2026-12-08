import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../repo/store.dart';
import '../repo/file_io.dart';
import '../repo/updater.dart';
import '../rules/derive.dart';
import 'widgets.dart';
import 'theme.dart';
import 'export_dialog.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 28),
          children: [
            Text('设置', style: displayStyle(19, letterSpacing: 1.8)),
            const SizedBox(height: 10),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PaneTitle('外观'),
                  const SizedBox(height: 4),
                  Text(
                    '星夜（暗）与羊皮纸（亮）两套配色，随时切换',
                    style: TextStyle(fontSize: 11.5, color: kMuted),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _ThemeOption(
                          label: '星夜',
                          sub: 'DARK',
                          icon: Icons.nightlight_round,
                          bg: const [Color(0xFF1B2340), Color(0xFF0B0E1A)],
                          accent: const Color(0xFFC9A961),
                          barA: const Color(0xFFD9544F),
                          barB: const Color(0xFF4E8FCB),
                          selected: app.darkMode.value,
                          onTap: () => app.setDarkMode(true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ThemeOption(
                          label: '羊皮纸',
                          sub: 'LIGHT',
                          icon: Icons.wb_sunny_outlined,
                          bg: const [Color(0xFFFDF8EB), Color(0xFFEADCC2)],
                          accent: const Color(0xFF8A6526),
                          barA: const Color(0xFFB23732),
                          barB: const Color(0xFF2A6291),
                          selected: !app.darkMode.value,
                          onTap: () => app.setDarkMode(false),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PaneTitle('默认角色卡'),
                  const SizedBox(height: 4),
                   Text(
                    '打开 App 直接进入该角色的战斗面板',
                    style: TextStyle(fontSize: 11.5, color: kMuted),
                  ),
                  const SizedBox(height: 6),
                  for (final c in app.characters)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      onTap: () => app.setDefault(c.id),
                      leading: Icon(
                        c.isDefault
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        size: 20,
                        color: c.isDefault
                            ? kAccent
                            : kFaint,
                      ),
                      title: Text(
                        c.name,
                        style: const TextStyle(fontSize: 13.5),
                      ),
                      subtitle: Text(
                        'Lv ${c.totalLevel} · ${rankForLevel(c.totalLevel)}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SectionCard(
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: app.refillOnLevelUp,
                    onChanged: (v) {
                      app.refillOnLevelUp = v;
                      app.touch();
                    },
                    title: const Text('升级后 HP / MP 回满', style: TextStyle(fontSize: 13.5)),
                    subtitle: const Text(
                      '关闭则只提升上限，当前值不变',
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PaneTitle('备份'),
                  const SizedBox(height: 4),
                   Text(
                    '导出全部角色卡为 JSON：可复制文本，或「保存为文件」到手机（如下载目录）。导入时可直接选文件，无需复制文本',
                    style: TextStyle(fontSize: 11.5, color: kMuted),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _export(context, app),
                          child: const Text('导出备份'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _import(context, app),
                          child: const Text('导入备份'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const _UpdateSection(),
            const SizedBox(height: 10),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PaneTitle('规则说明（村规）'),
                  const SizedBox(height: 8),
                  Text(
                    'HP 上限 = 力量×5 + 等级修正 + 职业/装备修正\n'
                    'MP 上限 = 意志×5 + 等级修正 + 职业/装备修正\n'
                    '等级修正 = 5 + (等级-5)×5（5 级 +5，7 级 +15）\n'
                    '物资点上限 = 6 + 职业修正\n'
                    '危机值 = 上限 ÷ 2 向下取整\n'
                    '经验表取自人物表 Sheet2：等级 5–49',
                    style:  TextStyle(
                      fontSize: 11.5,
                      height: 1.7,
                      color: kText,
                    ),
                  ),
                  const SizedBox(height: 10),
                   Text(
                    '星命物语  ASTRAL TALE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: kText,
                    ),
                  ),
                  const SizedBox(height: 2),
                   Text(
                    '记录每一位冒险者的命运',
                    style: TextStyle(fontSize: 11, color: kMuted),
                  ),
                  const SizedBox(height: 6),
                   Text(
                    '版本 $kAppVersion · 头像与更新检查',
                    style: TextStyle(fontSize: 11, color: kFaint),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _export(BuildContext context, AppState app) {
    showExportDialog(
      context: context,
      title: '导出备份',
      jsonText: app.exportJson(),
      copyLabel: '复制全部',
      defaultName: '备份',
    );
  }

  void _import(BuildContext context, AppState app) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
        title: Row(
          children: [
            const Expanded(
              child: Text('导入备份', style: TextStyle(fontSize: 16)),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              tooltip: '关闭',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '将从 JSON 恢复全部角色卡，覆盖当前数据。可粘贴文本，或从本机选择备份文件',
              style: TextStyle(fontSize: 11.5, color: kMuted),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.folder_open_outlined, size: 17),
                onPressed: () async {
                  final text = await pickJsonText(
                    onError: (m) {
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx)
                            .showSnackBar(SnackBar(content: Text(m)));
                      }
                    },
                  );
                  if (text != null && ctx.mounted) {
                    controller.text = text;
                  }
                },
                label: const Text('从本机选择 JSON 文件'),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              maxLines: 7,
              style: const TextStyle(fontSize: 11),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: '{"schemaVersion":5,...} 或 点击上方按钮选文件',
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              final raw = controller.text.trim();
              if (raw.isEmpty) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('请先粘贴文本或选择文件')),
                );
                return;
              }
              final n = app.importJson(raw);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(n > 0 ? '已导入 $n 张角色卡' : '导入失败，文本格式不正确'),
                ),
              );
            },
            child: const Text('导入'),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }
}

/* ── 主题缩略选项 ─────────────────────────────────────── */

class _ThemeOption extends StatelessWidget {
  final String label;
  final String sub;
  final IconData icon;
  final List<Color> bg;
  final Color accent;
  final Color barA;
  final Color barB;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.label,
    required this.sub,
    required this.icon,
    required this.bg,
    required this.accent,
    required this.barA,
    required this.barB,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        padding: const EdgeInsets.fromLTRB(5, 5, 5, 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: selected ? kGold.withValues(alpha: 0.06) : null,
          border: Border.all(
            color: selected ? kGold : kHairline,
            width: selected ? 1.4 : 0.9,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: kGold.withValues(alpha: 0.25),
                    blurRadius: 10,
                    spreadRadius: -2,
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Container(
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: bg,
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: accent.withValues(alpha: 0.45),
                  width: 0.9,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.18),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // 左侧书脊高光，做出拟物书脊/卡牌立体感
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 7,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(8)),
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.white.withValues(alpha: 0.10),
                            Colors.black.withValues(alpha: 0.14),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // 悬浮天体符号（月亮/太阳）霓虹微光
                  Positioned(
                    right: 8,
                    top: 7,
                    child: Icon(icon, size: 15, color: accent.withValues(alpha: 0.9)),
                  ),
                  // 四角金饰
                  for (final pos in const [
                    Alignment.topLeft,
                    Alignment.topRight,
                    Alignment.bottomLeft,
                    Alignment.bottomRight,
                  ])
                    Align(
                      alignment: pos,
                      child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: SizedBox(
                          width: 7,
                          height: 7,
                          child: CustomPaint(
                            painter: _CornerTick(
                                accent.withValues(alpha: 0.85), pos),
                          ),
                        ),
                      ),
                    ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _bar(barA, 42),
                          const SizedBox(height: 3.5),
                          _bar(barB, 34),
                          const SizedBox(height: 3.5),
                          _bar(accent, 22),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 13, color: selected ? kGold : kFaint),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? kInkStrong : kMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 1),
            Text(
              sub,
              style: TextStyle(fontSize: 8, letterSpacing: 1.8, color: kFaint),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(Color color, double width) {
    return Container(
      width: width,
      height: 4,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _CornerTick extends CustomPainter {
  final Color color;
  final Alignment corner;
  _CornerTick(this.color, this.corner);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final w = size.width, h = size.height;
    // 依所在角画 L 形金饰，朝向内部
    final left = corner.x < 0;
    final top = corner.y < 0;
    final x = left ? 0.0 : w;
    final y = top ? 0.0 : h;
    final dx = left ? w : -w;
    final dy = top ? h : -h;
    canvas.drawPath(
      Path()
        ..moveTo(x, y + dy)
        ..lineTo(x, y)
        ..lineTo(x + dx, y),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerTick old) =>
      old.color != color || old.corner != corner;
}

/* ── 检查更新 ─────────────────────────────────────────── */

class _UpdateSection extends StatefulWidget {
  const _UpdateSection();

  @override
  State<_UpdateSection> createState() => _UpdateSectionState();
}

class _UpdateSectionState extends State<_UpdateSection> {
  String _currentVersion = kAppVersion;
  bool _checking = false;
  UpdateInfo? _info;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final pkg = await PackageInfo.fromPlatform();
      if (mounted && pkg.version.isNotEmpty) {
        setState(() => _currentVersion = pkg.version);
      }
    } catch (_) {
      // 用兜底常量
    }
  }

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _error = null;
      _info = null;
    });
    try {
      final info = await checkForUpdate(_currentVersion);
      if (mounted) {
        setState(() {
          _info = info;
          _checking = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _checking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PaneTitle('检查更新'),
          const SizedBox(height: 4),
          Text(
            '当前版本 v$_currentVersion · 从 GitHub Release 检查并下载新版',
            style: TextStyle(fontSize: 11.5, color: kMuted),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _checking ? null : _check,
                icon: _checking
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.system_update_alt_rounded, size: 18),
                label: Text(_checking ? '检查中…' : '检查更新'),
              ),
              if (info != null && info.hasUpdate) ...[
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => _download(info),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('下载新版'),
                ),
              ],
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              '检查失败：$_error\n（请确认网络可访问 GitHub）',
              style: TextStyle(fontSize: 11.5, color: kDanger),
            ),
          ],
          if (info != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: kBg.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: kHairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        info.hasUpdate
                            ? Icons.new_releases_outlined
                            : Icons.check_circle_outline,
                        size: 17,
                        color: info.hasUpdate ? kGold : kAccent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        info.hasUpdate
                            ? '发现新版本 v${info.latestVersion}'
                            : '已是最新版本',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: info.hasUpdate ? kGoldBright : kAccent,
                        ),
                      ),
                      const Spacer(),
                      if (info.apkSizeText.isNotEmpty)
                        Text(info.apkSizeText,
                            style: TextStyle(fontSize: 11, color: kFaint)),
                    ],
                  ),
                  if (info.releaseNotes.trim().isNotEmpty && info.hasUpdate) ...[
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 120),
                      child: SingleChildScrollView(
                        child: Text(
                          info.releaseNotes.trim(),
                          style: TextStyle(
                              fontSize: 11.5, height: 1.5, color: kText),
                        ),
                      ),
                    ),
                  ],
                  if (!info.hasUpdate) ...[
                    const SizedBox(height: 6),
                    TextButton(
                      style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 30),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                      onPressed: () => openUpdateUrl(info.releasePageUrl),
                      child: Text('查看全部版本',
                          style: TextStyle(fontSize: 12, color: kAccent)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _download(UpdateInfo info) async {
    // 优先直接下载 APK；没有 APK 资源时打开 Release 页面
    final url = info.apkUrl ?? info.releasePageUrl;
    final ok = await openUpdateUrl(url);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('无法打开链接：$url')),
      );
    } else if (info.apkUrl != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('已用浏览器开始下载 APK，下载完成后点击安装即可'),
        ),
      );
    }
  }
}
