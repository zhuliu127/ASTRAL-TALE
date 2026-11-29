// 生成自 data/spells.json（核心规则书法术表 + 自定义血脉技巧）

class SpellData {
  final String name;
  final String mp;
  final String targets;
  final String element;
  final String damage;
  final String effect;
  final bool attack;
  const SpellData(this.name, this.mp, this.targets, this.element, this.damage, this.effect, this.attack);
}

const Map<String, List<SpellData>> kSpellDb = {
  "元素使": [
    SpellData("巨岩", "20", "1", "土", "【高值+15】", "无视抵抗", true),
    SpellData("元素幕障", "5*目标数", "1-3", "风/雷/冰/火/土", "/", "选一种伤害类型，目标获得抵抗，持续场景", false),
    SpellData("元素武器", "10", "1", "风/雷/冰/火/土", "/", "武器伤害转属性，可顺势攻击一次", false),
    SpellData("焰流", "20", "1", "火", "【高值+25】", "无视抵抗", true),
    SpellData("闪电击", "10*目标数", "1-3", "雷", "【高值+15】", "机会：施加眩晕", true),
    SpellData("寒霜术", "10*目标数", "1-3", "冰", "【高值+15】", "机会：施加迟缓", true),
    SpellData("冰山术", "20", "1", "冰", "【高值+25】", "无视抵抗", true),
    SpellData("炎弹", "10*目标数", "1-3", "火", "【高值+15】", "机会：施加动摇", true),
    SpellData("翱翔击", "10", "自身", "风", "/", "近战顺势攻击；格斗/长柄/剑 +5 伤害", false),
    SpellData("地动", "10*目标数", "1-3", "土", "【高值+15】", "机会：目标下回合少一次行动", true),
    SpellData("雷霆击", "20", "1", "雷", "【高值+25】", "无视抵抗", true),
    SpellData("罡风", "10*目标数", "1-3", "风", "【高值+15】", "机会：飞行生物落地", true),
    SpellData("气旋", "20", "1", "风", "【高值+25】", "无视抵抗", true),
  ],
  "熵术士": [
    SpellData("加速术", "20", "1", "/", "/", "目标回合结束可顺势攻击或施放≤10 MP 法术", false),
    SpellData("扭曲性状", "20", "1", "/", "/", "目标对原本吸收/免疫的伤害视为弱点", true),
    SpellData("黑暗武器", "5", "1", "暗", "/", "武器伤害转暗系，可顺势攻击一次", false),
    SpellData("驱散魔法", "10", "1", "/", "/", "净化目标身上的魔法效果", false),
    SpellData("预言术", "10", "自身", "/", "/", "可强制一个生物重掷两次骰子", false),
    SpellData("精神汲取", "5", "1", "/", "高值+20（MP）", "目标失去 MP，你回复其一半", true),
    SpellData("活力汲取", "10", "1", "暗", "【高值+15】", "你回复目标损失生命的一半", true),
    SpellData("无常命运", "至多20", "特殊", "随机", "1-9+ 多种", "每消耗 10 MP 掷一次意志骰，按点数结算效果", false),
    SpellData("镜面反射", "10", "1", "/", "/", "目标被攻击性法术选中时反射给施法者", false),
    SpellData("终焉降临", "15", "1", "/", "20+目标等级/2", "目标直接失去生命值", true),
    SpellData("时空静滞", "10", "1", "/", "/", "目标下回合少一次行动", true),
    SpellData("影袭", "10*目标数", "1-3", "暗", "【高值+15】", "机会：施加虚弱", true),
  ],
  "御魂使": [
    SpellData("护卫灵气", "5*目标数", "1-3", "/", "/", "目标被选为目标时视为 12 点魔防", false),
    SpellData("觉醒", "20", "1", "/", "/", "选一项属性，骰子等级 +1（至多 d12）", false),
    SpellData("屏障", "5*目标数", "1-3", "/", "/", "目标被选为目标时视为 12 点物防", false),
    SpellData("净化", "5*目标数", "1-3", "/", "/", "解除全部异常状态", false),
    SpellData("激怒", "10", "1", "/", "/", "施加激怒，且无法防御或施法", true),
    SpellData("幻觉", "5*目标数", "1-3", "/", "/", "施加眩晕或动摇（二选一）", true),
    SpellData("治愈术", "10*目标数", "1-3", "/", "回复 40", "20 级 50，40 级 60", false),
    SpellData("光耀术", "10*目标数", "1-3", "光", "【高值+15】", "机会：施加眩晕", true),
    SpellData("慈悲", "20", "1", "/", "/", "目标 HP 将归零时改为剩 1 点", false),
    SpellData("强固", "5*目标数", "1-3", "/", "/", "目标免疫一种指定异常状态", false),
    SpellData("灵魂之幕", "5*目标数", "1-3", "暗/光/毒", "/", "目标获得所选伤害类型的抵抗", false),
    SpellData("魂能武器", "5", "1", "光", "/", "武器伤害转光系，可顺势攻击一次", false),
    SpellData("怠惰", "5*目标数", "1-3", "/", "/", "施加迟缓或虚弱（二选一）", true),
  ],
  "潮涌血脉": [
    SpellData("巨浪", "", "自身", "", "", "召唤巨浪为仆从：从第2次攻击同一目标起，每次造成物理伤害时同时造成 10% 魔法伤害（向下取整，最低1）", false),
    SpellData("浪潮牵引", "10+等级/回合", "2", "", "", "攻击目标变为2个，对每个目标的最终伤害降低50%，每回合额外消耗 10+等级 MP", false),
    SpellData("忍耐", "全部MP（最低20）", "自身", "", "", "本回合不攻击并消耗全部 MP（最低20），下回合获得额外行动轮次，该轮次对同一目标伤害+50%", false),
    SpellData("荆棘服装", "", "自身", "", "", "魔力护甲：所有对你的攻击附带 10% 反伤", false),
    SpellData("潮汐", "", "自身", "", "", "战斗中大成功时伤害加成为3倍（原2倍），大失败时负面效果也更重", false),
    SpellData("海洋斗术", "", "自身", "", "", "对克制属性目标伤害加成变为 1.5+0.05×潮涌等级 倍", false),
    SpellData("海洋之心", "", "自身", "", "", "需先有5个血脉技巧：水属性伤害降低60%并储存，连续攻击同一目标5次后释放（不吃其他加成）", false),
    SpellData("海洋波动", "本回合消耗+5", "全队", "水", "", "回合开始时使全队攻击附带【侵蚀】1回合（侵蚀值满 25×怪物等级 后魔防降为0）", false),
    SpellData("暗流涌动", "10", "自身", "", "", "需先学海洋之心：可自由切换近战/远程并规避水中困难地形，每次切换消耗 10 MP", false),
    SpellData("水影迷踪", "", "自身", "", "", "队友受到清空血条的伤害时，可立刻追加一次攻击（不吃技能加成）", false),
    SpellData("吸引力", "", "自身", "", "", "指定一名队友为「力量之源」，其每次受击你获得【愤怒】（+2%伤害/层，最多10层，回合结束-1层）", false),
    SpellData("激流", "", "自身", "水", "", "激流附于武器：每次近战攻击降低敌方物防1点，切换目标后消失", false),
    SpellData("愧朽", "", "自身", "", "", "每次攻击可降低自身物防/魔防各2点，与对方最大属性对抗，胜则视为一次普通攻击（无伤害加成）", false),
  ],
};

/// 需要挑选「招式/法术/技巧」的技能 → 池子名字
const Map<String, String> kSpellSkillOf = {
  "元素魔法": "元素使",
  "熵系魔法": "熵术士",
  "灵魂魔法": "御魂使",
  "潮涌": "潮涌血脉",
};

/// 每 2 级才能挑 1 个（潮涌血脉技巧）
const Set<String> kHalfRateSkills = {"潮涌"};

bool isSpellSkill(String skillName) => kSpellSkillOf.containsKey(skillName);

List<SpellData> spellsFor(String className) => kSpellDb[className] ?? const [];

/// 这次学技能是否需要再挑一个法术/技巧：
/// nextLevel 为学完之后的技能等级，moves 为当前已有招式数
bool needsMovePick(String skillName, int nextLevel, int moves) {
  if (!isSpellSkill(skillName)) return false;
  if (kHalfRateSkills.contains(skillName)) return nextLevel ~/ 2 > moves;
  return true;
}
