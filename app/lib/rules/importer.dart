import 'dart:convert';

import 'classes.dart';
import 'models.dart';
import 'xp_table.dart';

class ImportResult {
  final Character? character;
  final List<String> errors;
  final List<String> warnings;

  const ImportResult({this.character, this.errors = const [], this.warnings = const []});

  bool get ok => character != null && errors.isEmpty;
}

/// 解析「角色导入模板」文本（与 docx 模板同一套格式）
ImportResult parseCharacterText(String raw) {
  final errors = <String>[];
  final warnings = <String>[];

  final lines = raw
      .split(RegExp(r'\r?\n'))
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  if (lines.isEmpty) {
    return const ImportResult(errors: ['内容为空']);
  }

  String section = 'base';
  final base = <String, String>{};
  final classes = <ClassLevel>[];
  final skills = <SkillEntry>[];
  final equipment = <EquipItem>[];
  final materials = <MaterialItem>[];
  final states = <StatusEffect>[];

  for (final line in lines) {
    // 分段标题： --- 技能 --- / 【技能】
    final lower = line.replaceAll(' ', '');
    if (lower.startsWith('---') || lower.startsWith('【') || lower.startsWith('===')) {
      final t = line.replaceAll(RegExp(r'[-—=【】\[\]]'), '').trim();
      if (t.contains('职业')) {
        section = 'class';
      } else if (t.contains('技能')) {
        section = 'skill';
      } else if (t.contains('装备')) {
        section = 'equip';
      } else if (t.contains('素材')) {
        section = 'material';
      } else if (t.contains('状态')) {
        section = 'state';
      } else if (t.contains('属性') || t.contains('资源') || t.contains('基础')) {
        section = 'base';
      }
      continue;
    }
    if (line.startsWith('#') || line.startsWith('星命物语')) continue;

    switch (section) {
      case 'base':
        final kv = _splitKV(line);
        if (kv != null) base[kv.$1] = kv.$2;
        break;
      case 'class':
        final kv = _splitKV(line);
        if (kv != null) {
          final lv = parseLooseInt(kv.$2);
          if (lv != null && lv > 0) {
            // 等级超过 10 视为脏数据，按 10 级计入（避免总等级/上限被无限放大）
            final capped = lv > 10 ? 10 : lv;
            if (lv > 10) {
              warnings.add('职业「${kv.$1}」等级 $lv 超过 10，已按 10 级计入');
            }
            classes.add(ClassLevel(kv.$1, capped));
          } else {
            warnings.add('职业「${kv.$1}」等级无法识别，已跳过');
          }
        }
        break;
      case 'skill':
        final p = _splitPipe(line);
        if (p.length >= 3) {
          final cls = p[0];
          final name = p[1];
          final lv = int.tryParse(p[2]) ?? 1;
          final exist = skills.indexWhere((e) => e.entry == name && e.className == cls);
          final move = p.length >= 4 && p[3].isNotEmpty
              ? Move(
                  name: p[3],
                  cost: p.length > 4 ? p[4] : '',
                  targets: p.length > 5 ? p[5] : '1',
                  element: p.length > 6 ? p[6] : '',
                  damage: p.length > 7 ? p[7] : '',
                  extra: p.length > 8 ? p[8] : '',
                )
              : null;
          if (exist >= 0) {
            skills[exist].entryLevel += lv;
            if (move != null) skills[exist].moves.add(move);
          } else {
            final sd = skillData(cls, name);
            final e = makeSkillEntryFromDb(cls, name, sd, lv);
            if (move != null) e.moves.add(move);
            skills.add(e);
          }
        } else if (p.length == 2) {
          // 只写「职业|技能名」时默认 1 级
          final sd = skillData(p[0], p[1]);
          skills.add(makeSkillEntryFromDb(p[0], p[1], sd, 1));
        }
        break;
      case 'equip':
        final p = _splitPipe(line);
        if (p.length >= 2) {
          equipment.add(EquipItem(
            slot: p[0].isEmpty ? '全身' : p[0],
            name: p[1],
            type: p.length > 2 && p[2].isNotEmpty ? p[2] : '武器',
            element: p.length > 3 ? p[3] : '',
            checkAttr: p.length > 4 ? _attrKeys(p[4]) : const [],
            damage: p.length > 5 ? p[5] : '',
            defMod: p.length > 6 ? (int.tryParse(p[6]) ?? 0) : 0,
            mdefMod: p.length > 7 ? (int.tryParse(p[7]) ?? 0) : 0,
            traits: p.length > 8 && p[8].isNotEmpty
                ? p[8].split(RegExp(r'[、,，/]')).map((e) => e.trim()).toList()
                : const [],
          ));
        }
        break;
      case 'material':
        final p = _splitPipe(line);
        if (p.isNotEmpty && p[0].isNotEmpty) {
          materials.add(MaterialItem(
            name: p[0],
            element: p.length > 1 ? p[1] : '',
            level: p.length > 2 ? (int.tryParse(p[2]) ?? 1) : 1,
            part: p.length > 3 ? p[3] : '',
            qty: p.length > 4 ? (int.tryParse(p[4]) ?? 1) : 1,
            tendency: p.length > 5 ? p[5] : '',
            type: p.length > 6 ? p[6] : '',
            value: p.length > 7 ? (int.tryParse(p[7]) ?? 0) : 0,
          ));
        }
        break;
      case 'state':
        final p = _splitPipe(line);
        if (p.isNotEmpty && p[0].isNotEmpty) {
          states.add(StatusEffect(
            name: p[0],
            kind: p.length > 1 && p[1].contains('增') ? 'buff' : 'debuff',
            value: p.length > 2 ? (int.tryParse(p[2]) ?? 0) : 0,
            max: p.length > 3 ? (int.tryParse(p[3]) ?? 100) : 100,
            step: p.length > 4 ? (int.tryParse(p[4]) ?? 10) : 10,
          ));
        }
        break;
    }
  }

  final name = base['名称'] ?? base['角色名'] ?? '';
  if (name.isEmpty) errors.add('缺少「名称」');
  if (classes.isEmpty) errors.add('至少填一个职业');

  if (errors.isNotEmpty) return ImportResult(errors: errors, warnings: warnings);

  int num(String key, int fallback) {
    final v = base[key];
    if (v == null) return fallback;
    return parseLooseInt(v) ?? fallback;
  }

  final c = Character(
    id: newId(),
    name: name,
    player: base['玩家'] ?? '',
    element: (base['系别'] ?? base['属性'] ?? '电').trim(),
    classes: classes,
    dex: num('敏捷', 8),
    ins: num('洞察', 8),
    mig: num('力量', 8),
    wil: num('意志', 8),
    gold: num('金币', 0),
    states: states.isEmpty
        ? [StatusEffect(name: '眩晕', value: 0, max: 100, step: 10)]
        : states,
    skills: skills,
    equipment: equipment,
    materials: materials,
    expInLevel: num('经验', 0),
  );

  // 资源与上限
  final level = c.totalLevel.clamp(0, kMaxLevel);
  c.expInLevel = num('经验', 0);
  c.expTotal = 0;
  for (var l = 5; l < level; l++) {
    c.expTotal += expToNextOf(l);
  }
  c.expTotal += c.expInLevel;

  c.hpCur = num('HP', 0);
  c.mpCur = num('MP', 0);
  c.supplyCur = num('物资点', 0);
  c.fateCur = num('物语点', 0);

  // 仅在完全没有 HP/MP 字段时才用默认值；合法的 0 血/0 蓝保持原样（濒死角色）
  if (base['HP'] == null) c.hpCur = 55;
  if (base['MP'] == null) c.mpCur = 85;

  final isDefault = (base['默认角色'] ?? base['默认'] ?? '').contains('是');
  if (isDefault) c.isDefault = true;

  return ImportResult(character: c, warnings: warnings);
}

