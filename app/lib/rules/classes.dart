// 生成自 data/classes.json（最终物语核心规则书 p176-220 + 自定义职业）

class SkillData {
  final String name;
  final int maxLearn;
  final String summary;
  final int hpPerLv, mpPerLv, supplyFlat, defPerLv;
  const SkillData(this.name, this.maxLearn, this.summary,
      {this.hpPerLv = 0, this.mpPerLv = 0, this.supplyFlat = 0, this.defPerLv = 0});
  bool get hasPassive => hpPerLv != 0 || mpPerLv != 0 || supplyFlat != 0 || defPerLv != 0;
}

class ClassData {
  final String name;
  final int hp, mp, supply;
  final String benefit;
  final List<SkillData> skills;
  const ClassData(this.name, this.hp, this.mp, this.supply, this.benefit, this.skills);
}

const List<ClassData> kClassDb = [
  ClassData("奥灵使", 0, 5, 0, "最大精神值 +5", [
    SkillData("奥灵回响", 4, "遣散非本回合召唤的奥灵后可执行一次施法顺势行动（消耗≤等级×5）", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("奥灵疗愈", 2, "召唤奥灵时自身恢复 等级×5 生命值", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("契约与召唤", 1, "可与奥灵缔结契约；行动消耗 40 MP 召唤已契约奥灵", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("险境召唤", 6, "危机状态下召唤奥灵，MP 消耗减少 等级×5", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("奥灵系仪式", 1, "可启动奥灵系仪式，用【意志+意志】施法检定", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("拟兽使", 0, 5, 0, "最大精神值 +5；可启动仪式系仪式", [
    SkillData("摄能为食", 5, "法术造成伤害后，装备魔法/匕首/链枷武器时回复 等级×2 MP", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("野性之语", 1, "可与野兽、怪物、植物交流", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("同源之毒", 1, "拟兽使法术命中同物种生物时施加中毒", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("拟兽系仪式", 1, "可启动拟兽系仪式（选择 洞察+意志 或 力量+意志）", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("形意咒法", 10, "目睹生物施法可学习其法术，最多记忆 等级+2 个", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("暗刃骑士", 5, 0, 0, "最大生命值 +5；可装备职业限定近战武器与防具", [
    SkillData("痛楚", 5, "对羁绊敌人造成伤害后，回复 等级×2 HP 与 MP（每回合一次）", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("身负黑血", 1, "危机状态下对暗系与毒系伤害具有抵抗相性", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("黑暗之心", 1, "进入危机状态时，可与一名生物建立憎恨羁绊（每场景一次）", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("苦痛教训", 3, "被夺走生命值后，可立即对该生物执行调查顺势行动", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("暗影击", 5, "以力量骰换血发动顺势攻击，伤害 +等级+力量骰结果，转为暗系", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("元素使", 0, 5, 0, "最大精神值 +5；可启动仪式系仪式", [
    SkillData("天灾骤降", 3, "瞬发法术可提高 MP 消耗（≤等级×10），每 +10 消耗额外造成 5 伤害", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("元素魔法", 10, "每习得一次，可学一个元素使法术（洞察+意志 施法）", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("魔法炮击", 3, "装备魔法武器时，攻击性法术施法检定 +等级×2", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("元素系仪式", 1, "可启动元素系仪式，用【洞察+意志】施法检定", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("以械引咒", 3, "用装备武器的命中算式施放攻击性法术", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("熵术士", 0, 5, 0, "最大精神值 +5；可启动仪式系仪式", [
    SkillData("灵智回流", 5, "受伤后回复 等级×2 MP", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("熵系魔法", 10, "每习得一次，可学一个熵术士法术（洞察+意志 施法）", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("幸运七", 1, "每场景一次，可将一枚骰子结果替换为幸运数字 7", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("熵系仪式", 1, "可启动熵系仪式，用【洞察+意志】施法检定", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("窃取时间", 4, "消耗 MP 干涉时间：迟缓、解除、追击、换回合等", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("狂怒斗士", 5, 0, 0, "最大生命值 +5；可装备职业限定近战武器与防具", [
    SkillData("肾上腺素", 5, "危机状态下额外造成 等级×2 伤害", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("狂暴", 1, "格斗/匕首/链枷/投掷武器骰点相同即触发大成功", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("不屈意志", 4, "消耗物语点时额外：回复 等级×5 HP/MP 或解除一种异常", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("挑衅", 5, "消耗 5 MP 对单体【力量+意志】对抗，成功则激怒", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("死战不退", 5, "防御行动时回复 等级×最高羁绊强度 的 HP，属性骰 +1 级", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("守护者", 5, 0, 0, "最大生命值 +5；可装备职业限定防具与盾牌", [
    SkillData("保镖", 1, "为盟友掩护时，该盟友对全部伤害类型获得抵抗", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("防御精通", 5, "装备盾牌或职业防具时，受到伤害减少 等级 点", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("双盾战士", 1, "主手可装盾；双盾可当双手武器使用", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("铁壁", 5, "最大生命值永久提升 等级×3", hpPerLv: 3, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("挺身守护", 1, "可替他人承受险情（每场景一次）", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("博学家", 0, 5, 0, "最大精神值 +5", [
    SkillData("灵光洞见", 3, "调查检定≥13 时，可提问 等级 个必答问题", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("集中心智", 5, "最大精神值永久提升 等级×3；洞察+洞察 开放检定 +等级", hpPerLv: 0, mpPerLv: 3, supplyFlat: 0, defPerLv: 0),
    SkillData("知识就是力量", 1, "命中检定可将一枚骰替换为洞察骰", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("快速评估", 6, "冲突开始消耗 MP 揭示敌人特质或相性", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("记忆训练", 1, "可完美回忆并重新调查一周内经历的场景", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("游说家", 0, 5, 0, "最大精神值 +5", [
    SkillData("谴责", 6, "消耗 5 MP 对敌人【洞察+意志】对抗：扣 MP、施加眩晕/动摇、增伤", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("鼓舞", 6, "消耗 5 MP，盟友回复 等级×10 HP 并临时提升一项属性骰", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("予以信任", 2, "队友检定后可让其重掷或提升结算值，并回复 MP", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("巧舌如簧", 2, "命刻操作时可消耗 MP 额外填充或擦除格数", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("意外盟友", 1, "消耗 1 物语点，让非敌对生物为你提供帮助", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("浪客", 0, 0, 2, "最大物资点 +2", [
    SkillData("阴狠手段", 5, "单体攻击命中带异常状态的目标时，额外造成 等级+异常数 伤害", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("闪避", 3, "未装盾牌与职业防具时，物防 +等级", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 1),
    SkillData("疾速身法", 3, "冲突开始消耗 10 MP，第一轮前获得额外攻击或顺势行动", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("后会有期", 1, "消耗 1 物语点从场景消失，之后可再次现身", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("窃取灵魂", 5, "对魔防【敏捷+意志】检定：小兵回物资点，精英得灵魂宝藏", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("神射手", 5, 0, 0, "最大生命值 +5；可装备职业限定远程武器与盾牌", [
    SkillData("弹幕射击", 1, "远程攻击消耗 10 MP，获得多重攻击（2）或目标数 +1", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("干涉火力", 1, "消耗 MP 使他人远程攻击的命中检定自动失败", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("鹰眼", 5, "防御行动时：下次远程攻击 +等级×3 伤害，或用弓/枪追击", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("远程武器精通", 4, "远程武器命中检定 +等级", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("威慑射击", 4, "远程命中可不造成伤害，改为施加动摇/迟缓或扣 MP", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("御魂使", 0, 5, 0, "最大精神值 +5；可启动仪式系仪式", [
    SkillData("治愈之力", 2, "对盟友施法时可额外回复 3+等级×羁绊数 的 HP", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("御魂系仪式", 1, "可启动御魂系仪式，用【洞察+意志】施法检定", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("灵魂魔法", 10, "每习得一次，可学一个御魂使法术（洞察+意志 施法）", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("法术支援", 1, "对盟友施法时，可让其下一次检定获得羁绊强度修正", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("生命秘法", 1, "MP 不足时可用 10+法术消耗 的 HP 代替支付", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("造物使", 0, 0, 2, "最大物资点 +2；可启动工程", [
    SkillData("应急用品", 1, "危机状态下每场景一次，额外执行一次消耗物资行动", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("便携装置", 5, "获得炼金/注魔/魔导装置的基础、进阶或顶级增益", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("药剂雨", 2, "制作的恢复药剂可额外影响 等级 个生物（效果减半）", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("秘密配方", 5, "制作的药剂/法球恢复量 +等级×5，裂片伤害 +等级", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("先见之明", 5, "启动工程自动支付 ≤等级×100 金币材料，每日 +等级 进度", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("旅人", 0, 0, 2, "最大物资点 +2", [
    SkillData("忠诚伙伴", 5, "与团友共同创建一名 5 级伙伴 NPC（HP 随等级成长）", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("充足补给", 4, "每次旅行掷骰后回复 等级 点物资点", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("酒馆攀谈", 3, "在旅店/酒馆可向 GM 提 等级 个问题", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("宝物猎人", 2, "旅行掷骰 ≤等级+1 即可触发发现", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("见多识广", 1, "旅行掷骰的骰子等级降低一级（至多 d6）", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("武器大师", 5, 0, 0, "最大生命值 +5；可装备职业限定近战武器与盾牌", [
    SkillData("利刃风暴", 1, "近战攻击消耗 10 MP，获得多重攻击（2）或目标数 +1", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("碎骨", 4, "近战命中可不造成伤害：施加眩晕/虚弱，或扣 等级×10 MP", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("破防打击", 3, "消耗 5 MP 顺势攻击不造成伤害：摧毁盾牌/防具或增伤", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("反击", 1, "被近战攻击且命中值为偶数时，可对攻击者顺势反击", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("近战武器精通", 4, "近战武器命中检定 +等级", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
  ClassData("巡圣骑士", 0, 5, 0, "最大精神值 +5（自定义职业·深海圣城佩尔雷诺）", [
    SkillData("生生流转", 3, "对同一目标造成近战伤害后获得1层【流转】；友方因 HP 归 0 退出战场时转为【藏锋】并额外+1层。流转：近战伤害+5%/层，换目标减1层（最大=技能等级）；藏锋：+15%/层，换目标消失。", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("雪月花", 5, "消耗 10 MP。对同一目标按 雪→月→花 循环：雪=武器伤害+低值×等级/2 并施加【缓慢】；月=+高值×等级/2 并施加【明闪】；花=+低值+高值（视为魔法伤害），施加【垂怜】或不加状态使伤害+20%。", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
    SkillData("潮涌", 20, "每 2 个潮涌等级可学 1 个「潮涌血脉技巧」（共 13 个：巨浪、浪潮牵引、忍耐…）。", hpPerLv: 0, mpPerLv: 0, supplyFlat: 0, defPerLv: 0),
  ]),
];

ClassData? classData(String name) {
  for (final c in kClassDb) {
    if (c.name == name) return c;
  }
  return null;
}

SkillData? skillData(String className, String skillName) {
  final c = classData(className);
  if (c == null) return null;
  for (final s in c.skills) {
    if (s.name == skillName) return s;
  }
  return null;
}

const List<String> kClassNameList = [
  "奥灵使", "拟兽使", "暗刃骑士", "元素使", "熵术士", "狂怒斗士", "守护者", "博学家", "游说家", "浪客", "神射手", "御魂使", "造物使", "旅人", "武器大师", "巡圣骑士",
];
