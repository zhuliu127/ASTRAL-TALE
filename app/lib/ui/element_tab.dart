import 'package:flutter/material.dart';

import '../repo/store.dart';
import '../rules/elements.dart';
import '../rules/models.dart';
import 'widgets.dart';
import 'theme.dart';

class ElementTab extends StatefulWidget {
  const ElementTab({super.key});

  @override
  State<ElementTab> createState() => _ElementTabState();
}

class _ElementTabState extends State<ElementTab> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        final current = _selected ??
            (app.current?.element != null && kElements.contains(app.current!.element)
                ? app.current!.element
                : '电');
        final info = elementInfo(current);
        return ListView(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 28),
          children: [
            Text('系别克制', style: displayStyle(17.5, letterSpacing: 2)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: kElements.map((e) {
                final on = e == current;
                return ChoiceChip(
                  label: Text(e, style: const TextStyle(fontSize: 12)),
                  selected: on,
                  onSelected: (_) => setState(() => _selected = e),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            if (info != null) ...[
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          current,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (app.current?.element == current)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: kAccentDim,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child:  Text(
                              '当前角色',
                              style: TextStyle(fontSize: 10, color: kAccent),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _block(
                      title: '克制（可压制）',
                      items: info.strong,
                      color: kAccent,
                      bg: kAccentDim,
                    ),
                    const SizedBox(height: 10),
                    _block(
                      title: '被克制（被压制）',
                      items: info.weak,
                      color: kHp,
                      bg: kHpDim,
                    ),
                    if (current != '龙') ...[
                      const SizedBox(height: 10),
                      _block(
                        title: '反向：谁克制我',
                        items: kElementsInfo
                            .where((e) => e.strong.contains(current))
                            .map((e) => e.name)
                            .toList(),
                        color: kWarn,
                        bg: kWarnDim,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (info.strong.contains('all（+10%）')) ...[
                SectionCard(
                  child: Text(
                    '「龙」是唯一克制全部系别的属性，但加成是 +10%（不是 1.5 倍），唯一天敌是「冰」。',
                    style:  TextStyle(
                      fontSize: 12,
                      height: 1.6,
                      color: kText,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '规则提醒',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                   Text(
                    '· 克制伤害 ×1.5，抵抗伤害 ×0.5（人物表伤害计算器口径）\n'
                    '· 互相克制：光⇄暗、冰⇄暗、美食⇄机械\n'
                    '· 电 被 水、土 克制；电 克制 超能、飞行、火',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.7,
                      color: kText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _block({
    required String title,
    required List<String> items,
    required Color color,
    required Color bg,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style:  TextStyle(fontSize: 11.5, color: kMuted),
        ),
        const SizedBox(height: 5),
        if (items.isEmpty)
           Text('无', style: TextStyle(fontSize: 12, color: kFaint))
        else
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: items
                .map((e) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        e,
                        style: TextStyle(fontSize: 12, color: color),
                      ),
                    ))
                .toList(),
          ),
      ],
    );
  }
}