SkillEntry makeSkillEntryFromDb(
    String className, String name, dynamic sd, int level) {
  return SkillEntry(
    className: className,
    entry: name,
    entryLevel: level,
    summary: sd?.summary ?? '',
    hpPerLv: sd?.hpPerLv ?? 0,
    mpPerLv: sd?.mpPerLv ?? 0,
    supplyFlat: sd?.supplyFlat ?? 0,
    defPerLv: sd?.defPerLv ?? 0,
    maxLearn: sd?.maxLearn ?? 10,
    checkAttr: const [],
    resistBy: '魔防',
  );
}

int expToNextOf(int level) => kExpToNext[level] ?? 0;

/// 宽松整数解析：处理全角负号、千分位逗号，取第一个带符号整数
/// （"1,270" → 1270；"55/60" → 55；"−3" → -3）。
int? parseLooseInt(String s) {
  final norm = s
      .replaceAll('−', '-')
      .replaceAll('－', '-')
      .replaceAll(',', '')
      .replaceAll('，', '');
  final m = RegExp(r'-?\d+').firstMatch(norm);
  if (m == null) return null;
  return int.tryParse(m.group(0)!);
}

(String, String)? _splitKV(String line) {
  final idx = line.indexOf(RegExp(r'[:：]'));
  if (idx <= 0) return null;
  final k = line.substring(0, idx).trim();
  final v = line.substring(idx + 1).trim();
  if (k.isEmpty) return null;
  return (k, v);
}

List<String> _splitPipe(String line) =>
    line.split('|').map((e) => e.trim()).toList();

List<String> _attrKeys(String s) {
  const map = {
    '敏捷': 'dex', '洞察': 'ins', '力量': 'mig', '意志': 'wil',
    'dex': 'dex', 'ins': 'ins', 'mig': 'mig', 'wil': 'wil',
  };
  final out = <String>[];
  for (final part in s.split(RegExp(r'[+＋、,，/]'))) {
    final k = map[part.trim()];
    if (k != null && !out.contains(k)) out.add(k);
  }
  return out;
}

/// 解析「角色卡 JSON 备份」文本（与导出备份同一套 schema），返回单张角色卡。
/// 兼容整包备份（取首张角色）与单角色导出。失败返回 null。
Character? parseCharacterJson(String raw) {
  try {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final list = (data['characters'] as List?) ?? [];
    if (list.isEmpty) return null;
    final c = Character.fromJson(list.first as Map<String, dynamic>);
    c.id = newId();
    c.isDefault = false;
    c.log = [];
    return c;
  } catch (_) {
    return null;
  }
}

/// 供文档说明使用：当前可选职业
List<String> importableClassNames() => kClassNameList;
