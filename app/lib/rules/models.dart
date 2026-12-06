import 'dart:math';

import 'classes.dart';

String newId() {
  final r = Random();
  return '${DateTime.now().microsecondsSinceEpoch}-${r.nextInt(9999)}';
}

class ClassLevel {
  String name;
  int level;
  ClassLevel(this.name, this.level);

  Map<String, dynamic> toJson() => {'name': name, 'level': level};
  static ClassLevel fromJson(Map<String, dynamic> j) =>
      ClassLevel(j['name'] as String? ?? '元素使', (j['level'] as num?)?.toInt() ?? 1);
  ClassLevel clone() => ClassLevel(name, level);
}

class Mods {
  int hpEquip, hpClass, mpEquip, mpClass;
  int supplyEquip, supplyClass;
  int defEquip, mdefEquip, initEquip;

  Mods({
    this.hpEquip = 0,
    this.hpClass = 0,
    this.mpEquip = 0,
    this.mpClass = 0,
    this.supplyEquip = 0,
    this.supplyClass = 0,
    this.defEquip = 0,
    this.mdefEquip = 0,
    this.initEquip = 0,
  });

  Map<String, dynamic> toJson() => {
        'hpEquip': hpEquip,
        'hpClass': hpClass,
        'mpEquip': mpEquip,
        'mpClass': mpClass,
        'supplyEquip': supplyEquip,
        'supplyClass': supplyClass,
        'defEquip': defEquip,
        'mdefEquip': mdefEquip,
        'initEquip': initEquip,
      };

  static Mods fromJson(Map<String, dynamic> j) => Mods(
        hpEquip: (j['hpEquip'] as num?)?.toInt() ?? 0,
        hpClass: (j['hpClass'] as num?)?.toInt() ?? 0,
        mpEquip: (j['mpEquip'] as num?)?.toInt() ?? 0,
        mpClass: (j['mpClass'] as num?)?.toInt() ?? 0,
        supplyEquip: (j['supplyEquip'] as num?)?.toInt() ?? 0,
        supplyClass: (j['supplyClass'] as num?)?.toInt() ?? 0,
        defEquip: (j['defEquip'] as num?)?.toInt() ?? 0,
        mdefEquip: (j['mdefEquip'] as num?)?.toInt() ?? 0,
        initEquip: (j['initEquip'] as num?)?.toInt() ?? 0,
      );

  Mods clone() => Mods.fromJson(toJson());
}

class LogEntry {
  String id;
  int at;
  String target; // hp / mp / supply / fate / gold / stun / exp / level
  int delta;
  int before;
  int after;
  String note;
  String ref; // 关联对象（如状态 id）
  bool locked;

  LogEntry({
    required this.id,
    required this.at,
    required this.target,
    required this.delta,
    required this.before,
    required this.after,
    this.note = '',
    this.ref = '',
    this.locked = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'at': at,
        'target': target,
        'delta': delta,
        'before': before,
        'after': after,
        'note': note,
        'ref': ref,
        'locked': locked,
      };

  static LogEntry fromJson(Map<String, dynamic> j) => LogEntry(
        id: j['id'] as String? ?? newId(),
        at: (j['at'] as num?)?.toInt() ?? 0,
        target: j['target'] as String? ?? 'hp',
        delta: (j['delta'] as num?)?.toInt() ?? 0,
        before: (j['before'] as num?)?.toInt() ?? 0,
        after: (j['after'] as num?)?.toInt() ?? 0,
        note: j['note'] as String? ?? '',
        ref: j['ref'] as String? ?? '',
        locked: j['locked'] as bool? ?? false,
      );
}

/// 职业名单唯一来源是 classes.dart 的 [kClassNameList]（含“巡圣骑士”）。
/// 这里保留旧名以兼容既有引用，避免两处名单漂移导致下拉框崩溃。
const List<String> kClassNames = kClassNameList;

/// 负面状态（眩晕、动摇、中毒、虚弱…），满值可自动触发一次并清零
class StatusEffect {
  String id;
  String name;
  int value;
  int max;
  int step;
  bool autoClear;
  String kind; // debuff / buff

