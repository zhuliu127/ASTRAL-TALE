import 'package:flutter/material.dart';

import '../repo/store.dart';
import '../rules/derive.dart';
import '../rules/libraries.dart';
import '../rules/models.dart';
import 'widgets.dart';
import 'theme.dart';

class EquipmentTab extends StatelessWidget {
  const EquipmentTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        final c = app.current;
        if (c == null) {
          return const EmptyArt(
            asset: 'assets/textures/empty_astrolabe.png',
            text: '还没有角色卡\n去「角色」页新建一位冒险者',
          );
        }
        final d = derive(c);
        return ListView(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 28),
          children: [
            Row(
              children: [
                Text('装备', style: displayStyle(17.5, letterSpacing: 2)),
                const Spacer(),
                Text(
                  '物防 ${d.def}　魔防 ${d.mdef}',
                  style:  TextStyle(fontSize: 12, color: kMuted),
                ),
              ],
            ),
            const SizedBox(height: 2),
             Text(
              '装备自带的物防/魔防修正会自动计入面板，不要在角色编辑的「修正」里重复填',
              style: TextStyle(fontSize: 11, color: kMuted),
            ),
            const SizedBox(height: 10),
            for (final slot in kSlots) ...[
              _slotRow(context, app, c, slot, c.equipment.where((e) => e.slot == slot).toList()),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }

  void _addToSlot(BuildContext context, AppState app, Character c, String slot) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: kSheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
              child: Row(
                children: [
                  Text(
                    '添加装备 · $slot',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined, size: 20),
              title: const Text('从装备库选择', style: TextStyle(fontSize: 14)),
              subtitle: Text(
                '${kEquipLib.length} 件预置装备',
                style: const TextStyle(fontSize: 11),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickFromLib(context, app, c, slot);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined, size: 20),
              title: const Text('自定义装备', style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(ctx);
                _edit(context, app, c, EquipItem(slot: slot));
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _pickFromLib(BuildContext context, AppState app, Character c, String slot) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        builder: (ctx, controller) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                children: [
                  const Text(
                    '装备库',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Text(
                    '点选即填入 $slot',
                    style:  TextStyle(fontSize: 11.5, color: kMuted),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
                itemCount: kEquipLib.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final t = kEquipLib[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      // 同一部位同名装备只允许一件，避免重复堆叠属性
                      if (c.equipment
                          .any((e) => e.slot == slot && e.name == t.name)) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(content: Text('该部位已有「${t.name}」，不再重复添加')),
                        );
                        return;
                      }
                      final item = EquipItem(
                        slot: slot,
                        name: t.name,
                        type: t.type,
                        element: t.element,
                        checkAttr: [...t.checkAttr],
                        damage: t.damage,
                        traits: [...t.traits],
                        defMod: t.defMod,
                        mdefMod: t.mdefMod,
                      );
                      c.equipment.add(item);
                      app.clampAll(c);
                      app.touch();
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kHairline, width: 0.8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                t.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                t.type,
                                style:  TextStyle(
                                    fontSize: 10.5, color: kMuted),
                              ),
                              const Spacer(),
                              if (t.defMod != 0 || t.mdefMod != 0)
                                Text(
                                  [
                                    if (t.defMod != 0) '物防+${t.defMod}',
                                    if (t.mdefMod != 0) '魔防+${t.mdefMod}',
                                  ].join(' '),
                                  style:  TextStyle(
                                    fontSize: 10.5,
                                    color: kAccent,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            [
                              if (t.element.isNotEmpty) t.element,
                              if (t.damage.isNotEmpty) '伤害 ${t.damage}',
                              if (t.traits.isNotEmpty) t.traits.join('、'),
                              '部位 ${t.slot}',
                            ].join('　·　'),
                            style:  TextStyle(
                              fontSize: 11,
                              height: 1.5,
                              color: kMuted2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slotRow(BuildContext context, AppState app, Character c, String slot,
      List<EquipItem> items) {
    if (items.isEmpty) {
      return InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _addToSlot(context, app, c, slot),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kHairline, width: 0.8),
          ),
          child: Row(
            children: [
              Text(
                slot,
                style:  TextStyle(fontSize: 12, color: kFaint),
              ),
              const Spacer(),
               Text(
                '空 · 点此添加',
                style: TextStyle(fontSize: 12, color: kFaint),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      children: items.map((e) => _itemCard(context, app, c, e)).toList(),
    );
  }

  Widget _itemCard(BuildContext context, AppState app, Character c, EquipItem e) {
    final mods = <String>[
      if (e.defMod != 0) '物防 ${e.defMod > 0 ? '+' : ''}${e.defMod}',
      if (e.mdefMod != 0) '魔防 ${e.mdefMod > 0 ? '+' : ''}${e.mdefMod}',
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _edit(context, app, c, e),
        onLongPress: () => _remove(context, app, c, e),
        child: SectionCard(
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: kSurfaceAlt,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      e.slot,
                      style:  TextStyle(fontSize: 10.5, color: kText),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      e.name.isEmpty ? '（未命名装备）' : e.name,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    e.type,
                    style:  TextStyle(fontSize: 11, color: kMuted),
                  ),
                ],
              ),
              if (e.element.isNotEmpty ||
                  e.checkAttr.isNotEmpty ||
                  e.damage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    [
                      if (e.element.isNotEmpty) '属性 ${e.element}',
                      if (e.checkAttr.isNotEmpty)
                        '检定 ${e.checkAttr.map((x) => kAttrNames[x] ?? x).join('+')}',
                      if (e.damage.isNotEmpty) '伤害 ${e.damage}',
                    ].join('　·　'),
                    style:  TextStyle(fontSize: 11.5, color: kMuted2),
                  ),
                ),
              if (e.traits.isNotEmpty || e.other.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    children: [
                      ...e.traits.map((t) => _chip(t, kFateDim, kFate)),
                      if (e.other.isNotEmpty)
                        _chip(e.other, kSurfaceAlt, kText),
                    ],
                  ),
                ),
              if (mods.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    mods.join('　'),
                    style:  TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: kAccent,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(fontSize: 10.5, color: fg)),
    );
  }

  void _remove(BuildContext context, AppState app, Character c, EquipItem e) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('移除装备', style: TextStyle(fontSize: 16)),
        content: Text('确定移除「${e.name}」？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kDanger),
            onPressed: () {
              c.equipment.remove(e);
              app.clampAll(c);
              app.touch();
              Navigator.pop(ctx);
            },
            child: const Text('移除'),
          ),
        ],
      ),
    );
  }

  void _edit(BuildContext context, AppState app, Character c, EquipItem item) {
    final isNew = !c.equipment.contains(item);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EquipEditSheet(
        item: item,
        isNew: isNew,
        onSave: (v) {
          if (isNew) c.equipment.add(v);
          app.clampAll(c);
          app.touch();
        },
        onDelete: isNew
            ? null
            : () {
                c.equipment.remove(item);
                app.clampAll(c);
                app.touch();
              },
      ),
    );
  }
}

