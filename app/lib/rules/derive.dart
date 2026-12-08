import 'dart:math' as math;

import 'classes.dart';
import 'models.dart';
import 'xp_table.dart';

class Derived {
  final int totalLevel;
  final int hpLevel; // 等级修正（村规：5 + (等级-5)*5）
  final int hpMax;
  final int mpMax;
  final int supplyMax;
  final int crisis;
  final int def;
  final int mdef;
  final int init;
  final int expToNext;
  final String rank;

  /// 职业免费增益 + 技能被动 的合计，用于界面解释
  final int bonusHp;
  final int bonusMp;
  final int bonusSupply;
  final int bonusDef;

  /// 可用技能点：总点数 = 角色等级，已用 = 各技能等级之和
  final int spTotal;
  final int spUsed;

  /// 临时加成（来自 AttrBuff）
  final int tempHp, tempMp, tempDef, tempMdef, tempInit;
  final Map<String, int> tempAttr;
  final int effDex, effIns, effMig, effWil;

  const Derived({
    required this.totalLevel,
    required this.hpLevel,
    required this.hpMax,
    required this.mpMax,
    required this.supplyMax,
    required this.crisis,
    required this.def,
    required this.mdef,
    required this.init,
    required this.expToNext,
    required this.rank,
    required this.bonusHp,
    required this.bonusMp,
    required this.bonusSupply,
    required this.bonusDef,
    required this.spTotal,
    required this.spUsed,
    required this.tempHp,
    required this.tempMp,
    required this.tempDef,
    required this.tempMdef,
    required this.tempInit,
    required this.tempAttr,
    required this.effDex,
    required this.effIns,
    required this.effMig,
    required this.effWil,
  });

  int get spFree => spTotal - spUsed < 0 ? 0 : spTotal - spUsed;
}

/// 村规：5 级时等级修正为 5，此后每级 +5。
int levelGrowth(int level) => math.max(0, (level - 4)) * 5;

int expToNextForLevel(int level) {
  if (level < 0) return 0;
  return kExpToNext[level] ?? 0;
}

String rankForLevel(int level) {
  for (final b in kRankBands) {
    final from = b[1] as int;
    final to = b[2] as int;
    if (level >= from && level <= to) return b[0] as String;
  }
  if (level < (kRankBands.first[1] as int)) return kRankBands.first[0] as String;
  return kRankBands.last[0] as String;
}

int skillLevelOf(SkillEntry s) => s.entryLevel <= 0 ? 0 : s.entryLevel;

Derived derive(Character c) {
  final lv = c.totalLevel.clamp(0, kMaxLevel);
  final growth = levelGrowth(lv);

  var classHp = 0, classMp = 0, classSupply = 0;
  for (final cl in c.classes) {
    if (cl.level <= 0) continue;
    final cd = classData(cl.name);
    if (cd == null) continue;
    classHp += cd.hp;
    classMp += cd.mp;
    classSupply += cd.supply;
  }

  var skHp = 0, skMp = 0, skSupply = 0, skDef = 0;
  for (final s in c.skills) {
    final lvl = skillLevelOf(s);
    skHp += s.hpPerLv * lvl;
    skMp += s.mpPerLv * lvl;
    skSupply += s.supplyFlat;
    skDef += s.defPerLv * lvl;
  }

  final bonusHp = classHp + skHp;
  final bonusMp = classMp + skMp;
  final bonusSupply = classSupply + skSupply;

  final spUsed = c.skills.fold<int>(0, (a, s) => a + s.entryLevel);

  var tHp = 0, tMp = 0, tDef = 0, tMdef = 0, tInit = 0;
  final tAttr = <String, int>{};
  for (final b in c.attrBuffs) {
    switch (b.target) {
      case 'hpMax':
        tHp += b.delta;
        break;
      case 'mpMax':
        tMp += b.delta;
        break;
      case 'def':
        tDef += b.delta;
        break;
      case 'mdef':
        tMdef += b.delta;
        break;
      case 'init':
        tInit += b.delta;
        break;
      default:
        tAttr[b.target] = (tAttr[b.target] ?? 0) + b.delta;
    }
  }
  final effDex = c.dex + (tAttr['dex'] ?? 0);
  final effIns = c.ins + (tAttr['ins'] ?? 0);
  final effMig = c.mig + (tAttr['mig'] ?? 0);
  final effWil = c.wil + (tAttr['wil'] ?? 0);

  // 注：临时属性加成不改变 HP / MP 上限（规则书），只影响物防魔防先攻
  final hpMax = 5 * c.mig +
      growth +
      c.mods.hpClass +
      c.mods.hpEquip +
      bonusHp +
      tHp;
  final mpMax = 5 * c.wil +
      growth +
      c.mods.mpClass +
      c.mods.mpEquip +
      bonusMp +
      tMp;
  final supplyMax = 6 + c.mods.supplyClass + c.mods.supplyEquip + bonusSupply;

  return Derived(
    totalLevel: lv,
    hpLevel: growth,
    hpMax: math.max(1, hpMax),
    mpMax: math.max(1, mpMax),
    supplyMax: math.max(0, supplyMax),
    crisis: math.max(1, hpMax) ~/ 2,
    def: effDex + c.mods.defEquip + c.equipDef + skDef + tDef,
    mdef: effIns + c.mods.mdefEquip + c.equipMdef + tMdef,
    init: effDex + c.mods.initEquip + tInit,
    expToNext: expToNextForLevel(lv),
    rank: rankForLevel(lv),
    bonusHp: bonusHp,
    bonusMp: bonusMp,
    bonusSupply: bonusSupply,
    bonusDef: skDef,
    spTotal: lv,
    spUsed: spUsed,
    tempHp: tHp,
    tempMp: tMp,
    tempDef: tDef,
    tempMdef: tMdef,
    tempInit: tInit,
    tempAttr: tAttr,
    effDex: effDex,
    effIns: effIns,
    effMig: effMig,
    effWil: effWil,
  );
}

/// 还差多少经验升级
int expRemaining(Character c) {
  final d = derive(c);
  final left = d.expToNext - c.expInLevel;
  return left < 0 ? 0 : left;
}

/// 当前经验还能连升几级
int pendingLevels(Character c) {
  var level = c.totalLevel;
  var exp = c.expInLevel;
  var count = 0;
  while (level < kMaxLevel) {
    final need = expToNextForLevel(level);
    if (need <= 0 || exp < need) break;
    exp -= need;
    level++;
    count++;
  }
  return count;
}

/// 累计经验（从 5 级起）
int cumulativeExp(int level, int expInLevel) {
  var sum = 0;
  for (var l = kMinLevel; l < level; l++) {
    sum += expToNextForLevel(l);
  }
  return sum + expInLevel;
}