  StatusEffect({
    String? id,
    required this.name,
    this.value = 0,
    this.max = 100,
    this.step = 10,
    this.autoClear = true,
    this.kind = 'debuff',
  }) : id = id ?? newId();

  bool get isBuff => kind == 'buff';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'value': value,
        'max': max,
        'step': step,
        'autoClear': autoClear,
        'kind': kind,
      };

  static StatusEffect fromJson(Map<String, dynamic> j) => StatusEffect(
        id: j['id'] as String?,
        name: j['name'] as String? ?? '状态',
        value: (j['value'] as num?)?.toInt() ?? 0,
        max: (j['max'] as num?)?.toInt() ?? 100,
        step: (j['step'] as num?)?.toInt() ?? 10,
        autoClear: j['autoClear'] as bool? ?? true,
        kind: j['kind'] as String? ?? 'debuff',
      );

  StatusEffect clone() => StatusEffect.fromJson(toJson());
}

/// 属性的临时加成（如「祝福：HP上限+10」「加速：先攻+2」）
class AttrBuff {
  String id;
  String name;
  String target; // hpMax / mpMax / def / mdef / init / dex / ins / mig / wil
  int delta;

  AttrBuff({
    String? id,
    required this.name,
    required this.target,
    this.delta = 1,
  }) : id = id ?? newId();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'target': target,
        'delta': delta,
      };

  static AttrBuff fromJson(Map<String, dynamic> j) => AttrBuff(
        id: j['id'] as String?,
        name: j['name'] as String? ?? '临时加成',
        target: j['target'] as String? ?? 'hpMax',
        delta: (j['delta'] as num?)?.toInt() ?? 0,
      );

  AttrBuff clone() => AttrBuff.fromJson(toJson());
}

const Map<String, String> kBuffTargets = {
  'hpMax': 'HP 上限',
  'mpMax': 'MP 上限',
  'def': '物防',
  'mdef': '魔防',
  'init': '先攻',
  'dex': '敏捷',
  'ins': '洞察',
  'mig': '力量',
  'wil': '意志',
};

const List<String> kBuffPresets = [
  '攻击强化', '防御强化', '加速', '祝福', '护盾', '力量增幅', '精神增幅', '专注',
];

const List<String> kDebuffPresets = [
  '眩晕', '动摇', '中毒', '虚弱', '迟缓', '激怒', '失明', '沉默',
];

const List<String> kStatusPresets = [
  '眩晕', '动摇', '中毒', '虚弱', '迟缓', '激怒', '失明', '沉默',
];

const List<String> kElements = [
  '冰', '龙', '光', '幻化', '美食', '萌', '机械', '恶魔', '暗', '超能',
  '武', '火', '草', '水', '电', '土', '飞行', '战神', '普通', '风',
];

const Map<String, String> kAttrNames = {
  'dex': '敏捷',
  'ins': '洞察',
  'mig': '力量',
  'wil': '意志',
};

// ---------------- 技能 ----------------

class Move {
  String name;
  int moveLevel;
  String cost;
  String targets;
  String element;
  String damage;
  String extra;
  String note;

  Move({
    required this.name,
    this.moveLevel = 1,
    this.cost = '',
    this.targets = '1',
    this.element = '',
    this.damage = '',
    this.extra = '',
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'moveLevel': moveLevel,
        'cost': cost,
        'targets': targets,
        'element': element,
        'damage': damage,
        'extra': extra,
        'note': note,
      };

  static Move fromJson(Map<String, dynamic> j) => Move(
        name: j['name'] as String? ?? '招式',
        moveLevel: (j['moveLevel'] as num?)?.toInt() ?? 1,
        cost: j['cost'] as String? ?? '',
        targets: j['targets'] as String? ?? '1',
        element: j['element'] as String? ?? '',
        damage: j['damage'] as String? ?? '',
        extra: j['extra'] as String? ?? '',
        note: j['note'] as String? ?? '',
      );

  Move clone() => Move.fromJson(toJson());
}

class SkillEntry {
  String id;
  String className;
  String entry; // 元素魔法 / 谴责
  int entryLevel;
  List<String> checkAttr;
  String resistBy; // 敌人抵抗：魔防 / 物防 / 洞察+意志
  String passive;
  int passiveValue;
  String summary;
  int hpPerLv;
  int mpPerLv;
  int supplyFlat;
  int defPerLv;
  int maxLearn;
  List<Move> moves;

