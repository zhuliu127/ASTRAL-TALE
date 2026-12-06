import 'dart:math';

import 'models.dart';

/// 单个属性骰 + 永久加成的掷骰结果
class AttrBonusRoll {
  final String attrKey; // dex / ins / mig / wil
  final int sides; // 属性骰面数（d6..d12）
  final int base; // 属性骰本身结果
  final List<int> bonusDice; // 加成骰子结果（如 D2 掷出的点数）
  final int bonusFlat; // 固定加值（如 +1）
  final String bonusExpr; // 原始表达式

  const AttrBonusRoll({
    required this.attrKey,
    required this.sides,
    required this.base,
    required this.bonusDice,
    required this.bonusFlat,
    required this.bonusExpr,
  });

  /// 该属性的最终结果（骰值 + 加成骰 + 固定加值）
  int get total =>
      base + bonusDice.fold<int>(0, (a, b) => a + b) + bonusFlat;

  String get _name => kAttrNames[attrKey] ?? attrKey;

  /// 用于展示的文本，例如「敏捷 d6 = 4，附加骰 3」/「意志 d8 = 5，固定 +1」
  String describe() {
    final parts = <String>['$_name d$sides = $base'];
    if (bonusDice.isNotEmpty) {
      final diceStr = bonusDice.map((e) => '$e').join('+');
      parts.add('附加骰 $diceStr');
    }
    if (bonusFlat != 0) {
      parts.add('固定 ${bonusFlat >= 0 ? '+' : ''}$bonusFlat');
    }
    return parts.join('，');
  }
}

class BonusTerm {
  final bool isDice;
  final int count; // 骰子个数
  final int sides; // 骰子面数
  final int value; // 固定值
  final int sign; // +1 / -1

  const BonusTerm({
    required this.isDice,
    this.count = 0,
    this.sides = 0,
    this.value = 0,
    this.sign = 1,
  });
}

/// 解析属性加成表达式。支持：
/// - 纯数字：如「1」「+1」→ 固定 +1
/// - 骰子：如「D2」「2D6」→ 额外骰
/// - 组合：如「D2+1」「2D6-1」「1+D4」
List<BonusTerm> parseAttrBonus(String raw) {
  final s = raw
      .trim()
      .toLowerCase()
      .replaceAll('−', '-')
      .replaceAll('＋', '+')
      .replaceAll(' ', '');
  if (s.isEmpty) return const [];
  final terms = <BonusTerm>[];
  final re = RegExp(r'[+-]?[^+-]+');
  for (final m in re.allMatches(s)) {
    var tok = m[0]!;
    var sign = 1;
    if (tok.startsWith('-')) {
      sign = -1;
      tok = tok.substring(1);
    } else if (tok.startsWith('+')) {
      tok = tok.substring(1);
    }
    if (tok.isEmpty) continue;
    final dm = RegExp(r'^(\d*)d(\d+)$').firstMatch(tok);
    if (dm != null) {
      final cnt = dm[1]!.isEmpty ? 1 : int.tryParse(dm[1]!) ?? 1;
      final sd = int.tryParse(dm[2]!) ?? 0;
      if (sd >= 2 && cnt > 0) {
        terms.add(BonusTerm(isDice: true, count: cnt, sides: sd, sign: sign));
      }
    } else {
      final n = int.tryParse(tok);
      if (n != null) {
        terms.add(BonusTerm(isDice: false, value: n, sign: sign));
      }
    }
  }
  return terms;
}

/// 掷一次「属性骰 + 永久加成」。
/// [sides] 为属性骰面数（如 6 → d6）；[bonus] 为加成表达式。
AttrBonusRoll rollAttr(String key, int sides, String bonus) {
  final rnd = Random();
  final safeSides = sides <= 0 ? 1 : sides;
  final base = rnd.nextInt(safeSides) + 1;
  final bonusDice = <int>[];
  var flat = 0;
  for (final t in parseAttrBonus(bonus)) {
    if (t.isDice) {
      for (var i = 0; i < t.count; i++) {
        bonusDice.add(t.sign * (rnd.nextInt(t.sides) + 1));
      }
    } else {
      flat += t.sign * t.value;
    }
  }
  return AttrBonusRoll(
    attrKey: key,
    sides: sides,
    base: base,
    bonusDice: bonusDice,
    bonusFlat: flat,
    bonusExpr: bonus,
  );
}
