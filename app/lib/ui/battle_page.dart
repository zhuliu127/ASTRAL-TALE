import 'package:flutter/material.dart';
import 'dart:convert';

import '../repo/store.dart';
import '../rules/derive.dart';
import '../rules/levelup.dart';
import '../rules/models.dart';
import 'character_form_page.dart';
import 'levelup_sheet.dart';
import 'state_card.dart';
import 'temp_panel.dart';
import 'theme.dart';
import 'widgets.dart';

class BattlePage extends StatelessWidget {
  final VoidCallback onOpenRoster;

  const BattlePage({super.key, required this.onOpenRoster});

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
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
          children: [
            _header(context, app, c, d),
            const SizedBox(height: 12),
            TempStatusBar(character: c),
            const SizedBox(height: 10),
            _bigCard(
              context: context,
              app: app,
              c: c,
              target: 'hp',
              title: 'HP',
              caption: '体力',
              value: c.hpCur,
              max: d.hpMax,
              color: kHp,
              barBg: kHpDim,
              steps: const [-10, -5, -1, 1, 5, 10],
              showCrisis: true,
            ),
            const SizedBox(height: 10),
            _bigCard(
              context: context,
              app: app,
              c: c,
              target: 'mp',
              title: 'MP',
              caption: '魔力',
              value: c.mpCur,
              max: d.mpMax,
              color: kMp,
              barBg: kMpDim,
              steps: const [-20, -10, -5, 5, 10, 20],
            ),
            const SizedBox(height: 10),
            _potionRow(context, app, c),
            const SizedBox(height: 10),
            Row(
              children: [
                _miniCard(
                  context, app, c, '物资点', 'supply', c.supplyCur, d.supplyMax,
                  kAccent, Icons.backpack_outlined,
                ),
                const SizedBox(width: 10),
                _miniCard(
                  context, app, c, '物语点', 'fate', c.fateCur, null,
                  kFate, Icons.auto_awesome_outlined,
                ),
              ],
            ),
            const SizedBox(height: 10),
            StateCard(character: c),
            const SizedBox(height: 10),
            AttrBuffCard(character: c),
            const SizedBox(height: 10),
            _goldCard(context, app, c),
            const SizedBox(height: 10),
            SectionCard(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PaneTitle('战斗数值'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      StatPill(label: '物防', value: '${d.def}'),
                      const SizedBox(width: 6),
                      StatPill(label: '魔防', value: '${d.mdef}'),
                      const SizedBox(width: 6),
                      StatPill(label: '先攻', value: '${d.init}'),
                      const SizedBox(width: 6),
                      StatPill(
                        label: '危机值',
                        value: '${d.crisis}',
                        valueColor: kHp,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SectionCard(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PaneTitle('属性'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      StatPill(label: '敏捷', value: _attrText(c.dex, d.effDex)),
                      const SizedBox(width: 6),
                      StatPill(label: '洞察', value: _attrText(c.ins, d.effIns)),
                      const SizedBox(width: 6),
                      StatPill(label: '力量', value: _attrText(c.mig, d.effMig)),
                      const SizedBox(width: 6),
                      StatPill(label: '意志', value: _attrText(c.wil, d.effWil)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _expCard(context, app, c, d),
          ],
        );
      },
    );
  }

  String _attrText(int base, int eff) {
    if (eff == base) return 'd$base';
    return 'd$base${eff > base ? '+' : ''}${eff - base}';
  }

  Widget _header(BuildContext context, AppState app, Character c, Derived d) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 头像 / 等级徽记
        _avatarHeader(c, d),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: displayStyle(20, letterSpacing: 1.2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (c.isDefault) _badge('默认', kWarn, kWarnDim),
                  if (c.element.isNotEmpty) ...[
                    const SizedBox(width: 5),
                    _badge(c.element, kAccent, kAccentDim),
                  ],
                ],
              ),
              const SizedBox(height: 5),
              Text(
                c.classes.isEmpty
                    ? '未选职业'
                    : c.classes.map((e) => '${e.name}${e.level}').join(' / '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:  TextStyle(fontSize: 11.5, color: kMuted),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                   Icon(Icons.bolt, size: 12, color: kGold),
                  const SizedBox(width: 2),
                  Text(
                    '技能点 ${d.spFree} / ${d.spTotal}',
                    style:  TextStyle(fontSize: 11, color: kText),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: '编辑角色',
          visualDensity: VisualDensity.compact,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CharacterFormPage(existing: c)),
          ),
          icon:  Icon(Icons.tune, size: 20, color: kGold),
        ),
      ],
    );
  }

  Widget _avatarHeader(Character c, Derived d) {
    // 等级徽记（无头像时的方形版本 / 有头像时作为角标）
    Widget levelChip({double lvSize = 16, bool compact = false}) {
      return Container(
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 5, vertical: 1)
            : EdgeInsets.zero,
        decoration: compact
            ? BoxDecoration(
                color: kPanelHi,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: kGold.withValues(alpha: 0.7), width: 1),
              )
            : BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [kPanelHiSel, kPanelLoSel],
                ),
                border: Border.all(color: kHairlineStrong, width: 1.1),
                boxShadow: [
                  BoxShadow(
                    color: kGold.withValues(alpha: 0.16),
                    blurRadius: 10,
                    spreadRadius: -2,
                  ),
                ],
              ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Lv ${d.totalLevel}',
                maxLines: 1,
                softWrap: false,
                style: displayStyle(lvSize, color: kGoldBright, letterSpacing: 0.4),
              ),
            ),
            if (!compact) const SizedBox(height: 1),
            if (!compact)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  d.rank,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 9.5,
                    height: 1.1,
                    color: kMuted,
                    letterSpacing: 1.6,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    ImageProvider? img;
    if (c.avatarBase64.isNotEmpty) {
      try {
        img = MemoryImage(base64Decode(c.avatarBase64));
      } catch (_) {
        img = null;
      }
    }
    if (img == null) {
      return SizedBox(width: 52, height: 52, child: Center(child: levelChip()));
    }
    // 圆形头像 + 左下角等级小角标
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: kGold.withValues(alpha: 0.75), width: 1.6),
              boxShadow: [
                BoxShadow(
                  color: kGold.withValues(alpha: 0.18),
                  blurRadius: 10,
                  spreadRadius: -2,
                ),
              ],
              image: DecorationImage(image: img, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: levelChip(compact: true, lvSize: 10.5),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 0.8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.5,
          color: color,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _bigCard({
    required BuildContext context,
    required AppState app,
    required Character c,
    required String target,
    required String title,
    required String caption,
    required int value,
    required int max,
    required Color color,
    required Color barBg,
    required List<int> steps,
    bool showCrisis = false,
  }) {
    final ratio = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                title,
                style: displayStyle(14, color: color, letterSpacing: 2.4),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 1.5),
                child: Text(
                  caption,
                  style:  TextStyle(fontSize: 10, color: kFaint),
                ),
              ),
              const Spacer(),
              Text(
                '$value',
                style: displayStyle(28, color: color, letterSpacing: 0.5),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  ' / $max',
                  style: displayStyle(13, color: kMuted, letterSpacing: 0.3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          GaugeBar(
            ratio: ratio.toDouble(),
            color: color,
            track: barBg,
            height: 11,
            overlay: showCrisis
                ? LayoutBuilder(
                    builder: (ctx, box) => Stack(
                      children: [
                        Positioned(
                          left: box.maxWidth * 0.5 - 0.8,
                          top: 0,
                          child: Container(
                            width: 1.6,
                            height: 11,
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Text(
                '${(ratio * 100).round()}%',
                style:  TextStyle(fontSize: 10, color: kFaint),
              ),
              if (showCrisis) ...[
                const Spacer(),
                Text(
                  '危机线 ${max ~/ 2}',
                  style:  TextStyle(fontSize: 10, color: kFaint),
                ),
              ],
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: StepButton(
                    label: steps[i] > 0 ? '+${steps[i]}' : '${steps[i]}',
                    background: barBg,
                    foreground: color,
                    onStep: () => app.applyDelta(c, target, steps[i]),
                    onHold: () => app.applyDelta(c, target, steps[i] > 0 ? 1 : -1),
                  ),
                ),
              ],
              const SizedBox(width: 5),
              Expanded(
                child: StepButton(
                  label: '自定',
                  onStep: () async {
                    final v = await promptNumber(
                      context,
                      title: '$title 设为',
                      hint: '当前 $value / 上限 $max',
                      initial: value,
                      quick: const [0],
                    );
                    if (v != null) app.setValue(c, target, v);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _potionRow(BuildContext context, AppState app, Character c) {
    return Row(
      children: [
        Expanded(
          child: _potionButton(
            label: '血药',
            effect: 'HP +50',
            cost: '−3 物资点',
            color: kHp,
            bg: kHpDim,
            icon: Icons.local_drink_outlined,
            onTap: () => app.usePotion(c, 'hp'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _potionButton(
            label: '蓝药',
            effect: 'MP +50',
            cost: '−3 物资点',
            color: kMp,
            bg: kMpDim,
            icon: Icons.science_outlined,
            onTap: () => app.usePotion(c, 'mp'),
          ),
        ),
      ],
    );
  }

  Widget _potionButton({
    required String label,
    required String effect,
    required String cost,
    required Color color,
    required Color bg,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [kPanelHi, kPanelLo],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.35), width: 0.9),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: color.withValues(alpha: 0.45),
                      width: 0.9,
                    ),
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$label $effect',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: color,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cost,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:  TextStyle(fontSize: 10, color: kFaint),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniCard(
    BuildContext context,
    AppState app,
    Character c,
    String title,
    String target,
    int value,
    int? max,
    Color color,
    IconData icon,
  ) {
    return Expanded(
      child: SectionCard(
        padding: const EdgeInsets.fromLTRB(11, 10, 11, 9),
        corners: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 12, color: color),
                const SizedBox(width: 4),
                Text(
                  title,
                  style:  TextStyle(
                    fontSize: 10.5,
                    color: kMuted,
                    letterSpacing: 1.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$value', style: displayStyle(21, color: kInkStrong)),
                if (max != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      '/$max',
                      style:  TextStyle(fontSize: 10.5, color: kFaint),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Expanded(
                  child: StepButton(
                    label: '−',
                    background: kInset,
                    foreground: color,
                    onStep: () => app.applyDelta(c, target, -1),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: StepButton(
                    label: '+',
                    background: kInset,
                    foreground: color,
                    onStep: () => app.applyDelta(c, target, 1),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _goldCard(BuildContext context, AppState app, Character c) {
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PaneTitle('金币', rule: false),
              const Spacer(),
              Text(
                '${c.gold}',
                style: displayStyle(22, color: kGoldBright, letterSpacing: 0.6),
              ),
               Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Text(
                  ' G',
                  style: TextStyle(fontSize: 11, color: kGoldDim),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StepButton(
                  key: const ValueKey('gold_down'),
                  label: '−100',
                  background: kInset,
                  foreground: kGold,
                  onStep: () => app.applyDelta(c, 'gold', -100),
                  onHold: () => app.applyDelta(c, 'gold', -1),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: StepButton(
                  label: '−10',
                  background: kInset,
                  foreground: kGold,
                  onStep: () => app.applyDelta(c, 'gold', -10),
                  onHold: () => app.applyDelta(c, 'gold', -1),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: StepButton(
                  label: '+10',
                  background: kInset,
                  foreground: kGold,
                  onStep: () => app.applyDelta(c, 'gold', 10),
                  onHold: () => app.applyDelta(c, 'gold', 1),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: StepButton(
                  key: const ValueKey('gold_up'),
                  label: '+100',
                  background: kInset,
                  foreground: kGold,
                  onStep: () => app.applyDelta(c, 'gold', 100),
                  onHold: () => app.applyDelta(c, 'gold', 1),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: StepButton(
                  label: '自定',
                  background: kInset,
                  foreground: kGold,
                  onStep: () async {
                    final v = await promptNumber(
                      context,
                      title: '金币设为',
                      initial: c.gold,
                      quick: const [0],
                    );
                    if (v != null) app.setValue(c, 'gold', v);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _expCard(BuildContext context, AppState app, Character c, Derived d) {
    final need = d.expToNext;
    final ratio = need <= 0 ? 1.0 : (c.expInLevel / need).clamp(0.0, 1.0);
    final canUp = pendingLevels(c) > 0;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PaneTitle('经验', rule: false),
              const Spacer(),
              Text(
                '${c.expInLevel} / ${need > 0 ? need : '—'}',
                style: displayStyle(13, color: kSuccess, letterSpacing: 0.3),
              ),
            ],
          ),
          const SizedBox(height: 9),
          GaugeBar(
            ratio: ratio.toDouble(),
            color: kSuccess,
            height: 9,
            ticks: false,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '品阶 ${d.rank}',
                style:  TextStyle(fontSize: 11.5, color: kMuted),
              ),
              const SizedBox(width: 12),
              Text(
                '累计 ${cumulativeExp(d.totalLevel, c.expInLevel)}',
                style:  TextStyle(fontSize: 11.5, color: kMuted),
              ),
              const Spacer(),
              if (canUp)
                Text(
                  '可升 ${pendingLevels(c)} 级',
                  style:  TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: kWarn,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _addExpDialog(context, app, c),
                  child: const Text('录入经验'),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: FilledButton(
                  onPressed: canUp ? () => showLevelUpSheet(context, c) : null,
                  child: const Text('升级'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _addExpDialog(BuildContext context, AppState app, Character c) async {
    final v = await promptNumber(
      context,
      title: '录入经验',
      hint: '正数为获得，负数为扣除',
      quick: const [10, 20, 50, 100],
    );
    if (v == null || v == 0) return;
    addExp(c, v);
    app.touch();
    if (pendingLevels(c) > 0 && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('经验已够，可升 ${pendingLevels(c)} 级'),
          action: SnackBarAction(
            label: '去升级',
            onPressed: () {
              if (!context.mounted) return;
              showLevelUpSheet(context, c);
            },
          ),
        ),
      );
    }
  }
}
