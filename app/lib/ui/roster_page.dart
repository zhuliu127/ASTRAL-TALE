import 'package:flutter/material.dart';
import 'dart:convert';

import '../repo/store.dart';
import '../rules/derive.dart';
import '../rules/models.dart';
import 'character_form_page.dart';
import 'import_sheet.dart';
import 'export_dialog.dart';
import '../repo/file_io.dart';
import 'theme.dart';

class RosterPage extends StatelessWidget {
  final VoidCallback onOpen;

  const RosterPage({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        final list = app.characters;
        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 96),
              children: [
                Row(
                  children: [
                    Text(
                      '角色卡',
                      style: displayStyle(19, letterSpacing: 1.8),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${list.length}',
                      style:  TextStyle(fontSize: 13, color: kMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final c in list) ...[
                  KeyedSubtree(key: ValueKey(c.id), child: _card(context, app, c)),
                  const SizedBox(height: 10),
                ],
              ],
            ),
            Positioned(
              right: 16,
              bottom: 20,
              child: FloatingActionButton.extended(
                heroTag: 'add',
                onPressed: () => _createMenu(context),
                icon: const Icon(Icons.add),
                label: const Text('新角色'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _createMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: kSheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_add_alt, size: 20),
              title: const Text('新建角色（手填）', style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CharacterFormPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_download_outlined, size: 20),
              title: const Text('导入单个角色（粘贴模板或备份）', style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(ctx);
                showImportCharacterSheet(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _cardAvatar(Character c) {
    ImageProvider? img;
    if (c.avatarBase64.isNotEmpty) {
      try {
        img = MemoryImage(base64Decode(c.avatarBase64));
      } catch (_) {
        img = null;
      }
    }
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: kBg.withValues(alpha: 0.4),
        border: Border.all(color: kGold.withValues(alpha: 0.5), width: 1.2),
        image: img != null ? DecorationImage(image: img, fit: BoxFit.cover) : null,
      ),
      child: img == null
          ? Icon(Icons.person_outline, size: 22, color: kMuted)
          : null,
    );
  }

  Widget _nameRow(Character c) {
    return Row(
      children: [
        Flexible(
          child: Text(
            c.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (c.isDefault) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: kWarnDim,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '默认',
              style: TextStyle(fontSize: 10, color: kWarn),
            ),
          ),
        ],
      ],
    );
  }

  Widget _card(BuildContext context, AppState app, Character c) {
    final d = derive(c);
    final isCurrent = app.current?.id == c.id;
    final ratio = d.hpMax <= 0 ? 0.0 : (c.hpCur / d.hpMax).clamp(0.0, 1.0);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        app.setCurrent(c.id);
        onOpen();
      },
      onLongPress: () => _menu(context, app, c),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isCurrent
                ? [kPanelHiSel, kPanelLoSel]
                : [kPanelHi, kPanelLo],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isCurrent ? kHairlineStrong : kHairline,
            width: isCurrent ? 1.3 : 0.9,
          ),
          boxShadow: [
            BoxShadow(
              color: kShadow,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _cardAvatar(c),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _nameRow(c),
                      const SizedBox(height: 4),
                      Text(
                        '${d.rank} · ${c.element} · '
                        '${c.classes.map((e) => '${e.name}${e.level}').join(' / ')}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.5, color: kMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Lv ${d.totalLevel}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: kAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                 Text(
                  'HP',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: kHp,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio.toDouble(),
                      minHeight: 7,
                      backgroundColor: kHpDim,
                      valueColor:  AlwaysStoppedAnimation(kHp),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${c.hpCur}/${d.hpMax}',
                  style:  TextStyle(fontSize: 11.5, color: kText),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                 Text(
                  'MP',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: kMp,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (d.mpMax <= 0 ? 0 : c.mpCur / d.mpMax).clamp(0.0, 1.0).toDouble(),
                      minHeight: 7,
                      backgroundColor: kMpDim,
                      valueColor:  AlwaysStoppedAnimation(kMp),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${c.mpCur}/${d.mpMax}',
                  style:  TextStyle(fontSize: 11.5, color: kText),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _menu(BuildContext context, AppState app, Character c) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: kSheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Text(
                    c.name,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.star_border, size: 20),
              title: const Text('设为默认角色', style: TextStyle(fontSize: 14)),
              onTap: () {
                app.setDefault(c.id);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined, size: 20),
              title: const Text('编辑', style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CharacterFormPage(existing: c)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_all_outlined, size: 20),
              title: const Text('复制一份', style: TextStyle(fontSize: 14)),
              onTap: () {
                app.duplicate(c);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload_outlined, size: 20),
              title: const Text('导出角色卡', style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(ctx);
                showExportDialog(
                  context: context,
                  title: '导出角色卡',
                  jsonText: app.exportCharacterJson(c),
                  copyLabel: '复制文字',
                  defaultName: sanitizeFileName(c.name),
                );
              },
            ),
            ListTile(
              leading:  Icon(Icons.delete_outline, size: 20, color: kDanger),
              title:  Text(
                '删除',
                style: TextStyle(fontSize: 14, color: kDanger),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (dctx) => AlertDialog(
                    title: const Text('删除角色卡', style: TextStyle(fontSize: 16)),
                    content: Text('将永久删除「${c.name}」，无法撤销。'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dctx, false),
                        child: const Text('取消'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: kDanger,
                        ),
                        onPressed: () => Navigator.pop(dctx, true),
                        child: const Text('删除'),
                      ),
                    ],
                  ),
                );
                if (ok == true) app.remove(c);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