  SkillEntry({
    String? id,
    required this.className,
    required this.entry,
    this.entryLevel = 1,
    List<String>? checkAttr,
    this.resistBy = '魔防',
    this.passive = '',
    this.passiveValue = 0,
    this.summary = '',
    this.hpPerLv = 0,
    this.mpPerLv = 0,
    this.supplyFlat = 0,
    this.defPerLv = 0,
    this.maxLearn = 1,
    List<Move>? moves,
  })  : id = id ?? newId(),
        checkAttr = checkAttr ?? [],
        moves = moves ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'className': className,
        'entry': entry,
        'entryLevel': entryLevel,
        'checkAttr': checkAttr,
        'resistBy': resistBy,
        'passive': passive,
        'passiveValue': passiveValue,
        'summary': summary,
        'hpPerLv': hpPerLv,
        'mpPerLv': mpPerLv,
        'supplyFlat': supplyFlat,
        'defPerLv': defPerLv,
        'maxLearn': maxLearn,
        'moves': moves.map((e) => e.toJson()).toList(),
      };

  static SkillEntry fromJson(Map<String, dynamic> j) => SkillEntry(
        id: j['id'] as String?,
        className: j['className'] as String? ?? '',
        entry: j['entry'] as String? ?? '技能',
        entryLevel: (j['entryLevel'] as num?)?.toInt() ?? 1,
        checkAttr: ((j['checkAttr'] as List?) ?? []).map((e) => '$e').toList(),
        resistBy: j['resistBy'] as String? ?? '魔防',
        passive: j['passive'] as String? ?? '',
        passiveValue: (j['passiveValue'] as num?)?.toInt() ?? 0,
        summary: j['summary'] as String? ?? '',
        hpPerLv: (j['hpPerLv'] as num?)?.toInt() ?? 0,
        mpPerLv: (j['mpPerLv'] as num?)?.toInt() ?? 0,
        supplyFlat: (j['supplyFlat'] as num?)?.toInt() ?? 0,
        defPerLv: (j['defPerLv'] as num?)?.toInt() ?? 0,
        maxLearn: (j['maxLearn'] as num?)?.toInt() ?? 1,
        moves: ((j['moves'] as List?) ?? [])
            .map((e) => Move.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  SkillEntry clone() => SkillEntry.fromJson(toJson());
}

// ---------------- 装备 ----------------

class EquipItem {
  String id;
  String slot;
  String name;
  String type; // 武器 / 防具 / 首饰
  String element;
  List<String> checkAttr;
  String damage;
  List<String> traits;
  String other;
  int defMod;
  int mdefMod;

  EquipItem({
    String? id,
    this.slot = '全身',
    this.name = '',
    this.type = '防具',
    this.element = '',
    List<String>? checkAttr,
    this.damage = '',
    List<String>? traits,
    this.other = '',
    this.defMod = 0,
    this.mdefMod = 0,
  })  : id = id ?? newId(),
        checkAttr = checkAttr ?? [],
        traits = traits ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'slot': slot,
        'name': name,
        'type': type,
        'element': element,
        'checkAttr': checkAttr,
        'damage': damage,
        'traits': traits,
        'other': other,
        'defMod': defMod,
        'mdefMod': mdefMod,
      };

  static EquipItem fromJson(Map<String, dynamic> j) => EquipItem(
        id: j['id'] as String?,
        slot: j['slot'] as String? ?? '',
        name: j['name'] as String? ?? '',
        type: j['type'] as String? ?? '防具',
        element: j['element'] as String? ?? '',
        checkAttr: ((j['checkAttr'] as List?) ?? []).map((e) => '$e').toList(),
        damage: j['damage'] as String? ?? '',
        traits: ((j['traits'] as List?) ?? []).map((e) => '$e').toList(),
        other: j['other'] as String? ?? '',
        defMod: (j['defMod'] as num?)?.toInt() ?? 0,
        mdefMod: (j['mdefMod'] as num?)?.toInt() ?? 0,
      );

  EquipItem clone() => EquipItem.fromJson(toJson());
}

const List<String> kSlots = [
  '单手-武器', '双手-武器', '双手-法杖', '副手-盾牌',
  '头部', '全身', '手镯/耳环', '项链', '指环1', '指环2',
];

// ---------------- 素材 ----------------

class MaterialItem {
  String id;
  String name;
  String element;
  int level;
  String part;
  int qty;
  String tendency;
  String type;
  int value;