class _EquipEditSheet extends StatefulWidget {
  final EquipItem item;
  final bool isNew;
  final ValueChanged<EquipItem> onSave;
  final VoidCallback? onDelete;

  const _EquipEditSheet({
    required this.item,
    required this.isNew,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<_EquipEditSheet> createState() => _EquipEditSheetState();
}

class _EquipEditSheetState extends State<_EquipEditSheet> {
  late TextEditingController _name, _damage, _traits, _other;
  late String _elementValue;
  late String _slot, _type;
  late Set<String> _attrs;
  late int _defMod, _mdefMod;

  @override
  void initState() {
    super.initState();
    final e = widget.item;
    _name = TextEditingController(text: e.name);
    _elementValue = kElements.contains(e.element) ? e.element : '';
    _damage = TextEditingController(text: e.damage);
    _traits = TextEditingController(text: e.traits.join('、'));
    _other = TextEditingController(text: e.other);
    _slot = e.slot.isEmpty ? kSlots.last : e.slot;
    _type = e.type.isEmpty ? '武器' : e.type;
    _attrs = {...e.checkAttr};
    _defMod = e.defMod;
    _mdefMod = e.mdefMod;
  }

  @override
  void dispose() {
    _name.dispose();
    _damage.dispose();
    _traits.dispose();
    _other.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isNew ? '添加装备' : '编辑装备',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: '装备名',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ddField<String>(
                      value: _slot,
                      items: kSlots,
                      label: '部位',
                      onChanged: (v) => setState(() => _slot = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ddField<String>(
                      value: _type,
                      items: const ['武器', '防具', '首饰'],
                      label: '类型',
                      onChanged: (v) => setState(() => _type = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ddField<String>(
                      value: _elementValue,
                      items: ['', ...kElements],
                      label: '属性',
                      display: (e) => e.isEmpty ? '无' : e,
                      onChanged: (v) => setState(() => _elementValue = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _damage,
                      decoration: const InputDecoration(
                        labelText: '伤害（高值+10）',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
               Text('检定属性', style: TextStyle(fontSize: 12, color: kMuted)),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                children: kAttrNames.entries.map((e) {
                  return FilterChip(
                    label: Text(e.value, style: const TextStyle(fontSize: 12)),
                    selected: _attrs.contains(e.key),
                    onSelected: (v) => setState(() {
                      if (v) {
                        _attrs.add(e.key);
                      } else {
                        _attrs.remove(e.key);
                      }
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _traits,
                decoration: const InputDecoration(
                  labelText: '专属词条（多个用、分隔）',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _other,
                decoration: const InputDecoration(
                  labelText: '其他效果',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _modRow('物防修正', _defMod, (v) => setState(() => _defMod = v))),
                  const SizedBox(width: 12),
                  Expanded(child: _modRow('魔防修正', _mdefMod, (v) => setState(() => _mdefMod = v))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (widget.onDelete != null)
                    TextButton(
                      onPressed: () {
                        widget.onDelete!();
                        Navigator.pop(context);
                      },
                      child:  Text('移除', style: TextStyle(color: kDanger)),
                    ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      final e = widget.item;
                      e.name = _name.text.trim().isEmpty ? '装备' : _name.text.trim();
                      e.slot = _slot;
                      e.type = _type;
                      e.element = _elementValue;
                      e.damage = _damage.text.trim();
                      e.checkAttr = _attrs.toList();
                      e.traits = _traits.text
                          .split(RegExp(r'[、,，]'))
                          .map((s) => s.trim())
                          .where((s) => s.isNotEmpty)
                          .toList();
                      e.other = _other.text.trim();
                      e.defMod = _defMod;
                      e.mdefMod = _mdefMod;
                      widget.onSave(e);
                      Navigator.pop(context);
                    },
                    child: const Text('保存'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modRow(String label, int value, ValueChanged<int> onChanged) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(fontSize: 12.5)),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: () => onChanged(value - 1),
          icon: const Icon(Icons.remove_circle_outline, size: 20),
        ),
        Text('$value', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: () => onChanged(value + 1),
          icon: const Icon(Icons.add_circle_outline, size: 20),
        ),
      ],
    );
  }
}
