// 生成自 data/equipment_lib.json 与 data/material_lib.json

class EquipTemplate {
  final String slot, name, type, element, damage;
  final List<String> checkAttr, traits;
  final int defMod, mdefMod;
  const EquipTemplate(this.slot, this.name, this.type, this.element, this.damage,
      {this.checkAttr = const [], this.traits = const [], this.defMod = 0, this.mdefMod = 0});
}

class MaterialTemplate {
  final String name, element, part, type;
  final int level, value;
  const MaterialTemplate(this.name, {this.element = '', this.level = 1, this.part = '', this.type = '', this.value = 0});
}

const List<EquipTemplate> kEquipLib = [
  EquipTemplate("双手-法杖", "神罚之杖（+4）", "武器", "暗", "高值+15",
      checkAttr: ['wil', 'wil'], traits: ['附加低值+20', '眩晕+25/+10'], defMod: 0, mdefMod: 0),
  EquipTemplate("双手-法杖", "紫晶木杖", "武器", "", "高值+10",
      checkAttr: ['ins', 'wil'], traits: ['施法检定+1'], defMod: 0, mdefMod: 0),
  EquipTemplate("全身", "贤者之袍（+2）", "防具", "", "",
      checkAttr: [], traits: ['物防=敏捷+2', '魔防=洞察+3'], defMod: 2, mdefMod: 3),
  EquipTemplate("全身", "板甲衣", "防具", "", "",
      checkAttr: [], traits: ['物防+3'], defMod: 3, mdefMod: 0),
  EquipTemplate("头部", "铁盔", "防具", "", "",
      checkAttr: [], traits: ['物防+1'], defMod: 1, mdefMod: 0),
  EquipTemplate("单手-武器", "青铜剑", "武器", "", "高值+5",
      checkAttr: ['dex', 'mig'], traits: [], defMod: 0, mdefMod: 0),
  EquipTemplate("副手-盾牌", "符文盾", "防具", "", "",
      checkAttr: [], traits: ['物防+2', '魔防+1'], defMod: 2, mdefMod: 1),
  EquipTemplate("项链", "护身符", "首饰", "", "",
      checkAttr: [], traits: ['魔防+1'], defMod: 0, mdefMod: 1),
];

const List<MaterialTemplate> kMaterialLib = [
  MaterialTemplate("铜", element: "", level: 1, part: "", type: "铜", value: 0),
  MaterialTemplate("铁", element: "", level: 2, part: "", type: "铁", value: 0),
  MaterialTemplate("银", element: "", level: 3, part: "", type: "银", value: 0),
  MaterialTemplate("金", element: "", level: 4, part: "", type: "金", value: 0),
  MaterialTemplate("褐石", element: "", level: 1, part: "", type: "铁", value: 0),
  MaterialTemplate("盐霜", element: "", level: 2, part: "", type: "普通", value: 0),
  MaterialTemplate("硝土", element: "", level: 3, part: "", type: "普通", value: 0),
  MaterialTemplate("卵石", element: "", level: 1, part: "", type: "普通", value: 0),
  MaterialTemplate("电能元精", element: "电", level: 4, part: "武器", type: "属性素材", value: 0),
  MaterialTemplate("炎心石", element: "火", level: 4, part: "武器", type: "属性素材", value: 0),
  MaterialTemplate("寒霜结晶", element: "冰", level: 4, part: "武器", type: "属性素材", value: 0),
  MaterialTemplate("穗麦（银）", element: "", level: 0, part: "", type: "银", value: 700),
  MaterialTemplate("点心", element: "", level: 0, part: "", type: "普通", value: 0),
];

EquipTemplate equipTemplateByName(String name) {
  for (final e in kEquipLib) {
    if (e.name == name) return e;
  }
  return kEquipLib.first;
}
