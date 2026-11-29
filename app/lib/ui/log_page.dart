import 'package:flutter/material.dart';

import '../repo/store.dart';
import '../rules/models.dart';
import 'theme.dart';

const _targetLabels = {
  'hp': 'HP',
  'mp': 'MP',
  'supply': '物资点',
  'fate': '物语点',
  'gold': '金币',
  'stun': '眩晕',
  'exp': '经验',
  'level': '等级',
  'state': '状态',
};

class LogPage extends StatelessWidget {
  const LogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        final c = app.current;
        if (c == null) {
          return const EmptyArt(
            asset: 'assets/textures/empty_astrolabe.png',
            text: '还没有角色卡\n去「角色」页新建一位冒险者',
          );
        }
        final entries = c.log.reversed.toList();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
              child: Row(
                children: [
                  Text(
                    '数值变动',
                    style: displayStyle(19, letterSpacing: 1.8),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${entries.length}',
                    style:  TextStyle(fontSize: 13, color: kMuted),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: entries.isEmpty ? null : () => _undo(context, app, c),
                    child: const Text('撤销最后一条'),
                  ),
                  IconButton(
                    tooltip: '清空记录',
                    onPressed: entries.isEmpty ? null : () => _clear(context, app, c),
                    icon: const Icon(Icons.delete_sweep_outlined, size: 20),
                  ),
                ],
              ),
            ),
            Expanded(
              child: entries.isEmpty
                  ?  const EmptyArt(
                      asset: 'assets/textures/empty_scroll.png',
                      text: '暂无记录\n在面板上加减数值会自动留痕',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                      itemCount: entries.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) => _row(entries[i]),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _row(LogEntry e) {
    final positive = e.delta > 0;
    final isLevel = e.target == 'level';
    final color = isLevel
        ? kAccent
        : positive
            ? kAccent
            : kHp;
    final t = DateTime.fromMillisecondsSinceEpoch(e.at);
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kPanelHi, kPanelLo],
        ),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: kHairline, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: kInset,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              _targetLabels[e.target] ?? e.target,
              style:  TextStyle(fontSize: 11.5, color: kText),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            isLevel ? 'Lv ${e.before} → ${e.after}' : '${e.before} → ${e.after}',
            style:  TextStyle(fontSize: 13, color: kText),
          ),
          const Spacer(),
          if (!isLevel)
            Text(
              '${positive ? '+' : ''}${e.delta}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          if (isLevel) ...[
             Text(
              '升级',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: kAccent,
              ),
            ),
          ],
          const SizedBox(width: 10),
          Text(
            '$hh:$mm',
            style:  TextStyle(fontSize: 11, color: kFaint),
          ),
        ],
      ),
        if (e.note.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              e.note,
              style:  TextStyle(fontSize: 11, color: kMuted),
            ),
          ),
        ],
      ),
    );
  }

  void _undo(BuildContext context, AppState app, Character c) {
    final last = c.log.last;
    if (last.locked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('升级记录不可撤销')),
      );
      return;
    }
    final ok = app.undoLast(c);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? '已撤销' : '无法撤销该记录')),
    );
  }

  Future<void> _clear(BuildContext context, AppState app, Character c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清空记录', style: TextStyle(fontSize: 16)),
        content: const Text('只清空变动流水，当前数值保持不变。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('清空')),
        ],
      ),
    );
    if (ok == true) app.clearLog(c);
  }
}
