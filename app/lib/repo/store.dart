import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../rules/backup_data.dart';
import '../rules/derive.dart';
import '../rules/models.dart';
import '../rules/seed.dart';
import '../ui/theme.dart';

class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  final List<Character> characters = [];
  String? currentId;
  bool refillOnLevelUp = true;
  bool loaded = false;

  /// 界面明暗：true = 星夜（暗），false = 羊皮纸（亮）
  final ValueNotifier<bool> darkMode = ValueNotifier<bool>(true);

  /// 测试环境下关闭磁盘持久化（path_provider 在 widget test 中不可用）
  bool testMode = false;

  /// 一次性提示（如「眩晕触发」），由界面消费后清空
  String? toast;

  String? takeToast() {
    final t = toast;
    toast = null;
    return t;
  }

  File? _file;

  /// 串行化所有写入，避免并发 save 交错写坏文件
  Future<void> _saveChain = Future<void>.value();

  Character? get current {
    if (characters.isEmpty) return null;
    final id = currentId;
    if (id != null) {
      for (final c in characters) {
        if (c.id == id) return c;
      }
    }
    final def = characters.firstWhere(
      (e) => e.isDefault,
      orElse: () => characters.first,
    );
    return def;
  }

  Future<void> load() async {
    if (testMode) {
      characters
        ..clear()
        ..add(seedKane());
      currentId = characters.first.id;
      loaded = true;
      notifyListeners();
      return;
    }
    var needsSave = false;
    // 文件存在且成功解析（即使角色列表为空）时置 true；用于区分「用户清空了角色」
    // 与「首次启动/文件损坏」——前者不应自动补回内置演示数据
    var hadData = false;
    try {
      final dir = await getApplicationSupportDirectory();
      _file = File('${dir.path}/fu_characters.json');
      if (await _file!.exists()) {
        final raw = await _file!.readAsString();
        Map<String, dynamic>? data;
        try {
          data = jsonDecode(raw) as Map<String, dynamic>;
        } catch (e) {
          // 解析失败：绝不覆盖原文件，改名留档后再回退内置备份
          debugPrint('load parse failed: $e');
          await _quarantine(_file!, 'corrupt');
          toast = '存档文件损坏，已另存为备份（.corrupt-*.bak）';
          needsSave = true;
          data = null;
        }
        if (data != null) {
          final list = (data['characters'] as List?) ?? [];
          try {
            // 先完整解析到临时表，任一元素/字段类型出错整体放弃，避免半加载
            final loadedChars = <Character>[];
            for (final e in list) {
              loadedChars.add(Character.fromJson(e as Map<String, dynamic>));
            }
            characters
              ..clear()
              ..addAll(loadedChars);
            currentId = data['currentId'] as String?;
            refillOnLevelUp = data['refillOnLevelUp'] as bool? ?? true;
            final dark = data['darkMode'] as bool? ?? true;
            darkMode.value = dark;
            applyDarkMode(dark);
            final version = (data['schemaVersion'] as num?)?.toInt() ?? 1;
            if (version < 5) {
              // 旧版本：复制一份原文件留档（不破坏原文件），随后原子写入 v5。
              // 先拷贝后写，任何时刻原始数据都还在，不会出现“主文件缺失”窗口。
              await _archiveCopy(_file!, 'pre-v5');
              needsSave = true;
            }
            hadData = true;
          } catch (e) {
            // 字段/元素类型不符（合法 JSON 但内容损坏）：隔离原文件，绝不覆盖用户数据
            debugPrint('load item failed: $e');
            await _quarantine(_file!, 'corrupt');
            toast = '存档内容损坏，已另存为备份（.corrupt-*.bak）';
            characters.clear();
            currentId = null;
          }
        }
      }
    } catch (e) {
      debugPrint('load failed: $e');
    }
    if (characters.isEmpty && !hadData) {
      _loadBackup();
      needsSave = true;
    }
    currentId ??= current?.id;
    loaded = true;
    notifyListeners();
    if (needsSave) await save();
  }

  /// 把当前存档文件改名留档（不删除），用于解析失败/旧版本迁移前的保护
  Future<void> _quarantine(File f, String reason) async {
    try {
      if (!await f.exists()) return;
      final ts = DateTime.now().millisecondsSinceEpoch;
      await f.rename('${f.path}.$reason-$ts.bak');
      _file = File(f.path); // 指向原路径（此时已不存在，后续写入会重建）
    } catch (e) {
      debugPrint('quarantine failed: $e');
    }
  }

  /// 复制一份当前存档留档（保留原文件；用于旧版本迁移等非破坏性场景）
  Future<void> _archiveCopy(File f, String reason) async {
    try {
      if (!await f.exists()) return;
      final ts = DateTime.now().millisecondsSinceEpoch;
      await f.copy('${f.path}.$reason-$ts.bak');
    } catch (e) {
      debugPrint('archive copy failed: $e');
    }
  }

  /// 读内置备份（lib/rules/backup_data.dart）
  void _loadBackup() {
    try {
      final data = jsonDecode(kBackupJson) as Map<String, dynamic>;
      final list = (data['characters'] as List?) ?? [];
      if (list.isEmpty) return;
      final loadedChars = <Character>[];
      for (final e in list) {
        loadedChars.add(Character.fromJson(e as Map<String, dynamic>));
      }
      characters
        ..clear()
        ..addAll(loadedChars);
      refillOnLevelUp = data['refillOnLevelUp'] as bool? ?? true;
      currentId = characters.firstWhere(
        (e) => e.isDefault,
        orElse: () => characters.first,
      ).id;
    } catch (e) {
      debugPrint('backup load failed: $e');
    }
  }

  Future<void> save() {
    if (testMode) return Future<void>.value();
    // 串行化：每个写入排队，避免并发写交错损坏文件
    _saveChain = _saveChain.then((_) => _saveNow()).catchError((Object e) {
      debugPrint('save failed: $e');
    });
    return _saveChain;
  }

  Future<void> _saveNow() async {
    try {
      if (_file == null) {
        final dir = await getApplicationSupportDirectory();
        _file = File('${dir.path}/fu_characters.json');
      }
      final target = _file!;
      final json = jsonEncode({
        'schemaVersion': 5,
        'currentId': currentId,
        'refillOnLevelUp': refillOnLevelUp,
        'darkMode': darkMode.value,
        'characters': characters.map((e) => e.toJson()).toList(),
      });
      // 原子写：先写临时文件并 flush，成功后再替换目标；保留一份上次的正常副本
      final tmp = File('${target.path}.tmp');
      await tmp.writeAsString(json, flush: true);
      if (await target.exists()) {
        try {
          await target.copy('${target.path}.bak');
        } catch (_) {}
      }
      await tmp.rename(target.path);
    } catch (e) {
      debugPrint('save failed: $e');
    }
  }

  void touch() {
    notifyListeners();
    save();
  }

  /// 切换明暗主题（同时刷新色板、通知界面重绘、落盘）
  void setDarkMode(bool dark) {
    if (darkMode.value == dark) return;
    applyDarkMode(dark);
    darkMode.value = dark;
    notifyListeners();
    save();
  }

  // ---------- 角色管理 ----------

  void setCurrent(String id) {
    if (!characters.any((e) => e.id == id)) return;
    currentId = id;
    touch();
  }

  void setDefault(String id) {
    for (final c in characters) {
      c.isDefault = c.id == id;
    }
    currentId = id;
    touch();
  }

  void addCharacter(Character c) {
    if (c.isDefault) {
      for (final e in characters) {
        e.isDefault = false;
      }
    }
    characters.add(c);
    currentId = c.id;
    touch();
  }

  void duplicate(Character c) {
    final copy = c.deepCopy();
    characters.add(copy);
    touch();
  }

  void remove(Character c) {
    characters.removeWhere((e) => e.id == c.id);
    if (characters.isEmpty) {
      characters.add(seedKane());
    }
    if (currentId == c.id) currentId = characters.first.id;
    if (!characters.any((e) => e.isDefault)) {
      characters.first.isDefault = true;
    }
    touch();
  }

  // ---------- 数值变动 ----------

  int maxOf(Character c, String target) {
    final d = derive(c);
    switch (target) {
      case 'hp':
        return d.hpMax;
      case 'mp':
        return d.mpMax;
      case 'supply':
        return d.supplyMax;
      default:
        return 999999999;
    }
  }

  int valueOf(Character c, String target) {
    switch (target) {
      case 'hp':
        return c.hpCur;
      case 'mp':
        return c.mpCur;
      case 'supply':
        return c.supplyCur;
      case 'fate':
        return c.fateCur;
      case 'gold':
        return c.gold;
      case 'exp':
        return c.expInLevel;
      default:
        return 0;
    }
  }

  void setValue(Character c, String target, int value) {
    final max = maxOf(c, target);
    final v = value < 0 ? 0 : (value > max ? max : value);
    _write(c, target, v);
    touch();
  }

  /// 返回被截断后的实际变化量
  int applyDelta(Character c, String target, int delta, {String note = ''}) {
    final changed = _applyDeltaCore(c, target, delta, note: note);
    if (changed != 0) touch();
    return changed;
  }

  /// 仅做数值变动与流水，不通知/不落盘（供需要多次改动合并成一次保存的场景）
  int _applyDeltaCore(Character c, String target, int delta,
      {String note = ''}) {
    final before = valueOf(c, target);
    final max = maxOf(c, target);
    var after = before + delta;
    if (after > max) after = max;
    if (after < 0) after = 0;
    if (after == before) return 0;

    _write(c, target, after);
    c.log.add(LogEntry(
      id: newId(),
      at: DateTime.now().millisecondsSinceEpoch,
      target: target,
      delta: after - before,
      before: before,
      after: after,
      note: note,
    ));
    return after - before;
  }

  /// 喝药：消耗物资点回复 HP/MP，返回失败原因（null 表示成功）
  String? usePotion(Character c, String target,
      {int supplyCost = 3, int amount = 50}) {
    final d = derive(c);
    final max = target == 'hp' ? d.hpMax : d.mpMax;
    final cur = target == 'hp' ? c.hpCur : c.mpCur;
    final label = target == 'hp' ? 'HP' : 'MP';
    if (cur >= max) {
      toast = '$label 已满，无需喝药';
      notifyListeners();
      return '$label 已满';
    }
    if (c.supplyCur < supplyCost) {
      toast = '物资点不足（需要 $supplyCost，当前 ${c.supplyCur}）';
      notifyListeners();
      return '物资点不足';
    }
    final potion = target == 'hp' ? '血药' : '蓝药';
    // 扣物资与回血在内存中一次完成，只落盘一次（避免中途被杀导致"只扣不回"）
    _applyDeltaCore(c, 'supply', -supplyCost, note: '$potion −$supplyCost 物资点');
    _applyDeltaCore(c, target, amount, note: '$potion +$amount $label');
    touch();
    return null;
  }

  // ---------- 负面状态 ----------

  void addState(Character c, String name,
      {int max = 100, int step = 10, int value = 0, String kind = 'debuff'}) {
    c.states.add(StatusEffect(
      name: name,
      value: value,
      max: max,
      step: step,
      kind: kind,
    ));
    touch();
  }

  void removeState(Character c, StatusEffect st) {
    c.states.remove(st);
    touch();
  }

  /// 状态数值增减；满值时按 autoClear 触发一次并清零
  int applyStateDelta(Character c, StatusEffect st, int delta) {
    // 防御脏数据：上限/步进非正时视为不可用状态，直接归零，避免每次加值都误触发
    if (st.max <= 0) {
      st.value = 0;
      touch();
      return 0;
    }
    final before = st.value;
    var after = before + delta;
    var triggered = false;

    if (after >= st.max && st.autoClear) {
      after = 0;
      triggered = true;
    } else if (after > st.max) {
      after = st.max;
    }
    if (after < 0) after = 0;
    if (after == before && !triggered) return 0;

    st.value = after;
    c.log.add(LogEntry(
      id: newId(),
      at: DateTime.now().millisecondsSinceEpoch,
      target: 'state',
      delta: after - before,
      before: before,
      after: after,
      note: triggered ? '${st.name} 触发，数值清零' : st.name,
      ref: st.id,
    ));
    if (triggered) {
      toast = '「${st.name}」已满 ${st.max}，触发一次并清零';
    }
    touch();
    return after - before;
  }

  // ---------- 属性临时加成 ----------

  void addAttrBuff(Character c, String name, String target, int delta) {
    c.attrBuffs.add(AttrBuff(name: name, target: target, delta: delta));
    clampAll(c);
    touch();
  }

  void removeAttrBuff(Character c, AttrBuff b) {
    c.attrBuffs.remove(b);
    clampAll(c);
    touch();
  }

  void setAttrBuffDelta(Character c, AttrBuff b, int delta) {
    // 归零的加成没有意义，直接移除，避免残留无效条目
    if (delta == 0) {
      removeAttrBuff(c, b);
      return;
    }
    b.delta = delta;
    clampAll(c);
    touch();
  }

  void setStateValue(Character c, StatusEffect st, int v) {
    final max = st.max <= 0 ? 0 : st.max;
    st.value = v < 0 ? 0 : (v > max ? max : v);
    touch();
  }

  /// 按消耗扣资源（技能用），不足时返回 false
  bool spend(Character c, String target, int amount, String note) {
    if (amount <= 0) return true;
    if (valueOf(c, target) < amount) return false;
    applyDelta(c, target, -amount, note: note);
    return true;
  }

  void _write(Character c, String target, int v) {
    switch (target) {
      case 'hp':
        c.hpCur = v;
        break;
      case 'mp':
        c.mpCur = v;
        break;
      case 'supply':
        c.supplyCur = v;
        break;
      case 'fate':
        c.fateCur = v;
        break;
      case 'gold':
        c.gold = v;
        break;
      case 'exp':
        c.expInLevel = v;
        break;
    }
  }

  bool undoLast(Character c) {
    if (c.log.isEmpty) return false;
    final last = c.log.last;
    if (last.locked) return false;
    if (last.target == 'level') return false;
    if (last.target == 'state') {
      for (final st in c.states) {
        if (st.id == last.ref) {
          st.value = last.before;
          break;
        }
      }
      c.log.removeLast();
      touch();
      return true;
    }
    _write(c, last.target, last.before);
    c.log.removeLast();
    touch();
    return true;
  }

  void clearLog(Character c) {
    c.log.clear();
    touch();
  }

  /// 重算上限后补齐当前值（例如改了属性/装备）
  void clampAll(Character c) {
    final d = derive(c);
    if (c.hpCur > d.hpMax) c.hpCur = d.hpMax;
    if (c.mpCur > d.mpMax) c.mpCur = d.mpMax;
    if (c.supplyCur > d.supplyMax) c.supplyCur = d.supplyMax;
    for (final st in c.states) {
      if (st.value > st.max) st.value = st.max;
      if (st.value < 0) st.value = 0;
    }
    if (c.hpCur < 0) c.hpCur = 0;
    if (c.mpCur < 0) c.mpCur = 0;
  }

  // ---------- 备份 ----------

  String exportJson() => const JsonEncoder.withIndent('  ').convert({
        'schemaVersion': 5,
        'exportedAt': DateTime.now().toIso8601String(),
        'app': 'FU Character Card',
        'refillOnLevelUp': refillOnLevelUp,
        'characters': characters.map((e) => e.toJson()).toList(),
      });

  /// 导出单张角色卡（与整包备份同一套 schema，便于再用「导入单个角色」读回）
  String exportCharacterJson(Character c) =>
      const JsonEncoder.withIndent('  ').convert({
        'schemaVersion': 5,
        'exportedAt': DateTime.now().toIso8601String(),
        'app': 'FU Character Card',
        'type': 'single-character',
        'characters': [c.toJson()],
      });

  /// 返回导入的角色数量；失败返回 -1
  int importJson(String raw) {
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final list = (data['characters'] as List?) ?? [];
      if (list.isEmpty) return -1;
      // 先完整解析到临时表，任一元素出错则整体放弃，避免半导入
      final loadedChars = <Character>[];
      for (final e in list) {
        loadedChars.add(Character.fromJson(e as Map<String, dynamic>));
      }
      characters
        ..clear()
        ..addAll(loadedChars);
      refillOnLevelUp = data['refillOnLevelUp'] as bool? ?? true;
      if (!characters.any((e) => e.isDefault)) characters.first.isDefault = true;
      currentId = characters.firstWhere((e) => e.isDefault).id;
      touch();
      return characters.length;
    } catch (e) {
      return -1;
    }
  }

}

