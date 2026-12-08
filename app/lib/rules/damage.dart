import 'dart:math' as math;

import 'models.dart';

/// 一次攻击的伤害拆解（规则书 p.150 破坏计算）
///
/// 伤害 = 高值 + 招式固定加值 + 武器基础（仅普攻）+ 武器「附加低值+N」（低值 + N）
/// 大成功（两颗骰都 ≥6 且相等）时整份伤害 ×2
class DamageResult {
  final int high;
  final int low;
  final int moveFlat;
  final int weaponFlat;
  final int lowFlat;
  final bool crit;
  final bool isWeaponAttack;
  final String weaponName;

  const DamageResult({
    required this.high,
    required this.low,
    required this.moveFlat,
    required this.weaponFlat,
    required this.lowFlat,
    required this.crit,
    required this.isWeaponAttack,
    this.weaponName = '',
  });

  /// 大成功前的伤害
  int get base => high + moveFlat + weaponFlat + (lowFlat > 0 ? low + lowFlat : 0);

  /// 最终伤害（含大成功 ×2）
  int get damage => crit ? base * 2 : base;

  /// 克制（×1.5，向下取整）
  int get weak => damage * 3 ~/ 2;

  /// 被克制（×0.5，向下取整）
  int get resisted => damage ~/ 2;

  /// 伤害构成说明，例如「高值 9 + 技能 25 + 武器附加 27（低值 7 + 20）」
  String get formula {
    final parts = <String>['高值 $high'];
    if (moveFlat != 0) parts.add('技能 ${_signed(moveFlat)}');
    if (weaponFlat != 0) parts.add('武器 ${_signed(weaponFlat)}');
    if (lowFlat > 0) parts.add('武器附加 $low + $lowFlat');
    return parts.join(' + ');
  }

  static String _signed(int v) => v >= 0 ? '+$v' : '$v';
}

/// 从「【高值】+25」「高值+15」「高值+10」这类文本里取固定加值
int damageFlatOf(String text) {
  final m = RegExp(r'\+\s*(\d+)').firstMatch(text);
  if (m != null) return int.parse(m.group(1)!);
  return 0;
}

/// 武器「附加低值+N」里的固定部分
int weaponLowFlatOf(List<String> traits) {
  var total = 0;
  for (final t in traits) {
    final m = RegExp(r'附加低值\s*[+＋]\s*(\d+)').firstMatch(t);
    if (m != null) total += int.parse(m.group(1)!);
  }
  return total;
}

/// 取当前武器（第一个类型含「武器」或部位含「武器/法杖/弓/枪」的装备）
EquipItem? weaponOf(Character c) {
  for (final e in c.equipment) {
    if (e.type.contains('武器')) return e;
  }
  for (final e in c.equipment) {
    if (e.slot.contains('武器') || e.slot.contains('法杖')) return e;
  }
  return null;
}

/// 大成功判定：两颗（或以上）检定骰都 ≥6 且数值相同
bool isCritical(List<int> rolls) {
  if (rolls.length < 2) return false;
  final first = rolls.first;
  if (first < 6) return false;
  return rolls.every((r) => r == first);
}

/// 是否为「用武器打」的招式（普通攻击）
bool isWeaponAttack(SkillEntry skill, Move move) =>
    skill.entry == '普通攻击' ||
    skill.className == '普通攻击' ||
    move.name == '普通攻击';

/// 是否为攻击性法术（有骰子伤害、但不是武器攻击）
bool isAttackSpell(SkillEntry skill, Move move) =>
    !isWeaponAttack(skill, move) && damageFlatOf(move.damage) > 0;

/// 计算一次攻击的伤害；不是伤害型招式时返回 null
DamageResult? calcDamage({
  required Character c,
  required SkillEntry skill,
  required Move move,
  required List<int> rolls,
}) {
  if (rolls.isEmpty) return null;
  final high = rolls.reduce(math.max);
  final low = rolls.reduce(math.min);

  final weaponAtk = isWeaponAttack(skill, move);

  final weapon = weaponOf(c);
  final moveFlat = damageFlatOf(move.damage);
  final weaponFlat =
      weaponAtk && weapon != null ? damageFlatOf(weapon.damage) : 0;

  // 不是伤害型招式（伤害填 / 或 0，如「元素屏障」「谴责」）
  if (!weaponAtk && moveFlat == 0) return null;
  if (weaponAtk && weaponFlat == 0 && moveFlat == 0) return null;

  // 既有规则（并有测试锁定）：法术伤害吃武器「附加低值+N」（低值 + N）；
  // 普通攻击只吃武器基础伤害（高值+15），不叠加附加低值
  final lowFlat =
      (weapon == null || weaponAtk) ? 0 : weaponLowFlatOf(weapon.traits);

  return DamageResult(
    high: high,
    low: low,
    moveFlat: weaponAtk ? 0 : moveFlat,
    weaponFlat: weaponFlat,
    lowFlat: lowFlat,
    crit: isCritical(rolls),
    isWeaponAttack: weaponAtk,
    weaponName: weapon?.name ?? '',
  );
}
