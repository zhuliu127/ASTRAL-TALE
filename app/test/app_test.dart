import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fu_card/main.dart';
import 'package:fu_card/repo/store.dart';
import 'package:fu_card/rules/derive.dart';
import 'package:fu_card/rules/classes.dart';
import 'package:fu_card/rules/checkmod.dart';
import 'package:fu_card/rules/damage.dart';
import 'package:fu_card/rules/backup_data.dart';
import 'dart:convert';
import 'package:fu_card/rules/importer.dart';
import 'package:fu_card/rules/libraries.dart';
import 'package:fu_card/rules/spells.dart';
import 'package:fu_card/ui/skill_tab.dart';
import 'package:fu_card/rules/models.dart';
import 'package:fu_card/rules/attr_dice.dart';
import 'package:fu_card/ui/pickers.dart';

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2280);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  AppState.instance.testMode = true;
  await AppState.instance.load();
  await tester.pumpWidget(const FuApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('首屏进入默认角色面板且关键数值正确', (tester) async {
    await pumpApp(tester);

    expect(find.text('凯恩·洛伦'), findsOneWidget);
    expect(find.text('55'), findsWidgets);
    expect(find.text('83'), findsWidgets);
    expect(find.textContaining('Lv 8'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('步进按钮改 HP 且有上限截断', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;

    await tester.tap(find.text('-5').first);
    await tester.pumpAndSettle();
    expect(c.hpCur, 50);

    await tester.tap(find.text('+10').first);
    await tester.pumpAndSettle();
    expect(c.hpCur, 55); // 50 + 10 截断到 55

    await tester.tap(find.text('-1').first);
    await tester.pumpAndSettle();
    expect(c.hpCur, 54);

    expect(c.log.length, greaterThanOrEqualTo(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('切换到记录页可以看到流水', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    await tester.tap(find.text('-5').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('记录'));
    await tester.pumpAndSettle();
    expect(find.text('数值变动'), findsOneWidget);
    expect(find.text('55 → 50'), findsOneWidget);
    expect(c.hpCur, 50);
    expect(tester.takeException(), isNull);
  });

  testWidgets('切换到角色页可以新建角色', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('角色'));
    await tester.pumpAndSettle();
    expect(find.text('新角色'), findsOneWidget);

    await tester.tap(find.text('新角色'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('新建角色（手填）'));
    await tester.pumpAndSettle();
    expect(find.text('新建角色'), findsWidgets);
    // 头像上传区加高了表单，「总等级」下移，滚动一下再断言
    await tester.drag(find.byType(ListView).first, const Offset(0, -260));
    await tester.pumpAndSettle();
    expect(find.textContaining('总等级'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('升级流程把 7 级推到 8 级并提升上限', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    expect(derive(c).totalLevel, 8);

    // 直接给够经验（等价于面板上"录入经验"）
    c.expInLevel = 80;
    AppState.instance.touch();
    await tester.pumpAndSettle();

    final upBtn = find.text('升级');
    await tester.scrollUntilVisible(
      upBtn,
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(upBtn);
    await tester.pumpAndSettle();
    expect(find.text('① 升级哪个职业'), findsOneWidget);

    await tester.tap(find.textContaining('确认升级'));
    await tester.pumpAndSettle();

    expect(derive(c).totalLevel, 9);
    expect(derive(c).hpMax, 60);
    expect(derive(c).mpMax, 88);
    expect(tester.takeException(), isNull);
  });

  testWidgets('眩晕值 +10 达上限触发一次眩晕并清零', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    final stun = c.states.first;
    stun.value = 90;
    AppState.instance.touch();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(ValueKey('state_up_${stun.id}')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('state_up_${stun.id}')));
    await tester.pumpAndSettle();
    expect(stun.value, 0);
    expect(c.log.last.note.contains('眩晕'), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('眩晕值上限可改并影响截断', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    final stun = c.states.first;
    stun.max = 40;
    AppState.instance.touch();
    await tester.pumpAndSettle();
    stun.value = 30;
    AppState.instance.touch();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(ValueKey('state_up_${stun.id}')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('state_up_${stun.id}')));
    await tester.pumpAndSettle();
    expect(stun.value, 0);
    expect(stun.max, 40);
  });

  testWidgets('金币 +/- 生效并记录', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    expect(c.gold, 1270);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('gold_up')),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('gold_up')));
    await tester.pumpAndSettle();
    expect(c.gold, 1370);
    await tester.tap(find.byKey(const ValueKey('gold_down')));
    await tester.pumpAndSettle();
    expect(c.gold, 1270);
  });

  testWidgets('资料页可切换技能/装备/素材/克制', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('资料'));
    await tester.pumpAndSettle();
    expect(find.textContaining('魔法炮击'), findsWidgets);
    expect(find.textContaining('元素使'), findsWidgets);

    await tester.tap(find.text('装备'));
    await tester.pumpAndSettle();
    expect(find.textContaining('贤者之袍'), findsWidgets);

    await tester.tap(find.text('素材'));
    await tester.pumpAndSettle();
    expect(find.text('卵石'), findsOneWidget);

    await tester.tap(find.text('克制'));
    await tester.pumpAndSettle();
    expect(find.textContaining('克制'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('装备物防魔防计入派生值', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    expect(derive(c).def, 8);
    expect(derive(c).mdef, 13);
    c.equipment.add(EquipItem(slot: '头部', name: '铁盔', type: '防具', defMod: 2));
    AppState.instance.touch();
    await tester.pumpAndSettle();
    expect(derive(c).def, 10);
  });

  testWidgets('技能使用扣 MP 并记入流水', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    await tester.tap(find.text('资料'));
    await tester.pumpAndSettle();
    final mpBefore = c.mpCur;

    await tester.tap(find.text('使用').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('确认使用'));
    await tester.pumpAndSettle();
    expect(c.mpCur, mpBefore - 10);
    expect(c.log.last.note.contains('闪电击'), isTrue);
    await tester.tap(find.text('好'));
    await tester.pumpAndSettle();
  });

  testWidgets('职业免费增益自动计入上限', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    final d = derive(c);
    expect(d.bonusMp, 10); // 元素使 +5、游说家 +5
    expect(d.bonusSupply, 2); // 浪客 +2
    expect(d.mpMax, 83);
    expect(d.supplyMax, 8);
  });

  testWidgets('可以新增自定义状态并加减', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    AppState.instance.addState(c, '中毒', max: 40, step: 5);
    await tester.pumpAndSettle();

    final poison = c.states.firstWhere((e) => e.name == '中毒');
    await tester.scrollUntilVisible(
      find.byKey(ValueKey('state_up_${poison.id}')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('▼ 中毒'), findsWidgets);
    await tester.tap(find.byKey(ValueKey('state_up_${poison.id}')));
    await tester.pumpAndSettle();
    expect(poison.value, 5);

    final undone = AppState.instance.undoLast(c);
    expect(undone, isTrue);
    expect(poison.value, 0);
  });

  testWidgets('技能被动叠加到上限（铁壁 +3 HP/级）', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    final before = derive(c).hpMax;
    final cls = kClassDb.firstWhere((e) => e.name == '守护者');
    final wall = cls.skills.firstWhere((e) => e.name == '铁壁');
    c.skills.add(makeSkillEntry(cls, wall, 2));
    AppState.instance.touch();
    await tester.pumpAndSettle();
    expect(derive(c).hpMax, before + 6);
  });

  testWidgets('血药消耗3物资点回复50HP，物资不足则失败', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    c.hpCur = 10;
    c.supplyCur = 5;
    AppState.instance.touch();
    await tester.pumpAndSettle();

    final err = AppState.instance.usePotion(c, 'hp');
    expect(err, isNull);
    await tester.pumpAndSettle();
    expect(c.hpCur, 55); // 10 + 50 截断到 55
    expect(c.supplyCur, 2);

    c.supplyCur = 1;
    AppState.instance.touch();
    await tester.pumpAndSettle();
    final err2 = AppState.instance.usePotion(c, 'hp');
    expect(err2, isNotNull);
    expect(c.supplyCur, 1);
  });

  testWidgets('HP 满时喝血药不扣物资点', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    expect(c.hpCur, 55);
    final before = c.supplyCur;
    final err = AppState.instance.usePotion(c, 'hp');
    expect(err, isNotNull);
    expect(c.supplyCur, before);
  });

  testWidgets('技能点 = 总等级，已用 = 各技能等级之和', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    final d = derive(c);
    expect(d.spTotal, 8);
    expect(d.spUsed, 8); // 元素魔法3 + 魔法炮击3 + 谴责1 + 窃取灵魂1
    expect(d.spFree, 0);
  });

  testWidgets('法术条目带招式与消耗', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    final fire = kSpellDb['元素使']!.firstWhere((e) => e.name == '焰流');
    final move = moveFromSpell(fire);
    expect(move.name, '焰流');
    expect(move.cost, '20');
    expect(parseCost(move.cost, 1), 20);

    final cls = kClassDb.firstWhere((e) => e.name == '元素使');
    final magic = cls.skills.firstWhere((e) => e.name == '元素魔法');
    final entry = makeSkillEntry(cls, magic, 1)..moves.add(move);
    c.skills.add(entry);
    AppState.instance.touch();
    await tester.pumpAndSettle();
    expect(derive(c).spUsed, 9);
  });

  testWidgets('自定义职业「巡圣骑士」已入库', (tester) async {
    final cls = classData('巡圣骑士');
    expect(cls, isNotNull);
    expect(cls!.mp, 5);
    expect(cls.skills.map((e) => e.name).toList(),
        containsAll(['生生流转', '雪月花', '潮涌']));
    expect(spellsFor('潮涌血脉').length, 13);
    expect(kClassNameList.contains('巡圣骑士'), isTrue);
  });

  testWidgets('潮涌每2级才挑1个血脉技巧', (tester) async {
    expect(needsMovePick('潮涌', 1, 0), isFalse);
    expect(needsMovePick('潮涌', 2, 0), isTrue);
    expect(needsMovePick('潮涌', 2, 1), isFalse);
    expect(needsMovePick('潮涌', 4, 1), isTrue);
    expect(needsMovePick('元素魔法', 1, 0), isTrue);
  });

  testWidgets('巡圣骑士的 MP 免费增益计入上限', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    final beforeBonus = derive(c).bonusMp;
    c.classes.add(ClassLevel('巡圣骑士', 1));
    AppState.instance.touch();
    await tester.pumpAndSettle();
    expect(derive(c).bonusMp, beforeBonus + 5);
  });

  testWidgets('临时属性加成计入上限与物防', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    final d0 = derive(c);
    AppState.instance.addAttrBuff(c, '祝福', 'hpMax', 10);
    await tester.pumpAndSettle();
    expect(derive(c).hpMax, d0.hpMax + 10);

    AppState.instance.addAttrBuff(c, '加速', 'dex', 1);
    await tester.pumpAndSettle();
    // 敏捷 +1 会同时抬高物防与先攻
    expect(derive(c).def, d0.def + 1);
    expect(derive(c).init, d0.init + 1);
    expect(derive(c).hpMax, d0.hpMax + 10);

    final buff = c.attrBuffs.last;
    AppState.instance.removeAttrBuff(c, buff);
    await tester.pumpAndSettle();
    expect(derive(c).def, d0.def);
  });

  testWidgets('增益状态与负面状态共存并显示在临时状态栏', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    AppState.instance.addState(c, '攻击强化', max: 3, step: 1, value: 2, kind: 'buff');
    AppState.instance.applyStateDelta(c, c.states.first, 10);
    await tester.pumpAndSettle();

    expect(find.text('攻击强化'), findsWidgets);
    expect(c.states.any((e) => e.isBuff), isTrue);
    expect(c.states.first.value, 10);
    expect(tester.takeException(), isNull);
  });

  testWidgets('导入角色的文本模板可以解析', (tester) async {
    const text = '''星命物语 · 角色导入
=========================

名称：测试骑士
玩家：小明
系别：水
默认角色：是

--- 属性 ---
敏捷：8
洞察：8
力量：8
意志：10

--- 资源 ---
HP：40
MP：70
金币：120
物资点：6
物语点：3
经验：0

--- 职业 ---
守护者：3
旅人：2

--- 技能 ---
守护者|铁壁|2
旅人|充足补给|1

--- 装备 ---
全身|板甲衣|防具|||0|3|0|物防+3

--- 素材 ---
卵石||1||1||普通|0

--- 状态 ---
眩晕|负面|0|100|10''';

    final r = parseCharacterText(text);
    expect(r.ok, isTrue, reason: r.errors.join(','));
    final c = r.character!;
    expect(c.name, '测试骑士');
    expect(c.totalLevel, 5);
    expect(c.element, '水');
    expect(c.hpCur, 40);
    expect(c.gold, 120);
    expect(c.skills.length, 2);
    expect(c.equipment.length, 1);
    expect(c.materials.length, 1);
    expect(c.isDefault, isTrue);
    // 意志×5 + 5 级等级修正（+5）+ 职业 MP 增益 0
    expect(derive(c).mpMax, 55);
  });

  test('职业名单一致（kClassNames 与 kClassNameList 同集）', () {
    expect(kClassNames.toSet(), kClassNameList.toSet());
    expect(kClassNames.contains('巡圣骑士'), isTrue);
  });

  testWidgets('导入保留合法 HP=0 / MP=0，且缺省系别为「电」', (tester) async {
    const text = '''星命物语 · 角色导入
名称：零血角色
--- 属性 ---
敏捷：8
洞察：8
力量：8
意志：8
--- 资源 ---
HP：0
MP：0
--- 职业 ---
守护者：3''';
    final r = parseCharacterText(text);
    expect(r.ok, isTrue, reason: r.errors.join(','));
    final c = r.character!;
    expect(c.hpCur, 0);
    expect(c.mpCur, 0);
    expect(c.element, '电');
  });

  testWidgets('导入缺少名称时报错', (tester) async {
    final r = parseCharacterText('--- 职业 ---\n元素使：5');
    expect(r.ok, isFalse);
    expect(r.errors.join(), contains('名称'));
  });

  testWidgets('单角色 JSON 导出后可被导入', (tester) async {
    final c = Character(
      id: 'abc-123',
      name: '导出测试',
      element: '火',
      isDefault: true,
      classes: [ClassLevel('元素使', 6)],
      dex: 6,
      ins: 10,
      mig: 6,
      wil: 10,
      hpCur: 55,
      mpCur: 80,
    );
    final json = const JsonEncoder.withIndent('  ').convert({
      'schemaVersion': 5,
      'characters': [c.toJson()],
    });
    final back = parseCharacterJson(json);
    expect(back, isNotNull);
    expect(back!.name, '导出测试');
    expect(back.element, '火');
    expect(back.totalLevel, 6);
    // 导入应重发 id、清空日志、取消默认标记
    expect(back.id, isNot('abc-123'));
    expect(back.isDefault, isFalse);
    expect(back.log, isEmpty);
  });

  testWidgets('装备库与素材库可供选择', (tester) async {
    expect(kEquipLib.any((e) => e.name.contains('神罚之杖')), isTrue);
    expect(kMaterialLib.any((e) => e.name == '卵石'), isTrue);
    final t = equipTemplateByName('板甲衣');
    expect(t.defMod, 3);
  });

  testWidgets('雷霆击伤害按 高值+技能+武器附加 计算', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    final magic = c.skills.firstWhere((e) => e.entry == '元素魔法');
    final thunder = magic.moves.firstWhere((e) => e.name == '雷霆击');

    final d = calcDamage(c: c, skill: magic, move: thunder, rolls: [7, 9])!;
    expect(d.damage, 61); // 9 + 25 + 7 + 20
    expect(d.weak, 91); // 61 × 1.5
    expect(d.resisted, 30); // 61 × 0.5
    expect(d.crit, isFalse);
  });

  testWidgets('大成功伤害 ×2，克制/被克制在此基础上计算', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    final magic = c.skills.firstWhere((e) => e.entry == '元素魔法');
    final thunder = magic.moves.firstWhere((e) => e.name == '雷霆击');

    final d = calcDamage(c: c, skill: magic, move: thunder, rolls: [8, 8])!;
    expect(d.crit, isTrue);
    expect(d.damage, 122);
    expect(d.weak, 183);
    expect(d.resisted, 61);

    // 只有 ≥6 且相等才算大成功
    final d2 = calcDamage(c: c, skill: magic, move: thunder, rolls: [5, 5])!;
    expect(d2.crit, isFalse);
  });

  testWidgets('普通攻击用武器伤害（高值+15）', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    final basic = c.skills.firstWhere((e) => e.entry == '普通攻击');
    final d = calcDamage(c: c, skill: basic, move: basic.moves.first, rolls: [7, 9])!;
    expect(d.damage, 24); // 9 + 15，普攻不吃附加低值
    expect(d.weaponName, '神罚之杖（+4）');
    expect(d.weak, 36);
    expect(d.resisted, 12);
  });

  testWidgets('素材可以删除（含数量为 0 的）', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    await tester.tap(find.text('资料'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('素材'));
    await tester.pumpAndSettle();

    final target = c.materials.firstWhere((m) => m.name == '卵石');
    final before = c.materials.length;
    await tester.tap(find.byKey(ValueKey('mat_menu_${target.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除素材'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();

    expect(c.materials.length, before - 1);
    expect(c.materials.any((m) => m.name == '卵石'), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('内置备份可解析成角色卡', (tester) async {
    final data = jsonDecode(kBackupJson) as Map<String, dynamic>;
    final list = data['characters'] as List;
    final c = Character.fromJson(list.first as Map<String, dynamic>);
    expect(c.name, '凯恩·洛伦');
    expect(c.element, '电');
    expect(c.gold, 1270);
    expect(c.expInLevel, 44);
    expect(derive(c).totalLevel, 8);
    expect(derive(c).hpMax, 55);
    expect(derive(c).mpMax, 83);
    expect(c.materials.length, 7);
    expect(c.skills.length, 5);
  });

  testWidgets('魔法炮击把技能等级×2 加进检定', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    final magic = c.skills.firstWhere((e) => e.entry == '元素魔法');
    final thunder = magic.moves.firstWhere((e) => e.name == '雷霆击');

    final m = checkMods(c: c, skill: magic, move: thunder);
    expect(m.total, 6); // 魔法炮击 Lv3 × 2
    expect(m.parts.first.source, '魔法炮击 Lv3');

    // 用户例子：洞察 d10=6、意志 d10=3 → 6+3+6 = 15
    expect(6 + 3 + m.total, 15);

    // 非攻击性法术（元素屏障）不吃
    final shield = magic.moves.firstWhere((e) => e.name == '元素屏障');
    expect(checkMods(c: c, skill: magic, move: shield).isEmpty, isTrue);

    // 普通攻击不吃
    final basic = c.skills.firstWhere((e) => e.entry == '普通攻击');
    expect(checkMods(c: c, skill: basic, move: basic.moves.first).isEmpty, isTrue);
  });

  testWidgets('没有魔法炮击时检定无修正', (tester) async {
    await pumpApp(tester);
    final c = AppState.instance.current!;
    c.skills.removeWhere((e) => e.entry == '魔法炮击');
    AppState.instance.touch();
    await tester.pumpAndSettle();

    final magic = c.skills.firstWhere((e) => e.entry == '元素魔法');
    final thunder = magic.moves.firstWhere((e) => e.name == '雷霆击');
    expect(checkMods(c: c, skill: magic, move: thunder).total, 0);
  });

  test('属性永久加成：纯数字在掷骰结果 +N', () {
    final r = rollAttr('dex', 6, '1');
    expect(r.bonusDice, isEmpty);
    expect(r.bonusFlat, 1);
    expect(r.total, r.base + 1);
  });

  test('属性永久加成：骰子表达式增加额外骰', () {
    expect(rollAttr('ins', 8, 'D2').bonusDice.length, 1);
    expect(rollAttr('ins', 8, 'D2').bonusFlat, 0);
    expect(rollAttr('mig', 10, '2D6').bonusDice.length, 2);
    expect(rollAttr('wil', 12, '').bonusDice, isEmpty);
    expect(rollAttr('wil', 12, '').bonusFlat, 0);
  });

  test('属性永久加成：组合表达式 D2+1', () {
    final r = rollAttr('dex', 6, 'D2+1');
    expect(r.bonusDice.length, 1);
    expect(r.bonusFlat, 1);
    expect(r.total, r.base + r.bonusDice.first + 1);
  });

  test('属性永久加成会进入角色卡 JSON 与技能掷骰', () {
    final c = AppState.instance.current!;
    c.attrBonus = {'dex': '1', 'ins': '', 'mig': 'D2', 'wil': ''};
    final json = jsonEncode(c.toJson());
    final back = Character.fromJson(jsonDecode(json) as Map<String, dynamic>);
    expect(back.attrBonus['dex'], '1');
    expect(back.attrBonus['mig'], 'D2');
    // 技能掷骰应把加成并入总值
    final magic = c.skills.firstWhere((e) => e.entry == '元素魔法');
    // 模拟一次 rollAttr 的总和逻辑：base + 加成骰 + flat 必然 >= base
    for (final key in magic.checkAttr) {
      final sides = switch (key) {
        'dex' => c.dex,
        'ins' => c.ins,
        'mig' => c.mig,
        'wil' => c.wil,
        _ => 8,
      };
      final ar = rollAttr(key, sides, c.attrBonus[key] ?? '');
      expect(ar.total, greaterThanOrEqualTo(ar.base));
    }
  });
}

