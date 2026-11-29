import 'damage.dart';
import 'models.dart';

/// 一条检定修正（来自已学技能）
class CheckMod {
  final String source; // 技能名 + 等级
  final int value;
  final String note; // 规则说明，如「魔法武器施法检定 +3×2」

  const CheckMod(this.source, this.value, this.note);
}

/// 一次检定的全部修正
class CheckResult {
  final List<CheckMod> parts;

  const CheckResult(this.parts);

  bool get isEmpty => parts.isEmpty;

  int get total => parts.fold<int>(0, (a, m) => a + m.value);

  /// 「魔法炮击 Lv3 +6」这样的短描述，用「 · 」拼接
  String get summary => parts.map((m) => '${m.source} ${_signed(m.value)}').join(' · ');

  static String _signed(int v) => v >= 0 ? '+$v' : '$v';
}

/// 已学某技能的总等级（同名条目相加）
int _learnedLevel(Character c, String entry) {
  var lv = 0;
  for (final s in c.skills) {
    if (s.entry == entry) lv += s.entryLevel;
  }
  return lv;
}

bool _isMagicWeapon(EquipItem e) =>
    e.name.contains('杖') ||
    e.name.contains('魔导') ||
    e.name.contains('法书') ||
    e.type.contains('魔法');

bool _isRangedWeapon(EquipItem e) {
  const keys = ['弓', '枪', '弩', '投', '铳', '镖'];
  return keys.any((k) => e.slot.contains(k) || e.name.contains(k));
}

bool _isMeleeWeapon(EquipItem e) =>
    !_isMagicWeapon(e) && !_isRangedWeapon(e);

/// 汇总这次检定能吃到的修正。
///
/// 目前按规则书实现的四条（其余技能是使用时的临时效果，不入自动修正）：
/// - 元素使「魔法炮击」：装备魔法类武器时，攻击性法术施法检定 +等级×2
/// - 博学家「集中心智」：洞察+洞察 的检定 +等级
/// - 神射手「远程武器精通」：远程武器命中检定 +等级
/// - 武器大师「近战武器精通」：近战武器命中检定 +等级
CheckResult checkMods({
  required Character c,
  required SkillEntry skill,
  required Move move,
}) {
  final parts = <CheckMod>[];
  final weapon = weaponOf(c);
  final weaponAtk = isWeaponAttack(skill, move);
  final attackSpell = isAttackSpell(skill, move);

  // 魔法炮击：魔法武器 + 攻击性法术
  final cannon = _learnedLevel(c, '魔法炮击');
  if (cannon > 0 &&
      attackSpell &&
      weapon != null &&
      _isMagicWeapon(weapon)) {
    parts.add(CheckMod(
      '魔法炮击 Lv$cannon',
      cannon * 2,
      '${weapon.name} 施法检定 +$cannon×2',
    ));
  }

  // 集中心智：洞察+洞察 的检定
  final focus = _learnedLevel(c, '集中心智');
  if (focus > 0 &&
      skill.checkAttr.length == 2 &&
      skill.checkAttr.every((k) => k == 'ins')) {
    parts.add(CheckMod('集中心智 Lv$focus', focus, '洞察检定 +$focus'));
  }

  if (weaponAtk && weapon != null) {
    // 远程武器精通
    final ranged = _learnedLevel(c, '远程武器精通');
    if (ranged > 0 && _isRangedWeapon(weapon)) {
      parts.add(CheckMod('远程武器精通 Lv$ranged', ranged, '远程命中 +$ranged'));
    }
    // 近战武器精通
    final melee = _learnedLevel(c, '近战武器精通');
    if (melee > 0 && _isMeleeWeapon(weapon)) {
      parts.add(CheckMod('近战武器精通 Lv$melee', melee, '近战命中 +$melee'));
    }
  }

  return CheckResult(parts);
}