  MaterialItem({
    String? id,
    this.name = '',
    this.element = '',
    this.level = 1,
    this.part = '',
    this.qty = 1,
    this.tendency = '',
    this.type = '',
    this.value = 0,
  }) : id = id ?? newId();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'element': element,
        'level': level,
        'part': part,
        'qty': qty,
        'tendency': tendency,
        'type': type,
        'value': value,
      };

  static MaterialItem fromJson(Map<String, dynamic> j) => MaterialItem(
        id: j['id'] as String?,
        name: j['name'] as String? ?? '',
        element: j['element'] as String? ?? '',
        level: (j['level'] as num?)?.toInt() ?? 1,
        part: j['part'] as String? ?? '',
        qty: (j['qty'] as num?)?.toInt() ?? 1,
        tendency: j['tendency'] as String? ?? '',
        type: j['type'] as String? ?? '',
        value: (j['value'] as num?)?.toInt() ?? 0,
      );

  MaterialItem clone() => MaterialItem.fromJson(toJson());
}

// ---------------- 角色 ----------------

class Character {
  String id;
  String name;
  String player;
  String element;
  bool isDefault;
  List<ClassLevel> classes;
  int dex, ins, mig, wil;
  int hpCur, mpCur, supplyCur, fateCur;
  int gold;
  List<StatusEffect> states;
  List<AttrBuff> attrBuffs;
  Mods mods;
  int expInLevel;
  int expTotal;
  List<LogEntry> log;
  List<SkillEntry> skills;
  List<EquipItem> equipment;
  List<MaterialItem> materials;
  /// 永久属性加成（游戏过程中获得的属性骰额外加成）。
  /// 键为 dex/ins/mig/wil，值为表达式：纯数字如「1」(+1) 或骰子如「D2」「2D6」(额外骰)。
  Map<String, String> attrBonus;

  /// 圆形头像的 base64 PNG（已裁剪为正方形，约 256px）。空字符串表示未设置。
  String avatarBase64;

  Character({
    required this.id,
    required this.name,
    this.player = '',
    this.element = '电',
    this.isDefault = false,
    required this.classes,
    this.dex = 8,
    this.ins = 8,
    this.mig = 8,
    this.wil = 8,
    this.hpCur = 0,
    this.mpCur = 0,
    this.supplyCur = 0,
    this.fateCur = 0,
    this.gold = 0,
    List<StatusEffect>? states,
    List<AttrBuff>? attrBuffs,
    Mods? mods,
    this.expInLevel = 0,
    this.expTotal = 0,
    List<LogEntry>? log,
    List<SkillEntry>? skills,
    List<EquipItem>? equipment,
    List<MaterialItem>? materials,
    Map<String, String>? attrBonus,
    this.avatarBase64 = '',
  })  : mods = mods ?? Mods(),
        log = log ?? [],
        skills = skills ?? [],
        equipment = equipment ?? [],
        materials = materials ?? [],
        states = states ?? [StatusEffect(name: '眩晕', value: 0, max: 100, step: 10)],
        attrBuffs = attrBuffs ?? [],
        attrBonus = attrBonus ??
            {'dex': '', 'ins': '', 'mig': '', 'wil': ''};

  int get totalLevel => classes.fold(0, (a, b) => a + b.level);

