import 'derive.dart';
import 'models.dart';
import 'xp_table.dart';

/// 单职业等级上限
const int kMaxClassLevel = 10;

class LevelUpOutcome {
  final String className;
  final int oldLevel;
  final int newLevel;
  final int hpMaxBefore;
  final int hpMaxAfter;
  final int mpMaxBefore;
  final int mpMaxAfter;
  final String oldRank;
  final String newRank;
  final int expConsumed;
  final int expLeft;
  final int refilledTo;

  const LevelUpOutcome({
    required this.className,
    required this.oldLevel,
    required this.newLevel,
    required this.hpMaxBefore,
    required this.hpMaxAfter,
    required this.mpMaxBefore,
    required this.mpMaxAfter,
    required this.oldRank,
    required this.newRank,
    required this.expConsumed,
    required this.expLeft,
    required this.refilledTo,
  });

  int get hpDelta => hpMaxAfter - hpMaxBefore;
  int get mpDelta => mpMaxAfter - mpMaxBefore;
  bool get rankUp => oldRank != newRank;
}

/// 升级：消耗本级经验、给指定职业 +1 级、重算上限。
/// [refill] 为 true 时 HP/MP 按新上限回满。
LevelUpOutcome levelUp(Character c, String className, {bool refill = true}) {
  final before = derive(c);
  final need = before.expToNext;
  final oldLevel = before.totalLevel;

  final existing = c.classes.where((e) => e.name == className).toList();
  final capped = existing.isNotEmpty && existing.first.level >= kMaxClassLevel;
  final atTotalCap = oldLevel >= kMaxLevel;
  if (capped || atTotalCap || c.expInLevel < need) {
    // 无法升级（职业已精通 / 总等级到顶 / 经验不足）：不消耗、不改动
    return LevelUpOutcome(
      className: className,
      oldLevel: oldLevel,
      newLevel: oldLevel,
      hpMaxBefore: before.hpMax,
      hpMaxAfter: before.hpMax,
      mpMaxBefore: before.mpMax,
      mpMaxAfter: before.mpMax,
      oldRank: before.rank,
      newRank: before.rank,
      expConsumed: 0,
      expLeft: c.expInLevel,
      refilledTo: -1,
    );
  }

  if (existing.isEmpty) {
    c.classes.add(ClassLevel(className, 1));
  } else {
    existing.first.level += 1;
  }

  c.expInLevel -= need;
  if (c.expInLevel < 0) c.expInLevel = 0;

  final after = derive(c);
  var refilledTo = -1;
  if (refill) {
    c.hpCur = after.hpMax;
    c.mpCur = after.mpMax;
    refilledTo = after.hpMax;
  }

  c.log.add(LogEntry(
    id: newId(),
    at: DateTime.now().millisecondsSinceEpoch,
    target: 'level',
    delta: 1,
    before: oldLevel,
    after: after.totalLevel,
    note: '$className +1 级',
    locked: true,
  ));

  return LevelUpOutcome(
    className: className,
    oldLevel: oldLevel,
    newLevel: after.totalLevel,
    hpMaxBefore: before.hpMax,
    hpMaxAfter: after.hpMax,
    mpMaxBefore: before.mpMax,
    mpMaxAfter: after.mpMax,
    oldRank: before.rank,
    newRank: after.rank,
    expConsumed: need,
    expLeft: c.expInLevel,
    refilledTo: refilledTo,
  );
}

/// 给角色加经验（不自动升级，升级由玩家手动确认）
void addExp(Character c, int amount) {
  if (amount == 0) return;
  final before = c.expInLevel;
  c.expInLevel += amount;
  if (c.expInLevel < 0) c.expInLevel = 0;
  c.expTotal += (c.expInLevel - before);
  c.log.add(LogEntry(
    id: newId(),
    at: DateTime.now().millisecondsSinceEpoch,
    target: 'exp',
    delta: c.expInLevel - before,
    before: before,
    after: c.expInLevel,
  ));
}
