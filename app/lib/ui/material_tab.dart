import 'package:flutter/material.dart';

import '../repo/store.dart';
import '../rules/libraries.dart';
import '../rules/models.dart';
import 'widgets.dart';
import 'theme.dart';

class MaterialTab extends StatelessWidget {
  const MaterialTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        final c = app.current;
        if (c == null) return const Center(child: Text('还没有角色卡'));
        final totalValue = c.materials.fold<int>(0, (a, m) => a + m.value * m.qty);
        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 96),
              children: [
                Row(
                  children: [
                    Text('素材背包', style: displayStyle(17.5, letterSpacing: 2)),
                    const SizedBox(width: 8),
                    Text(
                      '${c.materials.length} 种',
                      style:  TextStyle(fontSize: 12, color: kMuted),
                    ),
                    const Spacer(),
                    Text(
                      '价值 $totalValue G',
                      style:  TextStyle(fontSize: 12, color: kMuted),
                    ),
                    if (c.materials.any((m) => m.qty <= 0))
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 30),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => _purgeEmpty(context, app, c),
                        child: Text(
                          '清理已用完 ${c.materials.where((m) => m.qty <= 0).length}',
                          style:  TextStyle(
                              fontSize: 11.5, color: kDanger),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                 Text(
                  '长按素材或点「⋮」可删除；用完（数量 0）的也能删掉',
                  style: TextStyle(fontSize: 11, color: kFaint),
                ),
                const SizedBox(height: 8),
                if (c.materials.isEmpty)
                   const EmptyArt(
                    asset: 'assets/textures/empty_satchel.png',
                    text: '背包空空的\n点右下角添加素材',
                    padding: EdgeInsets.only(top: 32, bottom: 12),
                  ),
                for (final m in c.materials) ...[
                  _row(context, app, c, m),
                  const SizedBox(height: 8),
                ],
              ],
            ),
            Positioned(
              right: 16,
              bottom: 20,
              child: FloatingActionButton.extended(
                heroTag: 'addMat',
                onPressed: () => _addMenu(context, app, c),
                icon: const Icon(Icons.add),
                label: const Text('添加素材'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, AppState app, Character c, MaterialItem m) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _edit(context, app, c, m),
      onLongPress: () => _confirmDelete(context, app, c, m),
      child: SectionCard(
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        m.name.isEmpty ? '（未命名）' : m.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (m.level > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: kSurfaceAlt,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Lv${m.level}',
                            style:  TextStyle(fontSize: 10, color: kText),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    [
                      if (m.element.isNotEmpty) m.element,
                      if (m.type.isNotEmpty) m.type,
                      if (m.part.isNotEmpty) '→${m.part}',
                      if (m.tendency.isNotEmpty) '倾向${m.tendency}',
                      if (m.value > 0) '${m.value}G',
                    ].join('　·　'),
                    style:  TextStyle(fontSize: 11, color: kMuted),
                  ),
                ],
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () {
                if (m.qty > 0) {
                  m.qty -= 1;
                  app.touch();
                }
              },
              icon: const Icon(Icons.remove_circle_outline, size: 20),
            ),
            SizedBox(
              width: 26,
              child: Text(
                '${m.qty}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () {
                m.qty += 1;
                app.touch();
              },
              icon: const Icon(Icons.add_circle_outline, size: 20),
            ),
            IconButton(
              key: ValueKey('mat_menu_${m.id}'),
              visualDensity: VisualDensity.compact,
              tooltip: '更多',
              onPressed: () => _rowMenu(context, app, c, m),
              icon: const Icon(Icons.more_vert, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  void _rowMenu(BuildContext context, AppState app, Character c, MaterialItem m) {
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
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Row(
                children: [
                  Text(
                    m.name.isEmpty ? '素材' : m.name,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '数量 ${m.qty}',
                    style:  TextStyle(fontSize: 11.5, color: kMuted),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined, size: 20),
              title: const Text('编辑', style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(ctx);
                _edit(context, app, c, m);
              },
            ),
            ListTile(
              leading:  Icon(Icons.delete_outline, size: 20, color: kDanger),
              title:  Text('删除素材',
                  style: TextStyle(fontSize: 14, color: kDanger)),
              subtitle: Text(
                m.qty > 0 ? '当前还有 ${m.qty} 个，删掉后不再出现在背包' : '数量为 0，可安全删除',
                style: const TextStyle(fontSize: 11),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _confirmDelete(context, app, c, m);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, AppState app, Character c, MaterialItem m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除素材', style: TextStyle(fontSize: 16)),
        content: Text(
          m.qty > 0
              ? '「${m.name}」还有 ${m.qty} 个，删除后将从背包移除，无法恢复。'
              : '「${m.name}」数量为 0，确认从背包移除？',
          style: const TextStyle(fontSize: 13, height: 1.6),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('保留')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kDanger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    c.materials.remove(m);
    app.touch();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已删除「${m.name}」')),
      );
    }
  }

  void _purgeEmpty(BuildContext context, AppState app, Character c) {
    final empty = c.materials.where((m) => m.qty <= 0).toList();
    if (empty.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清理已用完素材', style: TextStyle(fontSize: 16)),
        content: Text(
          '将删除 ${empty.length} 个数量为 0 的素材：\n'
          '${empty.map((e) => '· ${e.name}').join('\n')}',
          style: const TextStyle(fontSize: 13, height: 1.7),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kDanger),
            onPressed: () {
              c.materials.removeWhere((m) => m.qty <= 0);
              app.touch();
              Navigator.pop(ctx);
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  void _addMenu(BuildContext context, AppState app, Character c) {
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
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined, size: 20),
              title: const Text('从素材库选择', style: TextStyle(fontSize: 14)),
              subtitle: Text(
                '${kMaterialLib.length} 种常用素材',
                style: const TextStyle(fontSize: 11),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickFromLib(context, app, c);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined, size: 20),
              title: const Text('自定义素材', style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(ctx);
                _edit(context, app, c, null);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _pickFromLib(BuildContext context, AppState app, Character c) {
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
                    '素材库',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                   Text(
                    '已有同名素材则数量 +1',
                    style: TextStyle(fontSize: 11.5, color: kMuted),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
                itemCount: kMaterialLib.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final t = kMaterialLib[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      // 只有名称+属性+等级+部位+类型+价值全相同才视为同一素材，
                      // 否则同名不同属性会被错误合并、丢属性
                      final exist = c.materials
                          .where((m) =>
                              m.name == t.name &&
                              m.element == t.element &&
                              m.level == t.level &&
                              m.part == t.part &&
                              m.type == t.type &&
                              m.value == t.value)
                          .toList();
                      if (exist.isNotEmpty) {
                        exist.first.qty += 1;
                      } else {
                        c.materials.add(MaterialItem(
                          name: t.name,
                          element: t.element,
                          level: t.level,
                          part: t.part,
                          type: t.type,
                          value: t.value,
                          qty: 1,
                        ));
                      }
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
                      child: Row(
                        children: [
                          Text(
                            t.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            [
                              if (t.element.isNotEmpty) t.element,
                              if (t.level > 0) 'Lv${t.level}',
                              if (t.type.isNotEmpty) t.type,
                              if (t.value > 0) '${t.value}G',
                            ].join(' · '),
                            style:  TextStyle(
                                fontSize: 11, color: kMuted),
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

  void _edit(BuildContext context, AppState app, Character c, MaterialItem? m) {
    final item = m ?? MaterialItem();
    final isNew = m == null;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _MaterialEditSheet(
        item: item,
        isNew: isNew,
        onSave: (v) {
          if (isNew) c.materials.add(v);
          app.touch();
        },
        onDelete: isNew
            ? null
            : () {
                c.materials.remove(item);
                app.touch();
              },
      ),
    );
  }
}

class _MaterialEditSheet extends StatefulWidget {
  final MaterialItem item;
  final bool isNew;
  final ValueChanged<MaterialItem> onSave;
  final VoidCallback? onDelete;

  const _MaterialEditSheet({
    required this.item,
    required this.isNew,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<_MaterialEditSheet> createState() => _MaterialEditSheetState();
}

class _MaterialEditSheetState extends State<_MaterialEditSheet> {
  late TextEditingController _name, _value, _typeCtrl;
  late String _element, _part, _tendency, _type;
  late int _level, _qty;

  @override
  void initState() {
    super.initState();
    final m = widget.item;
    _name = TextEditingController(text: m.name);
    _value = TextEditingController(text: '${m.value}');
    _typeCtrl = TextEditingController(text: m.type);
    _element = kElements.contains(m.element) ? m.element : '';
    _part = ['', '武器', '防具', '首饰'].contains(m.part) ? m.part : '';
    _tendency = ['', '敏捷', '洞察', '力量', '意志'].contains(m.tendency)
        ? m.tendency
        : '';
    _type = m.type;
    _level = m.level;
    _qty = m.qty;
  }

  @override
  void dispose() {
    _name.dispose();
    _value.dispose();
    _typeCtrl.dispose();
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
                widget.isNew ? '添加素材' : '编辑素材',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: '素材名',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ddField<String>(
                      value: _element,
                      items: ['', ...kElements],
                      label: '属性',
                      display: (e) => e.isEmpty ? '无' : e,
                      onChanged: (v) => setState(() => _element = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ddField<String>(
                      value: _part,
                      items: const ['', '武器', '防具', '首饰'],
                      label: '锻造部位',
                      display: (e) => e.isEmpty ? '无' : e,
                      onChanged: (v) => setState(() => _part = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _numField('等级', _level, (v) => setState(() => _level = v)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _numField('数量', _qty, (v) => setState(() => _qty = v)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ddField<String>(
                      value: _tendency,
                      items: const ['', '敏捷', '洞察', '力量', '意志'],
                      label: '锻造倾向',
                      display: (e) => e.isEmpty ? '无' : e,
                      onChanged: (v) => setState(() => _tendency = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _value,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '单件价值 G',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _typeCtrl,
                onChanged: (v) => _type = v,
                decoration: const InputDecoration(
                  labelText: '类型（普通 / 铁 / 银 / 属性素材…）',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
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
                      child:  Text('删除', style: TextStyle(color: kDanger)),
                    ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      final m = widget.item;
                      m.name = _name.text.trim().isEmpty ? '素材' : _name.text.trim();
                      m.element = _element;
                      m.part = _part;
                      m.tendency = _tendency;
                      m.type = _type;
                      m.level = _level;
                      m.qty = _qty;
                      final v = int.tryParse(_value.text.trim()) ?? 0;
                      m.value = v < 0 ? 0 : v;
                      widget.onSave(m);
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

  Widget _numField(String label, int value, ValueChanged<int> onChanged) {
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 12.5))),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: () {
            if (value > 0) onChanged(value - 1);
          },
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