  int get equipDef => equipment.fold(0, (a, e) => a + e.defMod);
  int get equipMdef => equipment.fold(0, (a, e) => a + e.mdefMod);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'player': player,
        'element': element,
        'isDefault': isDefault,
        'classes': classes.map((e) => e.toJson()).toList(),
        'dex': dex,
        'ins': ins,
        'mig': mig,
        'wil': wil,
        'hpCur': hpCur,
        'mpCur': mpCur,
        'supplyCur': supplyCur,
        'fateCur': fateCur,
        'gold': gold,
        'avatarBase64': avatarBase64,
        'states': states.map((e) => e.toJson()).toList(),
        'attrBuffs': attrBuffs.map((e) => e.toJson()).toList(),
        'attrBonus': attrBonus,
        'mods': mods.toJson(),
        'expInLevel': expInLevel,
        'expTotal': expTotal,
        'log': log.map((e) => e.toJson()).toList(),
        'skills': skills.map((e) => e.toJson()).toList(),
        'equipment': equipment.map((e) => e.toJson()).toList(),
        'materials': materials.map((e) => e.toJson()).toList(),
      };

  static Character fromJson(Map<String, dynamic> j) {
    final rawBonus = (j['attrBonus'] as Map?)?.cast<String, dynamic>() ?? {};
    String bonusOf(String k) => rawBonus[k]?.toString() ?? '';
    return Character(
        id: j['id'] as String? ?? newId(),
        name: j['name'] as String? ?? '新角色',
        player: j['player'] as String? ?? '',
        element: j['element'] as String? ?? '电',
        isDefault: j['isDefault'] as bool? ?? false,
        classes: ((j['classes'] as List?) ?? [])
            .map((e) => ClassLevel.fromJson(e as Map<String, dynamic>))
            .toList(),
        dex: (j['dex'] as num?)?.toInt() ?? 8,
        ins: (j['ins'] as num?)?.toInt() ?? 8,
        mig: (j['mig'] as num?)?.toInt() ?? 8,
        wil: (j['wil'] as num?)?.toInt() ?? 8,
        hpCur: (j['hpCur'] as num?)?.toInt() ?? 0,
        mpCur: (j['mpCur'] as num?)?.toInt() ?? 0,
        supplyCur: (j['supplyCur'] as num?)?.toInt() ?? 0,
        fateCur: (j['fateCur'] as num?)?.toInt() ?? 0,
        gold: (j['gold'] as num?)?.toInt() ?? 0,
        avatarBase64: j['avatarBase64'] as String? ?? '',
        states: _statesFromJson(j),
        attrBuffs: ((j['attrBuffs'] as List?) ?? [])
            .map((e) => AttrBuff.fromJson(e as Map<String, dynamic>))
            .toList(),
        mods: Mods.fromJson((j['mods'] as Map?)?.cast<String, dynamic>() ?? {}),
        expInLevel: (j['expInLevel'] as num?)?.toInt() ?? 0,
        expTotal: (j['expTotal'] as num?)?.toInt() ?? 0,
        log: ((j['log'] as List?) ?? [])
            .map((e) => LogEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        skills: ((j['skills'] as List?) ?? [])
            .map((e) => SkillEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        equipment: ((j['equipment'] as List?) ?? [])
            .map((e) => EquipItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        materials: ((j['materials'] as List?) ?? [])
            .map((e) => MaterialItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        attrBonus: {
          'dex': bonusOf('dex'),
          'ins': bonusOf('ins'),
          'mig': bonusOf('mig'),
          'wil': bonusOf('wil'),
        });
  }

  static List<StatusEffect> _statesFromJson(Map<String, dynamic> j) {
    final raw = (j['states'] as List?) ?? [];
    if (raw.isNotEmpty) {
      return raw
          .map((e) => StatusEffect.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    // 兼容旧存档：stun / stunMax
    if (j.containsKey('stun') || j.containsKey('stunMax')) {
      return [
        StatusEffect(
          name: '眩晕',
          value: (j['stun'] as num?)?.toInt() ?? 0,
          max: (j['stunMax'] as num?)?.toInt() ?? 100,
          step: 10,
        )
      ];
    }
    return [StatusEffect(name: '眩晕', value: 0, max: 100, step: 10)];
  }

  StatusEffect? stateByName(String name) {
    for (final s in states) {
      if (s.name == name) return s;
    }
    return null;
  }

  Character deepCopy({String? newName}) {
    final c = Character.fromJson(toJson())
      ..id = newId()
      ..name = newName ?? '$name 副本'
      ..isDefault = false
      ..log = [];
    return c;
  }
}
