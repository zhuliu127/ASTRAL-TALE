import 'package:flutter/material.dart';

import '../repo/store.dart';
import '../rules/derive.dart';
import '../rules/checkmod.dart';
import '../rules/damage.dart';
import '../rules/attr_dice.dart';
import '../rules/models.dart';
import 'pickers.dart';
import '../rules/spells.dart';
import 'widgets.dart';
import 'theme.dart';

Color get _skillColor => kFate;

class SkillTab extends StatelessWidget {
  const SkillTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        final c = app.current;
        if (c == null) return const Center(child: Text('还没有角色卡'));
        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 96),
              children: [
                Row(
                  children: [
                    Text('技能', style: displayStyle(17.5, letterSpacing: 2)),
                    const SizedBox(width: 8),
                    Text(
                      '${c.skills.length}',
                      style:  TextStyle(fontSize: 13, color: kMuted),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: kAccentDim,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '技能点 ${derive(c).spFree}/${derive(c).spTotal}',
                        style:  TextStyle(fontSize: 11, color: kAccent),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'MP ${c.mpCur}/${derive(c).mpMax}',
                      style:  TextStyle(fontSize: 12, color: kMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (c.skills.isEmpty)
                   const EmptyArt(
                    asset: 'assets/textures/empty_spellbook.png',
                    text: '还没有技能\n点右下角添加',
                    padding: EdgeInsets.only(top: 32, bottom: 12),
                  ),
                for (final s in c.skills) ...[
                  _skillCard(context, app, c, s),
                  const SizedBox(height: 10),
                ],
              ],
            ),
            Positioned(
              right: 16,
              bottom: 20,
              child: FloatingActionButton.extended(
                heroTag: 'addSkill',
                onPressed: () => _addMenu(context, app, c),
                icon: const Icon(Icons.add),
                label: const Text('添加技能'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _skillCard(BuildContext context, AppState app, Character c, SkillEntry s) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: kFateDim,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${s.className} ${s.entryLevel}',
                  style: TextStyle(fontSize: 11, color: _skillColor),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.entry,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
              InkWell(
                onTap: () => _menu(context, app, c, s),
                child:  Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.more_horiz, size: 18, color: kMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '检定 ${s.checkAttr.map((e) => kAttrNames[e] ?? e).join('+')}'
            '　·　敌人抵抗 ${s.resistBy}'
            '${s.passive.isNotEmpty ? '　·　被动 ${s.passive}${s.passiveValue > 0 ? s.passiveValue : ''}' : ''}',
            style:  TextStyle(fontSize: 11.5, color: kMuted),
          ),
          if (s.moves.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              s.summary,
              style:  TextStyle(fontSize: 11.5, height: 1.5, color: kMuted2),
            ),
            if (s.hpPerLv != 0 || s.mpPerLv != 0 || s.supplyFlat != 0 || s.defPerLv != 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _passiveLine(s),
                  style:  TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: kAccent,
                  ),
                ),
              ),
          ] else ...[
            const SizedBox(height: 10),
            for (final m in s.moves) ...[
              _moveRow(context, app, c, s, m),
              if (m != s.moves.last) const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }

  Widget _moveRow(
      BuildContext context, AppState app, Character c, SkillEntry s, Move m) {
    final cost = parseCost(m.cost, 1);
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      decoration: BoxDecoration(
        color: kSurfaceAlt,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  m.name + (m.moveLevel > 0 ? ' ${m.moveLevel}级' : ''),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
              if (cost > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: kMpDim,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    'MP $cost起',
                    style:  TextStyle(fontSize: 10.5, color: kMp),
                  ),
                ),
              const SizedBox(width: 6),
              SizedBox(
                height: 28,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    backgroundColor: _skillColor,
                    textStyle: const TextStyle(fontSize: 11.5),
                  ),
                  onPressed: () => _useMove(context, app, c, s, m),
                  child: const Text('使用'),
                ),
              ),
            ],
          ),
          if (m.damage.isNotEmpty || m.extra.isNotEmpty || m.element.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                [
                  if (m.element.isNotEmpty) '属性 ${m.element}',
                  if (m.damage.isNotEmpty && m.damage != '0') '伤害 ${m.damage}',
                  if (m.targets.isNotEmpty) '目标 ${m.targets}',
                  if (m.extra.isNotEmpty) m.extra,
                ].join('　·　'),
                style:  TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: kMuted2,
                ),
              ),
            ),
          if (m.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                m.note,
                style:  TextStyle(fontSize: 11, color: kFaint),
              ),
            ),
        ],
      ),
    );
  }

  String _passiveLine(SkillEntry s) {
    final lv = s.entryLevel <= 0 ? 0 : s.entryLevel;
    final parts = <String>[];
    if (s.hpPerLv != 0) parts.add('HP上限 +${s.hpPerLv * lv}');
    if (s.mpPerLv != 0) parts.add('MP上限 +${s.mpPerLv * lv}');
    if (s.supplyFlat != 0) parts.add('物资点 +${s.supplyFlat}');
    if (s.defPerLv != 0) parts.add('物防 +${s.defPerLv * lv}');
    return '被动：${parts.join('，')}';
  }

  void _addMenu(BuildContext context, AppState app, Character c) {
    final d = derive(c);
    if (d.spFree <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('没有可用技能点：升 1 级才得 1 点')),
      );
      return;
    }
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
                  const Text(
                    '学习技能',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Text(
                    '可用 ${d.spFree} 点',
                    style:  TextStyle(fontSize: 12, color: kMuted),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined, size: 20),
              title: const Text('从规则书学（职业 → 技能 → 法术）',
                  style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(ctx);
                _learnFromDb(context, app, c);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_note, size: 20),
              title: const Text('自定义技能', style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(ctx);
                _editSkill(context, app, c, null);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _learnFromDb(BuildContext context, AppState app, Character c) async {
    if (c.classes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先在角色里选择职业')),
      );
      return;
    }
    final cd = await pickClass(
      context,
      taken: const {},
      restrictTo: c.classes.map((e) => e.name).toList(),
      title: '从已选职业中选（${c.classes.map((e) => e.name).join('、')}）',
    );
    if (cd == null || !context.mounted) return;

    final learned = <String, int>{};
    final learnedSpells = <String>{};
    for (final s in c.skills) {
      if (s.className == cd.name) {
        learned[s.entry] = (learned[s.entry] ?? 0) + s.entryLevel;
        learnedSpells.addAll(s.moves.map((m) => m.name));
      }
    }

    final sd = await pickSkill(context, cls: cd, learned: learned);
    if (sd == null || !context.mounted) return;

    final exist = c.skills.indexWhere(
      (e) => e.entry == sd.name && e.className == cd.name,
    );
    final nextLevel = exist >= 0 ? c.skills[exist].entryLevel + 1 : 1;
    final curMoves = exist >= 0 ? c.skills[exist].moves.length : 0;

    Move? move;
    if (needsMovePick(sd.name, nextLevel, curMoves)) {
      final sp = await pickSpell(
        context,
        className: kSpellSkillOf[sd.name]!,
        learned: learnedSpells,
      );
      if (sp == null || !context.mounted) return;
      move = moveFromSpell(sp);
    }

    if (exist >= 0) {
      final e = c.skills[exist];
      if (move != null && e.moves.any((m) => m.name == move!.name)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('「${move.name}」已经学过了')),
        );
        return;
      }
      e.entryLevel += 1;
      if (move != null) e.moves.add(move);
    } else {
      final e = makeSkillEntry(cd, sd, 1);
      if (move != null) e.moves.add(move);
      c.skills.add(e);
    }
    app.clampAll(c);
    app.touch();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            move != null ? '学会「${sd.name}」并掌握法术「${move.name}」' : '学会「${sd.name}」',
          ),
        ),
      );
    }
  }

  // ---------------- 使用技能 ----------------

  Future<void> _useMove(
    BuildContext context,
    AppState app,
    Character c,
    SkillEntry s,
    Move m,
  ) async {
    final maxTargets = _maxTargets(m.targets);
    final targets = await showDialog<int>(
      context: context,
      builder: (ctx) {
        var n = 1;
        return StatefulBuilder(
          builder: (ctx, setState) => AlertDialog(
            title: Text(m.name, style: const TextStyle(fontSize: 16)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '消耗：${m.cost.isEmpty ? '无' : m.cost}',
                  style:  TextStyle(fontSize: 12, color: kMuted),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('目标数', style: TextStyle(fontSize: 13)),
                    const Spacer(),
                    IconButton(
                      onPressed: n > 1 ? () => setState(() => n -= 1) : null,
                      icon: const Icon(Icons.remove_circle_outline, size: 20),
                    ),
                    Text('$n', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    IconButton(
                      onPressed:
                          n < maxTargets ? () => setState(() => n += 1) : null,
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                    ),
                  ],
                ),
                Text(
                  '本次消耗 ${parseCost(m.cost, n)} MP',
                  style:  TextStyle(fontSize: 12, color: kMp),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, 0),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, n),
                child: const Text('确认使用'),
              ),
            ],
          ),
        );
      },
    );
    if (targets == null || targets == 0) return;

    final cost = parseCost(m.cost, targets);
    if (cost > 0 && c.mpCur < cost) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('MP 不足（需要 $cost，当前 ${c.mpCur}）')),
        );
      }
      return;
    }
    if (cost > 0) {
      app.spend(c, 'mp', cost, '${m.name} ×$targets');
    }

    final rolls = <String>[];
    final vals = <int>[];
    var sum = 0;
    for (final key in s.checkAttr) {
      final sides = switch (key) {
        'dex' => c.dex,
        'ins' => c.ins,
        'mig' => c.mig,
        'wil' => c.wil,
        _ => 8,
      };
      final bonus = c.attrBonus[key] ?? '';
      final ar = rollAttr(key, sides, bonus);
      sum += ar.total;
      vals.add(ar.total);
      rolls.add(ar.describe());
    }
    final dmg = calcDamage(c: c, skill: s, move: m, rolls: vals);
    final mod = checkMods(c: c, skill: s, move: m);
    final total = sum + mod.total;

    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(m.name, style: const TextStyle(fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (cost > 0)
              Text(
                '已扣 $cost MP，剩余 ${c.mpCur}',
                style:  TextStyle(fontSize: 12, color: kMp),
              ),
            const SizedBox(height: 8),
            ...rolls.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(e, style: const TextStyle(fontSize: 13)),
                )),
            const Divider(height: 18),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                     Text(
                      '最终检定值',
                      style: TextStyle(fontSize: 12, color: kMuted),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$total',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Text(
                  mod.isEmpty
                      ? '骰值 $sum'
                      : '骰值 $sum · 修正 ${_signed(mod.total)}',
                  style:  TextStyle(fontSize: 11, color: kMuted),
                ),
              ],
            ),
            if (!mod.isEmpty) ...[
              const SizedBox(height: 4),
              for (final m in mod.parts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    '· ${m.source} ${_signed(m.value)}　${m.note}',
                    style:  TextStyle(
                      fontSize: 11,
                      height: 1.5,
                      color: kAccent,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 4),
            Text(
              '对抗 ${s.resistBy}，成功等级按差值判定（自行加修正）',
              style:  TextStyle(fontSize: 11, color: kMuted),
            ),
            if (dmg != null) ...[
              const SizedBox(height: 10),
              _damageBlock(dmg),
            ] else if (m.damage.isNotEmpty && m.damage != '0' && m.damage != '/') ...[
              const SizedBox(height: 6),
              Text(
                '伤害 ${m.damage}${m.extra.isNotEmpty ? ' · ${m.extra}' : ''}',
                style:  TextStyle(fontSize: 12, color: kText),
              ),
            ],
            if (m.damage.isNotEmpty && m.damage != '0' && m.damage != '/' && dmg != null)
              if (m.extra.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    m.extra,
                    style:  TextStyle(fontSize: 11, color: kMuted),
                  ),
                ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('好'),
          ),
        ],
      ),
    );
  }

  static String _signed(int v) => v >= 0 ? '+$v' : '$v';

  Widget _damageBlock(DamageResult d) {
    final red = kHp;
    final grey = kMuted;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: kHpDim,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '伤害',
                style: TextStyle(fontSize: 12, color: grey),
              ),
              const SizedBox(width: 6),
              Text(
                '${d.damage}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: red,
                ),
              ),
              if (d.crit) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: red,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '大成功 ×2',
                    style: TextStyle(fontSize: 9.5, color: Colors.white),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            d.formula,
            style: TextStyle(fontSize: 10.5, height: 1.5, color: grey),
          ),
          const Divider(height: 14),
          Row(
            children: [
              Expanded(
                child: _damagePill('克制 ×1.5', d.weak, kSuccess),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _damagePill('被克制 ×0.5', d.resisted, grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _damagePill(String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 9.5, color: color),
          ),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  int _maxTargets(String t) {
    final nums = RegExp(r'\d+').allMatches(t).map((e) => int.parse(e.group(0)!)).toList();
    if (nums.length >= 2) return nums[1];
    if (nums.length == 1) return nums[0];
    return 1;
  }

  // ---------------- 编辑 ----------------

  void _menu(BuildContext context, AppState app, Character c, SkillEntry s) {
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
              leading: const Icon(Icons.edit_outlined, size: 20),
              title: const Text('编辑', style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(ctx);
                _editSkill(context, app, c, s);
              },
            ),
            ListTile(
              leading:  Icon(Icons.delete_outline, size: 20, color: kDanger),
              title:  Text('删除',
                  style: TextStyle(fontSize: 14, color: kDanger)),
              onTap: () {
                c.skills.remove(s);
                app.clampAll(c);
                app.touch();
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _editSkill(BuildContext context, AppState app, Character c, SkillEntry? s) {
    final target = s ?? SkillEntry(className: c.classes.isEmpty ? '元素使' : c.classes.first.name, entry: '');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _SkillEditSheet(
        entry: target,
        isNew: s == null,
        onSave: (v) {
          if (s == null) c.skills.add(v);
          // 技能等级/被动变化会改变上限，保存后重新夹紧当前值
          app.clampAll(c);
          app.touch();
        },
      ),
    );
  }
}

class _SkillEditSheet extends StatefulWidget {
  final SkillEntry entry;
  final bool isNew;
  final ValueChanged<SkillEntry> onSave;

  const _SkillEditSheet({
    required this.entry,
    required this.isNew,
    required this.onSave,
  });

  @override
  State<_SkillEditSheet> createState() => _SkillEditSheetState();
}

class _SkillEditSheetState extends State<_SkillEditSheet> {
  late TextEditingController _name;
  late TextEditingController _level;
  late String _className;
  late Set<String> _attrs;
  late TextEditingController _resist;
  late List<Move> _moves;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _name = TextEditingController(text: e.entry);
    _level = TextEditingController(text: '${e.entryLevel}');
    _className = e.className.isEmpty ? kClassNames.first : e.className;
    _attrs = {...e.checkAttr};
    _resist = TextEditingController(text: e.resistBy);
    _moves = e.moves.map((m) => m.clone()).toList();
    if (_moves.isEmpty) _moves.add(Move(name: ''));
  }

  @override
  void dispose() {
    _name.dispose();
    _level.dispose();
    _resist.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isNew ? '添加技能' : '编辑技能',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: '技能名（如 元素魔法 / 谴责）',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: ddField<String>(
                      value: _className,
                      items: kClassNames,
                      onChanged: (v) => setState(() => _className = v),
                      label: '来源职业',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _level,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '技能等级',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
               Text('检定属性（可多选）', style: TextStyle(fontSize: 12, color: kMuted)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: kAttrNames.entries.map((e) {
                  final on = _attrs.contains(e.key);
                  return FilterChip(
                    label: Text(e.value, style: const TextStyle(fontSize: 12)),
                    selected: on,
                    onSelected: (v) => setState(() {
                      if (v) {
                        _attrs.add(e.key);
                      } else {
                        _attrs.remove(e.key);
                      }
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _resist,
                decoration: const InputDecoration(
                  labelText: '敌人抵抗（魔防 / 物防 / 洞察+意志）',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text('招式', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => setState(() => _moves.add(Move(name: ''))),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('加一条', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              for (var i = 0; i < _moves.length; i++) _moveEditor(i),
              const SizedBox(height: 10),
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
                      onPressed: () {
                        final m = widget.entry;
                        m.entry = _name.text.trim().isEmpty ? '技能' : _name.text.trim();
                        m.className = _className;
                        // 等级夹在 0..10：0 视为未学（无被动、不占 SP），负数/超大值一律纠正
                        final parsed = int.tryParse(_level.text.trim()) ?? 1;
                        m.entryLevel = parsed.clamp(0, 10);
                        m.checkAttr = _attrs.toList();
                        m.resistBy = _resist.text.trim().isEmpty ? '魔防' : _resist.text.trim();
                        m.moves = _moves.where((e) => e.name.trim().isNotEmpty).toList();
                        widget.onSave(m);
                        Navigator.pop(context);
                      },
                      child: const Text('保存'),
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

  Widget _moveEditor(int i) {
    final m = _moves[i];
    return Container(
      key: ObjectKey(m),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kSurfaceAlt,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: m.name,
                  decoration: const InputDecoration(
                    labelText: '招式名',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => m.name = v,
                ),
              ),
              IconButton(
                onPressed: _moves.length <= 1
                    ? null
                    : () => setState(() => _moves.removeAt(i)),
                icon: const Icon(Icons.close, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: m.cost,
                  decoration: const InputDecoration(
                    labelText: '消耗（10*目标数）',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => m.cost = v,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: m.targets,
                  decoration: const InputDecoration(
                    labelText: '目标（1-3）',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => m.targets = v,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: m.element,
                  decoration: const InputDecoration(
                    labelText: '属性',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => m.element = v,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: m.damage,
                  decoration: const InputDecoration(
                    labelText: '伤害（【高值】+15）',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => m.damage = v,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: m.extra,
            decoration: const InputDecoration(
              labelText: '附加效果',
              isDense: true,
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => m.extra = v,
          ),
        ],
      ),
    );
  }
}

/// 解析「10*目标数」「5」「5*目标数」这类消耗文本
int parseCost(String cost, int targets) {
  var s = cost.replaceAll('×', '*').replaceAll('x', '*').replaceAll('X', '*');
  // 「10目标数」「5*目标数」「目标数」三种写法都要认
  s = s.replaceAllMapped(
    RegExp(r'(\d+)\s*\*?\s*目标数'),
    (m) => '${m[1]}*$targets',
  );
  s = s.replaceAll('目标数', '$targets');
  final nums = RegExp(r'\d+').allMatches(s).map((e) => int.parse(e.group(0)!)).toList();
  if (nums.isEmpty) return 0;
  if (s.contains('*')) {
    return nums.fold(1, (a, b) => a * b);
  }
  return nums.first;
}
