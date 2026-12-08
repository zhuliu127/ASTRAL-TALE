import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../repo/store.dart';
import '../rules/classes.dart';
import '../rules/derive.dart';
import '../rules/spells.dart';
import '../rules/models.dart';
import 'pickers.dart';
import 'widgets.dart';
import 'theme.dart';
import 'avatar_cropper.dart';
import 'dart:convert';

const _attrValues = [6, 8, 10, 12];

class CharacterFormPage extends StatefulWidget {
  final Character? existing;
  const CharacterFormPage({super.key, this.existing});

  @override
  State<CharacterFormPage> createState() => _CharacterFormPageState();
}

class _CharacterFormPageState extends State<CharacterFormPage> {
  late TextEditingController _name;
  late TextEditingController _player;
  late TextEditingController _gold;
  late String _element;
  late int _dex, _ins, _mig, _wil;
  late TextEditingController _dexBonus;
  late TextEditingController _insBonus;
  late TextEditingController _migBonus;
  late TextEditingController _wilBonus;
  late List<ClassLevel> _classes;
  late Mods _mods;
  late List<SkillEntry> _skills;
  late bool _isDefault;
  String _avatarBase64 = '';

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _name = TextEditingController(text: c?.name ?? '');
    _player = TextEditingController(text: c?.player ?? '');
    _gold = TextEditingController(text: '${c?.gold ?? 0}');
    _element = c?.element ?? '电';
    _dex = (c?.dex ?? 8).clamp(1, 10);
    _ins = (c?.ins ?? 8).clamp(1, 10);
    _mig = (c?.mig ?? 8).clamp(1, 10);
    _wil = (c?.wil ?? 8).clamp(1, 10);
    final ab = c?.attrBonus ?? {};
    _dexBonus = TextEditingController(text: ab['dex'] ?? '');
    _insBonus = TextEditingController(text: ab['ins'] ?? '');
    _migBonus = TextEditingController(text: ab['mig'] ?? '');
    _wilBonus = TextEditingController(text: ab['wil'] ?? '');
    _classes = c?.classes.map((e) => e.clone()).toList() ??
        [ClassLevel('元素使', 3), ClassLevel('守护者', 2)];
    _mods = c?.mods.clone() ?? Mods();
    _skills = c?.skills.map((e) => e.clone()).toList() ?? [];
    _isDefault = c?.isDefault ?? (AppState.instance.characters.isEmpty);
    _avatarBase64 = c?.avatarBase64 ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _player.dispose();
    _gold.dispose();
    _dexBonus.dispose();
    _insBonus.dispose();
    _migBonus.dispose();
    _wilBonus.dispose();
    super.dispose();
  }

  int get _totalLevel => _classes.fold(0, (a, b) => a + b.level);

  @override
  Widget build(BuildContext context) {
    final preview = Character(
      id: 'preview',
      name: _name.text,
      classes: _classes,
      dex: _dex,
      ins: _ins,
      mig: _mig,
      wil: _wil,
      mods: _mods,
    );
    final d = derive(preview);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? '编辑角色' : '新建角色'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('保存', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('基本信息'),
                const SizedBox(height: 8),
                _avatarRow(),
                const SizedBox(height: 12),
                TextField(
                  controller: _name,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: '角色名',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _player,
                  decoration: const InputDecoration(
                    labelText: '玩家（可选）',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('系别', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _select<String>(
                        value: _element,
                        items: kElements,
                        onChanged: (v) => setState(() => _element = v),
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
                _label('属性骰等级'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _attrDrop(
                      '敏捷',
                      _dex,
                      (v) => setState(() => _dex = v),
                      _dexBonus,
                    ),
                    const SizedBox(width: 8),
                    _attrDrop(
                      '洞察',
                      _ins,
                      (v) => setState(() => _ins = v),
                      _insBonus,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _attrDrop(
                      '力量',
                      _mig,
                      (v) => setState(() => _mig = v),
                      _migBonus,
                    ),
                    const SizedBox(width: 8),
                    _attrDrop(
                      '意志',
                      _wil,
                      (v) => setState(() => _wil = v),
                      _wilBonus,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '永久加成（游戏内获得的属性骰加成）：填数字如「1」在掷骰结果 +1；'
                  '填骰子如「D2」「2D6」则额外掷一颗骰相加',
                  style:  TextStyle(fontSize: 11, color: kMuted),
                ),
                const SizedBox(height: 10),
                Text(
                  'HP 上限 = 力量×5 + 等级修正 + 职业/装备修正 = 5×$_mig + '
                  '${levelGrowth(_totalLevel)} + ${_mods.hpClass + _mods.hpEquip} = ${d.hpMax}',
                  style:  TextStyle(fontSize: 11.5, color: kMuted),
                ),
                const SizedBox(height: 3),
                Text(
                  'MP 上限 = 意志×5 + 等级修正 + 职业/装备修正 = 5×$_wil + '
                  '${levelGrowth(_totalLevel)} + ${_mods.mpClass + _mods.mpEquip} = ${d.mpMax}',
                  style:  TextStyle(fontSize: 11.5, color: kMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _label('职业等级'),
                    const Spacer(),
                    Text(
                      '总等级 $_totalLevel',
                      style:  TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                 Text(
                  '总等级 = 各职业等级之和，新建角色通常为 5',
                  style: TextStyle(fontSize: 11.5, color: kMuted),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < _classes.length; i++) _classRow(i),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _classes
                        .map((e) => classData(e.name))
                        .whereType<ClassData>()
                        .map((c) => '${c.name}：${c.benefit}')
                        .join('\n'),
                    style:  TextStyle(
                      fontSize: 11,
                      height: 1.6,
                      color: kFate,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const SizedBox(height: 4),
                OutlinedButton.icon(
                  onPressed: _classes.length >= 3
                      ? null
                      : () async {
                          final taken = _classes.map((e) => e.name).toSet();
                          final cd = await pickClass(
                            context,
                            taken: taken,
                            title: '添加职业（最多 3 个）',
                          );
                          if (cd == null || !mounted) return;
                          setState(() => _classes.add(ClassLevel(cd.name, 1)));
                        },
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(
                    _classes.length >= 3 ? '职业已满（最多 3 个）' : '添加职业',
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
                Row(
                  children: [
                    _label('已学技能'),
                    const Spacer(),
                    Text(
                      '可用技能点 ${derive(Character(id: 'x', name: '', classes: _classes, skills: _skills)).spFree}'
                      ' / $_totalLevel',
                      style:  TextStyle(fontSize: 11.5, color: kMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                 Text(
                  '技能被动会自动叠加到 HP/MP/物资点/物防上限',
                  style: TextStyle(fontSize: 11.5, color: kMuted),
                ),
                const SizedBox(height: 8),
                if (_skills.isEmpty)
                   Text(
                    '还没有技能',
                    style: TextStyle(fontSize: 12, color: kFaint),
                  ),
                for (var i = 0; i < _skills.length; i++) _skillRow(i),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _addSkill,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('学技能'),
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
                _label('上限与防御修正'),
                const SizedBox(height: 4),
                 Text(
                  '这里只填「其他来源」的修正；装备自带的物防/魔防请在资料→装备里填，会自动计入',
                  style: TextStyle(fontSize: 11.5, color: kMuted),
                ),
                const SizedBox(height: 10),
                _modRow('MP 职业修正', _mods.mpClass,
                    (v) => setState(() => _mods.mpClass = v)),
                _modRow('HP 职业修正', _mods.hpClass,
                    (v) => setState(() => _mods.hpClass = v)),
                _modRow('物资点职业修正', _mods.supplyClass,
                    (v) => setState(() => _mods.supplyClass = v)),
                _modRow('装备 HP 修正', _mods.hpEquip,
                    (v) => setState(() => _mods.hpEquip = v)),
                _modRow('装备 MP 修正', _mods.mpEquip,
                    (v) => setState(() => _mods.mpEquip = v)),
                _modRow('物防修正', _mods.defEquip,
                    (v) => setState(() => _mods.defEquip = v)),
                _modRow('魔防修正', _mods.mdefEquip,
                    (v) => setState(() => _mods.mdefEquip = v)),
                _modRow('先攻修正', _mods.initEquip,
                    (v) => setState(() => _mods.initEquip = v)),
              ],
            ),
          ),
          if (isEdit) ...[
            const SizedBox(height: 10),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('其他'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _gold,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: '金币',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _isDefault,
                    onChanged: (v) => setState(() => _isDefault = v),
                    title: const Text('设为默认角色', style: TextStyle(fontSize: 13)),
                    subtitle: const Text(
                      '打开 App 直接进入这个角色的面板',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: kDanger),
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('删除角色卡'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _select<T>({
    required T value,
    required List<T> items,
    required ValueChanged<T> onChanged,
    String Function(T)? label,
  }) {
    // 兜底：value 不在 items 里时（如导入角色属性为 11、职业名不在名单）
    // 用第一个合法值，避免 DropdownButton 断言崩溃
    final safeValue =
        items.contains(value) ? value : (items.isEmpty ? null : items.first);
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: kHairlineStrong, width: 0.9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: safeValue,
          isExpanded: true,
          isDense: true,
          borderRadius: BorderRadius.circular(10),
          style:  TextStyle(fontSize: 13.5, color: kInk),
          items: items
              .map((e) => DropdownMenuItem<T>(
                    value: e,
                    child: Text(label?.call(e) ?? '$e'),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }

  Widget _skillRow(int i) {
    final s = _skills[i];
    final hasPassive = s.hpPerLv != 0 || s.mpPerLv != 0 || s.supplyFlat != 0 || s.defPerLv != 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: kSurfaceAlt,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      s.entry,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${s.className} Lv${s.entryLevel}',
                      style:  TextStyle(fontSize: 10.5, color: kMuted),
                    ),
                  ],
                ),
                if (hasPassive || s.summary.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      hasPassive ? _passiveLine(s) : s.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:  TextStyle(fontSize: 10.5, color: kMuted2),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => setState(() => _skills.removeAt(i)),
            icon: const Icon(Icons.close, size: 16),
          ),
        ],
      ),
    );
  }

  String _passiveLine(SkillEntry s) {
    final parts = <String>[];
    if (s.hpPerLv != 0) parts.add('HP上限 +${s.hpPerLv * s.entryLevel}');
    if (s.mpPerLv != 0) parts.add('MP上限 +${s.mpPerLv * s.entryLevel}');
    if (s.supplyFlat != 0) parts.add('物资点 +${s.supplyFlat}');
    if (s.defPerLv != 0) parts.add('物防 +${s.defPerLv * s.entryLevel}');
    return '被动：${parts.join('，')}';
  }

  Future<void> _addSkill() async {
    final preview = Character(
      id: 'preview',
      name: '',
      classes: _classes,
      skills: _skills,
    );
    final d = derive(preview);
    if (d.spFree <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('没有可用技能点（${d.spUsed}/${d.spTotal}）')),
      );
      return;
    }
    if (_classes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先选择至少一个职业')),
      );
      return;
    }
    final cd = await pickClass(
      context,
      taken: const {},
      restrictTo: _classes.map((e) => e.name).toList(),
      title: '从已选职业中选（${_classes.map((e) => e.name).join('、')}）',
    );
    if (cd == null || !mounted) return;
    final learned = <String, int>{};
    final learnedSpells = <String>{};
    for (final s in _skills) {
      if (s.className == cd.name) {
        learned[s.entry] = (learned[s.entry] ?? 0) + s.entryLevel;
        learnedSpells.addAll(s.moves.map((m) => m.name));
      }
    }
    final sd = await pickSkill(context, cls: cd, learned: learned);
    if (sd == null || !mounted) return;

    final curExist = _skills.indexWhere(
      (e) => e.entry == sd.name && e.className == cd.name,
    );
    final nextLevel = curExist >= 0 ? _skills[curExist].entryLevel + 1 : 1;
    final curMoves = curExist >= 0 ? _skills[curExist].moves.length : 0;

    Move? move;
    if (needsMovePick(sd.name, nextLevel, curMoves)) {
      final sp = await pickSpell(
        context,
        className: kSpellSkillOf[sd.name]!,
        learned: learnedSpells,
      );
      if (sp == null || !mounted) return;
      move = moveFromSpell(sp);
    }

    setState(() {
      final exist = _skills.indexWhere(
        (e) => e.entry == sd.name && e.className == cd.name,
      );
      if (exist >= 0) {
        _skills[exist].entryLevel += 1;
        if (move != null) _skills[exist].moves.add(move);
      } else {
        final e = makeSkillEntry(cd, sd, 1);
        if (move != null) e.moves.add(move);
        _skills.add(e);
      }
    });
  }

  Widget _label(String t) => Text(
        t,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      );

  Widget _attrDrop(
    String label,
    int value,
    ValueChanged<int> onChanged,
    TextEditingController bonusCtrl,
  ) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style:  TextStyle(fontSize: 11.5, color: kMuted)),
          const SizedBox(height: 4),
          _select<int>(
            value: value,
            items: _attrValues,
            label: (e) => 'd$e',
            onChanged: onChanged,
          ),
          const SizedBox(height: 4),
          TextField(
            controller: bonusCtrl,
            textAlign: TextAlign.center,
            style:  TextStyle(fontSize: 12),
            decoration: InputDecoration(
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              hintText: '加成',
              hintStyle:  TextStyle(fontSize: 11, color: kFaint),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _classRow(int i) {
    final e = _classes[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: _select<String>(
              value: kClassNameList.contains(e.name) ? e.name : kClassNameList.first,
              items: kClassNameList,
              onChanged: (v) => setState(() => e.name = v),
            ),
          ),
          const SizedBox(width: 8),
          _tinyBtn('−', () {
            if (e.level > 1) setState(() => e.level -= 1);
          }),
          SizedBox(
            width: 34,
            child: Text(
              '${e.level}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          _tinyBtn('+', () {
            if (e.level < 10) setState(() => e.level += 1);
          }),
          const SizedBox(width: 4),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: _classes.length <= 1
                ? null
                : () => setState(() => _classes.removeAt(i)),
            icon: const Icon(Icons.close, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _tinyBtn(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: kSurfaceAlt,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _avatarRow() {
    final hasAvatar = _avatarBase64.isNotEmpty;
    ImageProvider? img;
    if (hasAvatar) {
      try {
        img = MemoryImage(base64Decode(_avatarBase64));
      } catch (_) {
        img = null;
      }
    }
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: kBg.withValues(alpha: 0.4),
            border: Border.all(color: kGold.withValues(alpha: 0.6), width: 1.4),
            image: img != null
                ? DecorationImage(image: img, fit: BoxFit.cover)
                : null,
          ),
          child: img == null
              ? Icon(Icons.person_outline, size: 30, color: kMuted)
              : null,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickAvatar,
                    icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                    label: Text(hasAvatar ? '更换头像' : '上传头像',
                        style: const TextStyle(fontSize: 13)),
                  ),
                  if (hasAvatar) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => setState(() => _avatarBase64 = ''),
                      child: Text('移除',
                          style: TextStyle(fontSize: 12.5, color: kDanger)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text('可选，从相册选图后裁剪为圆形头像',
                  style: TextStyle(fontSize: 11.5, color: kFaint)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickAvatar() async {
    final b64 = await pickAndCropAvatar(context);
    if (b64 != null && mounted) {
      setState(() => _avatarBase64 = b64);
    }
  }

  Widget _modRow(String label, int value, ValueChanged<int> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 12.5))),
          _tinyBtn('−', () => onChanged(value - 1)),
          SizedBox(
            width: 38,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
          ),
          _tinyBtn('+', () => onChanged(value + 1)),
        ],
      ),
    );
  }

  void _save() {
    final app = AppState.instance;
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请填写角色名')),
      );
      return;
    }
    if (_classes.isEmpty) return;
    // 属性只允许 1..10，防止导入/手改的越界值被原样写回
    _dex = _dex.clamp(1, 10);
    _ins = _ins.clamp(1, 10);
    _mig = _mig.clamp(1, 10);
    _wil = _wil.clamp(1, 10);
    final gold = int.tryParse(_gold.text.trim()) ?? 0;

    if (isEdit) {
      final c = widget.existing!;
      c
        ..name = name
        ..player = _player.text.trim()
        ..element = _element
        ..dex = _dex
        ..ins = _ins
        ..mig = _mig
        ..wil = _wil
        ..attrBonus = {
          'dex': _dexBonus.text.trim(),
          'ins': _insBonus.text.trim(),
          'mig': _migBonus.text.trim(),
          'wil': _wilBonus.text.trim(),
        }
        ..classes = _classes
        ..mods = _mods
        ..skills = _skills
        ..avatarBase64 = _avatarBase64
        ..gold = gold;
      app.clampAll(c);
      if (_isDefault) {
        app.setDefault(c.id);
      } else if (c.isDefault) {
        // 用户把"设为默认角色"关掉：确保至少保留一个默认角色，避免无默认
        final others =
            app.characters.where((x) => x.id != c.id).toList();
        if (others.isEmpty) {
          c.isDefault = true; // 唯一角色必须保持默认
          _isDefault = true;
        } else {
          c.isDefault = false;
          if (!others.any((x) => x.isDefault)) {
            others.first.isDefault = true;
          }
        }
      }
      app.touch();
    } else {
      final c = Character(
        id: newId(),
        name: name,
        player: _player.text.trim(),
        element: _element,
        classes: _classes,
        dex: _dex,
        ins: _ins,
        mig: _mig,
        wil: _wil,
        gold: gold,
        mods: _mods,
        skills: _skills,
        fateCur: 3,
        isDefault: _isDefault,
        avatarBase64: _avatarBase64,
        attrBonus: {
          'dex': _dexBonus.text.trim(),
          'ins': _insBonus.text.trim(),
          'mig': _migBonus.text.trim(),
          'wil': _wilBonus.text.trim(),
        },
      );
      final d = derive(c);
      c.hpCur = d.hpMax;
      c.mpCur = d.mpMax;
      c.supplyCur = d.supplyMax;
      app.addCharacter(c);
    }
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final c = widget.existing!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除角色卡', style: TextStyle(fontSize: 16)),
        content: Text('将永久删除「${c.name}」，无法撤销。建议先在设置里导出备份。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kDanger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    AppState.instance.remove(c);
    if (mounted) Navigator.pop(context);
  }
}
