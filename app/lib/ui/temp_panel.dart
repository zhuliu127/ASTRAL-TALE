import 'package:flutter/material.dart';

import '../repo/store.dart';
import '../rules/models.dart';
import 'widgets.dart';
import 'theme.dart';

Color get _buffColor => kAccent;
Color get _buffBg => kAccentDim;
Color get _debuffColor => kWarn;
Color get _debuffBg => kWarnDim;
Color get _attrColor => kMp;
Color get _attrBg => kMpDim;

/// 顶部「临时状态栏」：横向展示当前所有增益 / 负面状态 / 属性临时加成
class TempStatusBar extends StatelessWidget {
  final Character character;
  const TempStatusBar({super.key, required this.character});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        final c = character;
        // 增益与减益互斥：都只取数值>0 的；buff 只出现在 activeBuffs，
        // 避免同一条 buff 被两个集合重复渲染（旧 bug：列表里显示两遍）
        final activeBuffs =
            c.states.where((s) => s.isBuff && s.value > 0).toList();
        final activeStates =
            c.states.where((s) => !s.isBuff && s.value > 0).toList();
        final attrs = c.attrBuffs;
        final empty = activeStates.isEmpty && activeBuffs.isEmpty && attrs.isEmpty;

        return Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [kPanelHi, kPanelLo],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kHairline, width: 0.9),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                   PaneTitle('临时状态', color: kGold, rule: false),
                  const SizedBox(width: 8),
                  if (empty)
                     Text(
                      '无',
                      style: TextStyle(fontSize: 11, color: kFaint),
                    ),
                  const Spacer(),
                  if (attrs.isNotEmpty)
                    Text(
                      '属性 ${attrs.length} 项',
                      style:  TextStyle(fontSize: 10.5, color: kFaint),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 30,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final s in [...activeBuffs, ...activeStates])
                      _stateChip(context, app, c, s),
                    for (final b in attrs) _attrChip(context, app, c, b),
                    if (empty)
                       Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          '喝药、施法、被施加异常时，这里会实时显示',
                          style: TextStyle(fontSize: 11, color: kFaint),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _stateChip(BuildContext context, AppState app, Character c, StatusEffect s) {
    final color = s.isBuff ? _buffColor : _debuffColor;
    final bg = s.isBuff ? _buffBg : _debuffBg;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _stateMenu(context, app, c, s),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Text(
                s.isBuff ? '▲' : '▼',
                style: TextStyle(fontSize: 8, color: color),
              ),
              const SizedBox(width: 4),
              Text(
                s.name,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                '${s.value}/${s.max}',
                style: TextStyle(fontSize: 10.5, color: color.withValues(alpha: 0.75)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _attrChip(BuildContext context, AppState app, Character c, AttrBuff b) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _attrMenu(context, app, c, b),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: _attrBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Text(
                '＋',
                style: TextStyle(fontSize: 9, color: _attrColor),
              ),
              const SizedBox(width: 3),
              Text(
                kBuffTargets[b.target] ?? b.target,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: _attrColor,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                '${b.delta > 0 ? '+' : ''}${b.delta}',
                style: TextStyle(fontSize: 10.5, color: _attrColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _stateMenu(
      BuildContext context, AppState app, Character c, StatusEffect s) {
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
              child: Row(
                children: [
                  Text(
                    s.name,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${s.value} / ${s.max}',
                    style:  TextStyle(fontSize: 12, color: kMuted),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(
                s.isBuff ? Icons.trending_down : Icons.trending_up,
                size: 20,
              ),
              title: Text(
                s.isBuff ? '降低数值（−${s.step}）' : '增加数值（+${s.step}）',
                style: const TextStyle(fontSize: 14),
              ),
              onTap: () {
                app.applyStateDelta(c, s, s.isBuff ? -s.step : s.step);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle_outline, size: 20),
              title: const Text('解除该状态', style: TextStyle(fontSize: 14)),
              onTap: () {
                app.setStateValue(c, s, 0);
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _attrMenu(
      BuildContext context, AppState app, Character c, AttrBuff b) {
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
              child: Row(
                children: [
                  Text(
                    b.name,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${kBuffTargets[b.target] ?? b.target} ${b.delta > 0 ? '+' : ''}${b.delta}',
                    style:  TextStyle(fontSize: 12, color: kMuted),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.remove_circle_outline, size: 20),
              title: const Text('数值 −1', style: TextStyle(fontSize: 14)),
              onTap: () {
                app.setAttrBuffDelta(c, b, b.delta - 1);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_circle_outline, size: 20),
              title: const Text('数值 +1', style: TextStyle(fontSize: 14)),
              onTap: () {
                app.setAttrBuffDelta(c, b, b.delta + 1);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading:  Icon(Icons.delete_outline,
                  size: 20, color: kDanger),
              title:  Text('取消该加成',
                  style: TextStyle(fontSize: 14, color: kDanger)),
              onTap: () {
                app.removeAttrBuff(c, b);
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// 临时属性加成卡片：HP/MP/敏捷/洞察/力量/意志/物防/魔防/先攻
class AttrBuffCard extends StatelessWidget {
  final Character character;
  const AttrBuffCard({super.key, required this.character});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        final c = character;
        return SectionCard(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '临时属性加成',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _attrColor,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 28),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => _add(context, app, c),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('添加', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
               Padding(
                padding: EdgeInsets.only(top: 2),
                child: Text(
                  'HP/MP 上限 · 四维 · 物防魔防先攻',
                  style: TextStyle(fontSize: 10.5, color: kFaint),
                ),
              ),
              if (c.attrBuffs.isEmpty)
                 Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '没有临时加成',
                    style: TextStyle(fontSize: 12, color: kFaint),
                  ),
                ),
              for (final b in c.attrBuffs) _row(context, app, c, b),
            ],
          ),
        );
      },
    );
  }

  Widget _row(BuildContext context, AppState app, Character c, AttrBuff b) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b.name,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                ),
                Text(
                  kBuffTargets[b.target] ?? b.target,
                  style:  TextStyle(fontSize: 10.5, color: kMuted),
                ),
              ],
            ),
          ),
          _miniBtn('−', () => app.setAttrBuffDelta(c, b, b.delta - 1)),
          SizedBox(
            width: 40,
            child: Text(
              '${b.delta > 0 ? '+' : ''}${b.delta}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _attrColor,
              ),
            ),
          ),
          _miniBtn('+', () => app.setAttrBuffDelta(c, b, b.delta + 1)),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => app.removeAttrBuff(c, b),
            icon:  Icon(Icons.close, size: 16, color: kMuted),
          ),
        ],
      ),
    );
  }

  Widget _miniBtn(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _attrBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 14, color: _attrColor),
        ),
      ),
    );
  }

  void _add(BuildContext context, AppState app, Character c) {
    String target = 'hpMax';
    final nameCtrl = TextEditingController(text: '临时加成');
    final deltaCtrl = TextEditingController(text: '5');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '添加临时属性加成',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: kBuffTargets.entries.map((e) {
                    final on = target == e.key;
                    return ChoiceChip(
                      label: Text(e.value, style: const TextStyle(fontSize: 11.5)),
                      selected: on,
                      onSelected: (_) => setState(() => target = e.key),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: '来源 / 名称',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: deltaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '数值',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                 Text(
                  '四维（敏捷/洞察/力量/意志）的临时加值只影响物防魔防与检定，不改变 HP/MP 上限',
                  style: TextStyle(fontSize: 10.5, height: 1.5, color: kMuted),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('取消'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: () {
                          final v = int.tryParse(deltaCtrl.text.trim()) ?? 0;
                          if (v == 0) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(content: Text('请输入非 0 的加成数值')),
                            );
                            return;
                          }
                          app.addAttrBuff(
                            c,
                            nameCtrl.text.trim().isEmpty ? '临时加成' : nameCtrl.text.trim(),
                            target,
                            v,
                          );
                          Navigator.pop(ctx);
                        },
                        child: const Text('添加'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      nameCtrl.dispose();
      deltaCtrl.dispose();
    });
  }
}
