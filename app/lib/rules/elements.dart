// 生成自 data/elements.json（系别属性克制关系表）

class ElementInfo {
  final String name;
  final List<String> strong;
  final List<String> weak;
  const ElementInfo(this.name, this.strong, this.weak);
}

const List<ElementInfo> kElementsInfo = [
  ElementInfo('冰', ['龙', '暗'], ['光']),
  ElementInfo('龙', ['all（+10%）'], ['冰']),
  ElementInfo('光', ['冰', '暗', '草', '恶魔'], ['幻化', '暗']),
  ElementInfo('幻化', ['光', '暗'], ['美食']),
  ElementInfo('美食', ['幻化', '机械'], ['萌', '机械', '武']),
  ElementInfo('萌', ['美食', '超能'], ['恶魔', '草']),
  ElementInfo('机械', ['美食', '飞行'], ['恶魔', '暗', '美食']),
  ElementInfo('恶魔', ['萌', '武', '机械'], ['超能', '草', '光']),
  ElementInfo('暗', ['机械', '草', '水', '光'], ['幻化', '火', '光', '超能', '冰']),
  ElementInfo('超能', ['恶魔', '暗', '武'], ['电', '萌']),
  ElementInfo('武', ['普通', '美食'], ['恶魔', '超能', '飞行']),
  ElementInfo('火', ['草', '暗'], ['水', '电']),
  ElementInfo('草', ['水', '萌', '恶魔'], ['光', '暗', '火', '风']),
  ElementInfo('水', ['火', '电'], ['暗', '草', '土']),
  ElementInfo('电', ['超能', '飞行', '火'], ['水', '土']),
  ElementInfo('土', ['水', '电'], ['风', '飞行']),
  ElementInfo('飞行', ['风', '土'], ['电', '战神']),
  ElementInfo('战神', ['飞行', '风'], ['普通']),
  ElementInfo('普通', ['战神'], ['武']),
  ElementInfo('风', ['土', '草'], ['战神', '飞行']),
];

ElementInfo? elementInfo(String name) {
  for (final e in kElementsInfo) {
    if (e.name == name) return e;
  }
  return null;
}
