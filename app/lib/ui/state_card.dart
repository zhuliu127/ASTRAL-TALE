import 'package:flutter/material.dart';

import '../repo/store.dart';
import '../rules/models.dart';
import 'widgets.dart';
import 'theme.dart';

Color get _stateColor => kWarn;

/// 面板上的「负面状态」卡片：眩晕只是其中一种，可自定义增删
class StateCard extends StatelessWidget {
  final Character character;
  const StateCard({super.key, required this.character});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        final c = character;
        return SectionCard(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: PaneTitle('状态', color: _stateColor),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${c.states.where((s) => s.value > 0).length}/${c.states.length}',
                    style:  TextStyle(fontSize: 11, color: kMuted),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.only(left: 8, right: 4),
                      minimumSize: const Size(0, 26),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => _addState(context, app, c),
                    icon:  Icon(Icons.add, size: 15, color: kGold),
                    label: const Text('添加', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
               Padding(
                padding: EdgeInsets.only(top: 1, bottom: 2),
                child: Text(
                  '▼ 负面　▲ 增益',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, color: kFaint, letterSpacing: 0.8),
                ),
              ),
              if (c.states.isEmpty)
                 Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    '当前没有状态',
                    style: TextStyle(fontSize: 12, color: kFaint),
                  ),
                ),
              for (var i = 0; i < c.states.length; i++) ...[
                if (i > 0) const Divider(height: 14, thickness: 0.5),
                _stateRow(context, app, c, c.states[i]),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _stateRow(
      BuildContext context, AppState app, Character c, StatusEffect st) {
    final ratio = st.max <= 0 ? 0.0 : (st.value / st.max).clamp(0.0, 1.0);
    final active = st.value > 0;
    final color = st.isBuff ? kAccent : _stateColor;
    final bg = st.isBuff ? kAccentDim : kWarnDim;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: active ? bg : kSurfaceAlt,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${st.isBuff ? '▲ ' : '▼ '}${st.name}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: active ? color : kMuted,
                ),
              ),
            ),
            const Spacer(),
            Text(
              '${st.value}',
              style: TextStyle(
                fontSize: 18,
                height: 1.1,
                fontWeight: FontWeight.w600,
                color: active ? color : kFaint,
              ),
            ),
            Text(
              ' / ${st.max}',
              style:  TextStyle(fontSize: 11, color: kMuted),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
              onPressed: () => _menu(context, app, c, st),
              icon:  Icon(Icons.more_vert, size: 16, color: kMuted),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: GaugeBar(
                ratio: ratio.toDouble(),
                color: active ? color : kFaint,
                track: kSurfaceAlt,
                height: 7,
                ticks: false,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 62,
              child: StepButton(
                key: ValueKey('state_down_${st.id}'),
                label: '−${st.step}',
                background: bg,
                foreground: color,
                onStep: () => app.applyStateDelta(c, st, -st.step),
                onHold: () => app.applyStateDelta(c, st, -1),
              ),
            ),
            const SizedBox(width: 5),
            SizedBox(
              width: 62,
              child: StepButton(
                key: ValueKey('state_up_${st.id}'),
                label: '+${st.step}',
                background: bg,
                foreground: color,
                onStep: () => app.applyStateDelta(c, st, st.step),
                onHold: () => app.applyStateDelta(c, st, 1),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _menu(BuildContext context, AppState app, Character c, StatusEffect st) {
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
                    st.name,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${st.value} / ${st.max}',
                    style:  TextStyle(fontSize: 12, color: kMuted),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.tune, size: 20),
              title: const Text('改上限 / 步进 / 名称', style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(ctx);
                _editState(context, app, c, st);
              },
            ),
            ListTile(
              leading: const Icon(Icons.refresh, size: 20),
              title: const Text('数值清零', style: TextStyle(fontSize: 14)),
              onTap: () {
                app.setStateValue(c, st, 0);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle_outline, size: 20),
              title: const Text('解除该状态', style: TextStyle(fontSize: 14)),
              onTap: () {
                app.removeState(c, st);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('已解除「${st.name}」')),
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _addState(BuildContext context, AppState app, Character c) {
    String kind = 'debuff';
    String name = kDebuffPresets.first;
    final nameCtrl = TextEditingController(text: name);
    final maxCtrl = TextEditingController(text: '100');
    final stepCtrl = TextEditingController(text: '10');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '添加状态',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('负面 ▼', style: TextStyle(fontSize: 12)),
                      selected: kind == 'debuff',
                      onSelected: (_) => setState(() {
                        kind = 'debuff';
                        name = kDebuffPresets.first;
                        nameCtrl.text = name;
                      }),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('增益 ▲', style: TextStyle(fontSize: 12)),
                      selected: kind == 'buff',
                      onSelected: (_) => setState(() {
                        kind = 'buff';
                        name = kBuffPresets.first;
                        nameCtrl.text = name;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: (kind == 'buff' ? kBuffPresets : kDebuffPresets).map((p) {
                    final on = p == name;
                    return ChoiceChip(
                      label: Text(p, style: const TextStyle(fontSize: 12)),
                      selected: on,
                      onSelected: (_) => setState(() {
                        name = p;
                        nameCtrl.text = p;
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  onChanged: (v) => name = v,
                  decoration: const InputDecoration(
                    labelText: '状态名（可自定义）',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: maxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '上限',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: stepCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '每次步进',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                 Text(
                  '数值累加到上限时会触发一次并自动清零（可在菜单里关掉自动清零）',
                  style: TextStyle(fontSize: 11, color: kMuted),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('取消'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: () {
                          final n = nameCtrl.text.trim();
                          if (n.isEmpty) return;
                          final mx = int.tryParse(maxCtrl.text.trim()) ?? 100;
                          if (mx <= 0) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(content: Text('上限必须大于 0')),
                            );
                            return;
                          }
                          final stp =
                              (int.tryParse(stepCtrl.text.trim()) ?? 10).clamp(1, mx);
                          app.addState(
                            c,
                            n,
                            max: mx,
                            step: stp,
                            kind: kind,
                          );
                          Navigator.pop(ctx);
                        },
                        child: const Text('添加'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      nameCtrl.dispose();
      maxCtrl.dispose();
      stepCtrl.dispose();
    });
  }

  void _editState(
      BuildContext context, AppState app, Character c, StatusEffect st) {
    final nameCtrl = TextEditingController(text: st.name);
    final maxCtrl = TextEditingController(text: '${st.max}');
    final stepCtrl = TextEditingController(text: '${st.step}');
    var autoClear = st.autoClear;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '编辑「${st.name}」',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: '状态名',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: maxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '上限',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: stepCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '每次步进',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: autoClear,
                  onChanged: (v) => setState(() => autoClear = v),
                  title: const Text('满了自动触发并清零',
                      style: TextStyle(fontSize: 13)),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('取消'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: () {
                          final n = nameCtrl.text.trim();
                          final mx = int.tryParse(maxCtrl.text.trim()) ?? st.max;
                          if (mx <= 0) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(content: Text('上限必须大于 0')),
                            );
                            return;
                          }
                          st.name = n.isEmpty ? st.name : n;
                          st.max = mx;
                          st.step =
                              (int.tryParse(stepCtrl.text.trim()) ?? st.step)
                                  .clamp(1, mx);
                          if (st.value > st.max) st.value = st.max;
                          st.autoClear = autoClear;
                          app.clampAll(c);
                          app.touch();
                          Navigator.pop(ctx);
                        },
                        child: const Text('保存'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      nameCtrl.dispose();
      maxCtrl.dispose();
      stepCtrl.dispose();
    });
  }
}
