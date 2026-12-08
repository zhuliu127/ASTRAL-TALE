import 'package:flutter/material.dart';

import '../repo/store.dart';
import '../rules/classes.dart';
import '../rules/derive.dart';
import '../rules/levelup.dart';
import '../rules/models.dart';
import '../rules/spells.dart';
import 'pickers.dart';
import 'theme.dart';

Future<void> showLevelUpSheet(BuildContext context, Character c) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kSheet,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _LevelUpSheet(character: c),
  );
}

class _LevelUpSheet extends StatefulWidget {
  final Character character;
  const _LevelUpSheet({required this.character});

  @override
  State<_LevelUpSheet> createState() => _LevelUpSheetState();
}

class _LevelUpSheetState extends State<_LevelUpSheet> {
  String? _className;
  SkillData? _pickedSkill;
  SpellData? _pickedSpell;
  bool _refill = true;

  @override
  void initState() {
    super.initState();
    _refill = AppState.instance.refillOnLevelUp;
    final list = [...widget.character.classes]..sort((a, b) => b.level - a.level);
    // 默认选等级最高、且未精通（<10 级）的职业；全部精通时退回列表首个
    final available = list.where((e) => e.level < 10).toList();
    _className = available.isNotEmpty
        ? available.first.name
        : (list.isEmpty ? kClassDb.first.name : list.first.name);
  }

  ClassData get _cls => classData(_className ?? '') ?? kClassDb.first;

  Map<String, int> get _learned {
    final m = <String, int>{};
    for (final s in widget.character.skills) {
      if (s.className == _cls.name) {
        m[s.entry] = (m[s.entry] ?? 0) + s.entryLevel;
      }
    }
    return m;
  }

  /// 预演：升级 + 学技能后的数值
  Character get _previewCharacter {
    final clone = Character.fromJson(widget.character.toJson());
    levelUp(clone, _cls.name, refill: _refill);
    final s = _pickedSkill;
    if (s != null) _applySkill(clone, _cls, s, _pickedSpell);
    return clone;
  }

