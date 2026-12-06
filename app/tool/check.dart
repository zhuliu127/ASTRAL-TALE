// ignore_for_file: avoid_print
// 金标准校验：dart run tool/check.dart
import 'dart:io';

import 'package:fu_card/rules/seed.dart';
import 'package:fu_card/rules/derive.dart';
import 'package:fu_card/rules/models.dart';
import 'package:fu_card/rules/levelup.dart';
import 'package:fu_card/rules/checkmod.dart';
import 'package:fu_card/rules/damage.dart';

var failed = 0;

void expect(String label, Object actual, Object expected) {
  final ok = actual == expected;
  if (!ok) failed++;
  print('${ok ? 'OK  ' : 'FAIL'} $label = $actual${ok ? '' : ' (期望 $expected)'}');
}

void main() {
  final kane = seedKane();
  final d = derive(kane);
  print('--- 凯恩金标准 ---');
  expect('总等级', d.totalLevel, 8);
  expect('等级修正', d.hpLevel, 20);
  expect('HP上限', d.hpMax, 55);
  expect('HP当前', kane.hpCur, 55);
  expect('MP上限', d.mpMax, 83);
  expect('MP当前', kane.mpCur, 83);
  expect('物资上限', d.supplyMax, 8);
  expect('物资当前', kane.supplyCur, 8);
  expect('物防', d.def, 8);
  expect('魔防', d.mdef, 13);
  expect('先攻', d.init, 6);
  expect('危机值', d.crisis, 27);
  expect('品阶', d.rank, '铜');
  expect('升级所需', d.expToNext, 80);
  expect('累计经验', cumulativeExp(d.totalLevel, kane.expInLevel), 114);
  expect('技能点已用', d.spUsed, 8);
  expect('技能点可用', d.spFree, 0);
  expect('职业增益 MP', d.bonusMp, 10);
  expect('职业增益 物资', d.bonusSupply, 2);
  expect('状态数量', kane.states.length, 1);

  print('--- 升级：+36 经验后 8→9 ---');
  final c = seedKane();
  addExp(c, 36);
  expect('本级经验', c.expInLevel, 80);
  expect('可升级数', pendingLevels(c), 1);
  final out = levelUp(c, '元素使', refill: true);
  expect('新等级', out.newLevel, 9);
  expect('HP上限', out.hpMaxAfter, 60);
  expect('MP上限', out.mpMaxAfter, 88);
  expect('剩余经验', c.expInLevel, 0);
  expect('品阶', derive(c).rank, '铜');
  expect('HP回满', c.hpCur, 60);

  print('--- 5 级新建角色 ---');
  final nu = seedKane()
    ..classes = [ClassLevel('守护者', 3), ClassLevel('旅人', 2)]
    ..mig = 8
    ..wil = 6
    ..mods = Mods();
  final nd = derive(nu);
  expect('等级修正', nd.hpLevel, 5);
  // 守护者免费增益 +5 HP
  expect('HP上限', nd.hpMax, 50);

  print('--- 伤害计算 ---');
  final staff = kane.equipment.firstWhere((e) => e.type == '武器');
  expect('武器', staff.name, '神罚之杖（+4）');
  expect('武器基础', damageFlatOf(staff.damage), 15);
  expect('武器附加低值', weaponLowFlatOf(staff.traits), 20);

  final magic = kane.skills.firstWhere((e) => e.entry == '元素魔法');
  final thunder = magic.moves.firstWhere((e) => e.name == '雷霆击');
  final d1 = calcDamage(c: kane, skill: magic, move: thunder, rolls: [7, 9])!;
  expect('雷霆击 伤害', d1.damage, 61);
  expect('雷霆击 克制', d1.weak, 91);
  expect('雷霆击 被克制', d1.resisted, 30);
  expect('雷霆击 构成', d1.formula, '高值 9 + 技能 +25 + 武器附加 7 + 20');

  final d2 = calcDamage(c: kane, skill: magic, move: thunder, rolls: [8, 8])!;
  expect('大成功', d2.crit, true);
  expect('大成功 伤害', d2.damage, 122);
  expect('大成功 克制', d2.weak, 183);
  expect('大成功 被克制', d2.resisted, 61);

  final basic = kane.skills.firstWhere((e) => e.entry == '普通攻击');
  final d3 = calcDamage(c: kane, skill: basic, move: basic.moves.first, rolls: [7, 9])!;
  expect('普攻 伤害', d3.damage, 24); // 9 + 15，不含附加低值
  expect('普攻 克制', d3.weak, 36);
  expect('普攻 被克制', d3.resisted, 12);

  print('--- 检定修正 ---');
  final shield = magic.moves.firstWhere((e) => e.name == '元素屏障');
  final cm = checkMods(c: kane, skill: magic, move: thunder);
  expect('修正合计', cm.total, 6);
  expect('修正来源', cm.parts.first.source, '魔法炮击 Lv3');
  expect('最终检定值', 6 + 3 + cm.total, 15);
  expect('元素屏障吃不到魔法炮击',
      checkMods(c: kane, skill: magic, move: shield).total, 0);
  expect('普攻吃不到魔法炮击',
      checkMods(c: kane, skill: basic, move: basic.moves.first).total, 0);

  expect('非伤害招式',
      calcDamage(c: kane, skill: magic, move: shield, rolls: [7, 9]) == null, true);

  if (failed > 0) {
    print('\n失败 $failed 项');
    exit(1);
  }
  print('\n全部通过');
}
