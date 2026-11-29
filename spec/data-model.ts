/**
 * 最终物语 · 角色卡管理器 —— 数据模型草案（仅设计，不含实现）
 * 目标平台：见 spec/需求规格.md §5.1
 */

/** 四维属性：最终物语中属性以骰子等级表示，取值 6 / 8 / 10 / 12 */
export type DieLevel = 6 | 8 | 10 | 12;

export interface Attributes {
  dex: DieLevel; // 敏捷
  ins: DieLevel; // 洞察
  mig: DieLevel; // 力量
  wil: DieLevel; // 意志
}

/** 职业等级（单个职业上限 10 级；至少 2 个职业） */
export interface ClassLevel {
  name: ClassName | string;
  level: number; // 1..10
}

export type ClassName =
  | "奥灵使" | "拟兽使" | "暗刃骑士" | "元素使" | "熵术士"
  | "狂怒斗士" | "守护者" | "博学家" | "游说家" | "浪客"
  | "神射手" | "御魂" | "造物使" | "旅人" | "武器大师";

/** 修正项：上限/防御的所有外挂加成，全部与「当前值」解耦 */
export interface Modifiers {
  hpEquip: number;   // 装备提供的 HP 上限
  hpLevel: number;   // 等级修正（村规，见 §3.4-Q2）
  hpClass: number;   // 职业/技能提供的 HP 上限
  mpEquip: number;
  mpLevel: number;
  mpClass: number;
  supplyClass: number; // 物资点职业加成（如浪客 +2）
  defEquip: number;    // 物防装备加成（贤者之袍 +1）
  mdefEquip: number;   // 魔防装备加成（贤者之袍 +2）
  initEquip: number;   // 先攻修正
}

/** 资源：max 全部为派生值，不落库；只持久化 current */
export interface ResourceState {
  hp: { current: number };
  mp: { current: number };
  supply: { current: number };  // 物资点
  fate: { current: number };    // 物语点
  gold: number;                 // 金币（累计）
  stun: number;                 // 眩晕值
}

/** 派生数值：只读，每次渲染由 rules 引擎计算 */
export interface DerivedStats {
  totalLevel: number;
  hpMax: number;
  mpMax: number;
  supplyMax: number;
  crisis: number;   // 危机值 = floor(hpMax / 2)
  def: number;      // 物防 = 敏捷 + defEquip
  mdef: number;     // 魔防 = 洞察 + mdefEquip
  init: number;     // 先攻 = 敏捷 + initEquip
  expToNext: number;
  expProgress: number; // 0..1
  rank: string;        // 品阶
}

export interface Move {
  name: string;
  moveLevel: number;
  cost: string;          // 原文 "10*目标数"
  targets: string;       // "1" / "1-3"
  element: string;       // 雷 / 风/雷/冰/火/土
  damage: string;        // "【高值】+15"
  extra: string;
  note: string;
}

/** 技能条目：一个职业技能 → 若干个招式（人物表里 C 列与 G 列的双层结构） */
export interface SkillEntry {
  id: string;
  class: string;
  entry: string;         // 元素魔法 / 谴责 / 窃取灵魂
  entryLevel: number;
  checkAttr: (keyof Attributes)[]; // 检定属性组合，如 [ins, wil]
  resistBy: string;                // 敌人抵抗：mdef / def / ins+wil
  passive: string;                 // MP+ / 物资点+
  passiveValue: number;
  moves: Move[];
}

export interface Equipment {
  slot: EquipmentSlot;
  name: string;
  type: "武器" | "防具" | "首饰";
  element: string;
  checkAttr: (keyof Attributes)[];
  damage: string;
  traits: string[];
  other: string;
  defMod: number;
  mdefMod: number;
}

export type EquipmentSlot =
  | "单手-武器" | "双手-法杖" | "双手-武器" | "副手-盾牌"
  | "头部" | "全身" | "手镯/耳环" | "项链" | "指环1" | "指环2";

export interface Material {
  name: string;
  element: string;
  level: number;
  part: string;
  qty: number;
  tendency: string;
  type: string;
  value: number;
}

/** 数值变动记录：替代人物表 A16:Q24 那张手工表 */
export interface LogEntry {
  id: string;
  at: number;                    // epoch ms
  target: "hp" | "mp" | "supply" | "fate" | "gold" | "stun" | "exp";
  delta: number;
  before: number;
  after: number;
  note?: string;
  reversible: boolean;           // 升级类记录不可撤销
}

export interface LifeCareer {
  name: string;
  tier: string;                  // 未入门..大师
  exp: number;
  expToNext: number;
}

export interface Character {
  schemaVersion: 1;
  id: string;
  name: string;
  player: string;
  isDefault: boolean;
  createdAt: string;
  level: number;                 // = sum(classes.level)，冗余存储便于排序/校验
  classes: ClassLevel[];
  attributes: Attributes;
  element: string;               // 系别，如「电」
  variant: string;               // 炉心/化身等变体，可空
  resources: ResourceState;
  modifiers: Modifiers;
  exp: { inLevel: number; total: number; toNext: number; rank: string };
  lifeCareer: LifeCareer;
  skills: SkillEntry[];
  equipment: Equipment[];
  materials: Material[];
  log: LogEntry[];
}

/** 规则引擎输入输出（纯函数，无 IO，单测金标准见 spec §3.3） */
export interface LevelUpResult {
  levelGained: number;
  newLevel: number;
  expInLevel: number;
  expTotal: number;
  rankChanged: { from: string; to: string } | null;
  hpDelta: number;
  mpDelta: number;
  needsClassChoice: boolean;   // 多职业时需玩家指定给哪个职业升级
  pendingSkillPick: number;    // 待选技能数（每级 1 个）
}

/** 全量备份文件（导出/导入用，单文件 JSON） */
export interface BackupFile {
  schemaVersion: 1;
  exportedAt: string;
  appVersion: string;
  characters: Character[];
  settings: AppSettings;
}

export interface AppSettings {
  defaultCharacterId: string | null;
  stepValue: number;      // 快速按钮步进，默认 5
  longPressStep: number;  // 长按连续步进，默认 1
  keepScreenOn: boolean;
  diceAnimation: boolean;
}