  void _applySkill(Character target, ClassData cls, SkillData s, SpellData? spell) {
    final move = spell == null ? null : moveFromSpell(spell);
    final exist =
        target.skills.where((e) => e.entry == s.name && e.className == cls.name);
    if (exist.isNotEmpty) {
      final e = exist.first;
      if (e.entryLevel >= s.maxLearn) return;
      e.entryLevel += 1;
      if (move != null) e.moves.add(move);
    } else {
      final e = makeSkillEntry(cls, s, 1);
      if (move != null) e.moves.add(move);
      target.skills.add(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.character;
    final d = derive(c);
    final remain = pendingLevels(c);
    final pv = derive(_previewCharacter);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: kInset,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text(
                    '升级',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Text(
                    'Lv ${d.totalLevel} → ${d.totalLevel + 1}',
                    style:  TextStyle(fontSize: 13, color: kMuted),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '消耗 ${d.expToNext} 经验，剩余 ${c.expInLevel - d.expToNext}'
                '${remain > 1 ? ' · 可连升 $remain 级' : ''}',
                style:  TextStyle(fontSize: 12, color: kMuted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    '① 升级哪个职业',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 28),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: c.classes.length >= 3
                        ? null
                        : () async {
                            final cd = await pickClass(
                              context,
                              taken: c.classes.map((e) => e.name).toSet(),
                              title: '新增职业（最多 3 个）',
                            );
                            if (cd != null && mounted) {
                              setState(() {
                                _className = cd.name;
                                _pickedSkill = null;
                                _pickedSpell = null;
                              });
                            }
                          },
                    icon: const Icon(Icons.add, size: 15),
                    label: Text(
                      c.classes.length >= 3 ? '职业已满' : '新职业',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Column(
                children: c.classes.map((e) {
                  final selected = e.name == _className;
                  final capped = e.level >= 10;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: capped
                          ? null
                          : () => setState(() {
                                _className = e.name;
                                _pickedSkill = null;
                              }),
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: selected ? kAccentDim : kSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? kAccent
                                : kHairline,
                            width: selected ? 1.4 : 0.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              e.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              capped ? '已精通' : '${e.level} → ${e.level + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                color: capped
                                    ? kMuted
                                    : kText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (!c.classes.any((e) => e.name == _className))
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: kAccentDim,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kAccent, width: 1.4),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _className ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                         Text(
                          '新学 1 级',
                          style: TextStyle(fontSize: 12, color: kText),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                '职业免费增益：${_cls.benefit}',
                style:  TextStyle(fontSize: 11.5, color: kFate),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text(
                    '② 学一个技能',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Text(
                    _pickedSkill == null
                        ? '可跳过'
                        : '已选 ${_pickedSkill!.name}${_pickedSpell != null ? '·${_pickedSpell!.name}' : ''}',
                    style:  TextStyle(fontSize: 11.5, color: kMuted),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _cls.skills.map((s) {
                  final lv = _learned[s.name] ?? 0;
                  final full = lv >= s.maxLearn;
                  final on = _pickedSkill?.name == s.name;
                  return ChoiceChip(
                    label: Text(
                      full ? '${s.name}（满）' : '${s.name}${lv > 0 ? ' Lv$lv' : ''}',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    selected: on,
                    onSelected: full
                        ? null
                        : (v) async {
                            if (!v) {
                              setState(() {
                                _pickedSkill = null;
                                _pickedSpell = null;
                              });
                              return;
                            }
                            final existing = c.skills
                                .where((e) =>
                                    e.entry == s.name && e.className == _cls.name)
                                .toList();
                            final nextLevel =
                                existing.isEmpty ? 1 : existing.first.entryLevel + 1;
                            final curMoves =
                                existing.isEmpty ? 0 : existing.first.moves.length;

                            SpellData? spell;
                            if (needsMovePick(s.name, nextLevel, curMoves)) {
                              final learnedSpells = <String>{};
                              for (final e in c.skills) {
                                if (e.className == _cls.name) {
                                  learnedSpells.addAll(e.moves.map((m) => m.name));
                                }
                              }
                              spell = await pickSpell(
                                context,
                                className: kSpellSkillOf[s.name]!,
                                learned: learnedSpells,
                              );
                              if (spell == null || !mounted) return;
                            }
                            setState(() {
                              _pickedSkill = s;
                              _pickedSpell = spell;
                            });
                          },
                  );
                }).toList(),
              ),
              if (_pickedSkill != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _pickedSkill!.summary +
                        (_pickedSkill!.hasPassive ? '（有被动加成）' : ''),
                    style:  TextStyle(
                      fontSize: 11,
                      height: 1.5,
                      color: kMuted2,
                    ),
                  ),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                value: _refill,
                onChanged: (v) => setState(() => _refill = v),
                title: const Text('升级后 HP / MP 回满', style: TextStyle(fontSize: 13)),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kInset,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _row('HP 上限', '${d.hpMax} → ${pv.hpMax}'),
                    const SizedBox(height: 6),
                    _row('MP 上限', '${d.mpMax} → ${pv.mpMax}'),
                    const SizedBox(height: 6),
                    _row('物防', '${d.def} → ${pv.def}'),
                    const SizedBox(height: 6),
                    _row('品阶', '${d.rank} → ${pv.rank}'),
                    const SizedBox(height: 6),
                    _row('等级经验',
                        '${c.expInLevel} → ${_previewCharacter.expInLevel}（消耗 ${d.expToNext}）'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('取消'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _confirm,
                      child: Text(remain > 1 ? '确认升级，继续下一级' : '确认升级'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      children: [
        Text(label, style:  TextStyle(fontSize: 12, color: kMuted)),
        const Spacer(),
        Text(
          value,
          style:  TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: kInk,
          ),
        ),
      ],
    );
  }

  void _confirm() {
    final app = AppState.instance;
    final character = widget.character;
    // 守卫：选中的职业已精通（10 级）时不允许再升，避免升到 11 级
    final existing =
        character.classes.where((e) => e.name == _cls.name).toList();
    if (existing.isNotEmpty && existing.first.level >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('该职业已精通（10 级），请选择其他职业')),
      );
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final outcome = levelUp(character, _cls.name, refill: _refill);
    // 真正升级才允许学技能；经验不足/已达总上限时 levelUp 是空操作，不能白送技能
    if (outcome.newLevel <= outcome.oldLevel) {
      messenger.showSnackBar(
        const SnackBar(content: Text('经验不足或已达等级上限，未升级')),
      );
      return;
    }
    final s = _pickedSkill;
    if (s != null) _applySkill(character, _cls, s, _pickedSpell);
    app.clampAll(character);
    // 勾选了回满时，在学会技能（可能提高上限）之后按最终上限回满
    if (_refill) {
      final nd = derive(character);
      character.hpCur = nd.hpMax;
      character.mpCur = nd.mpMax;
    }
    app.touch();
    navigator.pop();
    final rest = pendingLevels(character);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '已升至 Lv ${outcome.newLevel}'
          '（HP ${outcome.hpMaxBefore}→${derive(character).hpMax}）'
          '${s != null ? ' · 学会「${s.name}」' : ''}'
          '${outcome.rankUp ? ' · 品阶提升至${outcome.newRank}' : ''}'
          '${rest > 0 ? ' · 还可升 $rest 级' : ''}',
        ),
      ),
    );
  }
}
