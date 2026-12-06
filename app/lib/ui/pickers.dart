import 'package:flutter/material.dart';

import '../rules/classes.dart';
import '../rules/models.dart';
import '../rules/spells.dart';
import 'theme.dart';

/// 从规则书职业列表里挑一个职业（返回职业名）
Future<ClassData?> pickClass(
  BuildContext context, {
  required Set<String> taken,
  String title = '选择职业',
  List<String>? restrictTo,
}) {
  final list = restrictTo == null
      ? kClassDb
      : kClassDb.where((c) => restrictTo.contains(c.name)).toList();
  return showModalBottomSheet<ClassData>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kSheet,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.92,
      builder: (ctx, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Text(
                  '共 ${list.length} 个',
                  style:  TextStyle(fontSize: 11.5, color: kMuted),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final cd = list[i];
                final used = taken.contains(cd.name);
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: used ? null : () => Navigator.pop(ctx, cd),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: used ? kInset : kSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kHairline, width: 0.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              cd.name,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (used) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: kAccentDim,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child:  Text(
                                  '已拥有',
                                  style: TextStyle(
                                      fontSize: 10, color: kAccent),
                                ),
                              ),
                            ],
                            const Spacer(),
                            ..._bonusChips(cd),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cd.benefit,
                          style:  TextStyle(
                            fontSize: 11.5,
                            height: 1.5,
                            color: kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

List<Widget> _bonusChips(ClassData cd) {
  final out = <Widget>[];
  void add(String t) {
    out.add(Container(
      margin: const EdgeInsets.only(left: 4),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: kFateDim,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(t, style:  TextStyle(fontSize: 10, color: kFate)),
    ));
  }

  if (cd.hp != 0) add('HP+${cd.hp}');
  if (cd.mp != 0) add('MP+${cd.mp}');
  if (cd.supply != 0) add('物资+${cd.supply}');
  return out;
}

/// 从某职业的技能里挑一个（返回技能定义）
Future<SkillData?> pickSkill(
  BuildContext context, {
  required ClassData cls,
  required Map<String, int> learned,
}) {
  return showModalBottomSheet<SkillData>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kSheet,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.9,
      builder: (ctx, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                Text(
                  '${cls.name} · 选择技能',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Text(
                  cls.benefit,
                  style:  TextStyle(fontSize: 11, color: kMuted),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
              itemCount: cls.skills.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final s = cls.skills[i];
                final lv = learned[s.name] ?? 0;
                final full = lv >= s.maxLearn;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: full ? null : () => Navigator.pop(ctx, s),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: full ? kInset : kSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kHairline, width: 0.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              s.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (lv > 0) ...[
                              const SizedBox(width: 6),
                              Text(
                                'Lv$lv',
                                style:  TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: kAccent,
                                ),
                              ),
                            ],
                            const Spacer(),
                            Text(
                              full ? '已满级' : '可学 ${s.maxLearn} 次',
                              style:  TextStyle(
                                  fontSize: 10.5, color: kMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.summary,
                          style:  TextStyle(
                            fontSize: 11.5,
                            height: 1.5,
                            color: kMuted2,
                          ),
                        ),
                        if (s.hasPassive)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              _passiveText(s),
                              style:  TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: kAccent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

String _passiveText(SkillData s) {
  final parts = <String>[];
  if (s.hpPerLv != 0) parts.add('每级 HP 上限 +${s.hpPerLv}');
  if (s.mpPerLv != 0) parts.add('每级 MP 上限 +${s.mpPerLv}');
  if (s.supplyFlat != 0) parts.add('物资点上限 +${s.supplyFlat}');
  if (s.defPerLv != 0) parts.add('每级 物防 +${s.defPerLv}');
  return '被动：${parts.join('，')}';
}

/// 把数据库技能转成角色卡上的技能条目
SkillEntry makeSkillEntry(ClassData cls, SkillData s, int level) {
  return SkillEntry(
    className: cls.name,
    entry: s.name,
    entryLevel: level,
    summary: s.summary,
    checkAttr: const [],
    resistBy: '魔防',
    hpPerLv: s.hpPerLv,
    mpPerLv: s.mpPerLv,
    supplyFlat: s.supplyFlat,
    defPerLv: s.defPerLv,
    maxLearn: s.maxLearn,
  );
}

/// 通用：一行「＋」按钮
class AddRowButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const AddRowButton({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.add, size: 18),
      label: Text(label),
    );
  }
}

/// 施法职业技能：选一个法术
Future<SpellData?> pickSpell(
  BuildContext context, {
  required String className,
  required Set<String> learned,
}) async {
  final list = spellsFor(className);
  if (list.isEmpty) return null;
  return showModalBottomSheet<SpellData>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kSheet,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.92,
      builder: (ctx, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                Text(
                  '$className · 选择法术',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Text(
                  '${list.length} 个',
                  style:  TextStyle(fontSize: 11.5, color: kMuted),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final s = list[i];
                final known = learned.contains(s.name);
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: known ? null : () => Navigator.pop(ctx, s),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: known ? kInset : kSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kHairline, width: 0.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              s.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (s.attack) ...[
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: kHpDim,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child:  Text(
                                  'OO',
                                  style: TextStyle(
                                      fontSize: 9, color: kHp),
                                ),
                              ),
                            ],
                            const Spacer(),
                            if (known)
                               Text(
                                '已学',
                                style: TextStyle(
                                    fontSize: 10.5, color: kMuted),
                              )
                            else
                              Text(
                                'MP ${s.mp}',
                                style:  TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: kMp,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            if (s.element.isNotEmpty) s.element,
                            if (s.damage.isNotEmpty) '伤害 ${s.damage}',
                            '目标 ${s.targets}',
                          ].join('　·　'),
                          style:  TextStyle(fontSize: 11, color: kMuted2),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          s.effect,
                          style:  TextStyle(
                            fontSize: 11,
                            height: 1.5,
                            color: kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

/// 把法术转成招式
Move moveFromSpell(SpellData s) => Move(
      name: s.name,
      moveLevel: 1,
      cost: s.mp,
      targets: s.targets,
      element: s.element == '/' ? '' : s.element,
      damage: s.damage,
      extra: s.effect,
    );
