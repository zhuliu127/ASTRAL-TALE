import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

/// 长按可连续触发的步进按钮（斜切金属键）
class StepButton extends StatefulWidget {
  final String label;
  final VoidCallback onStep;
  final VoidCallback? onHold;
  final Color? background;
  final Color? foreground;

  const StepButton({
    super.key,
    required this.label,
    required this.onStep,
    this.onHold,
    this.background,
    this.foreground,
  });

  @override
  State<StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<StepButton> {
  Timer? _timer;
  bool _down = false;

  void _start() {
    HapticFeedback.selectionClick();
    (widget.onHold ?? widget.onStep)();
    _timer = Timer.periodic(const Duration(milliseconds: 120), (_) {
      (widget.onHold ?? widget.onStep)();
    });
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.background ?? kSurfaceAlt;
    final fg = widget.foreground ?? kInk;
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onStep,
      onLongPressStart: (_) => _start(),
      onLongPressEnd: (_) => _stop(),
      onLongPressCancel: _stop,
      child: AnimatedScale(
        scale: _down ? 0.955 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(bg, Colors.white, isDarkMode ? 0.07 : 0.34)!,
                bg,
                Color.lerp(bg, Colors.black, isDarkMode ? 0.22 : 0.10)!,
              ],
              stops: const [0, 0.5, 1],
            ),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: fg.withValues(alpha: 0.34), width: 0.9),
            boxShadow: [
              BoxShadow(
                color: kShadowSoft,
                blurRadius: 4,
                offset: const Offset(0, 1.5),
              ),
            ],
          ),
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

/// 通用窗格卡片
class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final bool corners;

  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color,
    this.corners = true,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: color == null ? [kPanelHi, kPanelLo] : [color!, color!],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kHairline, width: 0.9),
        boxShadow: [
          BoxShadow(
            color: kShadow,
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: corners
            ? OrnateCorners(
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );
  }
}

class StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const StatPill({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: kInset,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: kHairlineSoft, width: 0.8),
        ),
        child: Column(
          children: [
            Text(
              label,
              style:  TextStyle(
                fontSize: 10.5,
                color: kMuted,
                letterSpacing: 1.6,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: displayStyle(
                15,
                color: valueColor ?? kInkStrong,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 输入整数的小弹窗
Future<int?> promptNumber(
  BuildContext context, {
  required String title,
  String hint = '',
  int? initial,
  List<int> quick = const [],
}) async {
  final controller = TextEditingController(
    text: initial == null ? '' : '$initial',
  );
  try {
    return await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
      title: Text(title, style: displayStyle(15.5, letterSpacing: 1)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hint.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Text(
                hint,
                style:  TextStyle(fontSize: 12, color: kMuted),
              ),
            ),
          TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            style: displayStyle(15, color: kInkStrong, letterSpacing: 0.5),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
            ],
            decoration: const InputDecoration(
              isDense: true,
              border: OutlineInputBorder(),
            ),
          ),
          if (quick.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                spacing: 6,
                children: quick
                    .map((e) => ActionChip(
                          label: Text('$e', style: const TextStyle(fontSize: 12)),
                          onPressed: () => controller.text = '$e',
                        ))
                    .toList(),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final v = int.tryParse(controller.text.trim());
            Navigator.pop(ctx, v);
          },
          child: const Text('确定'),
        ),
      ],
    ),
    );
  } finally {
    controller.dispose();
  }
}

/// 通用下拉（避免 DropdownButtonFormField 的版本差异）
Widget ddField<T>({
  required T value,
  required List<T> items,
  required ValueChanged<T> onChanged,
  String? label,
  String Function(T)? display,
}) {
  // value 不在 items 中时把它补进列表（下拉显示真实值，而不是静默变成第一项）；
  // items 为空也能安全渲染，不抛 StateError。
  final effective = (items.isEmpty || items.contains(value))
      ? items
      : <T>[value, ...items];
  final safeValue =
      effective.isEmpty ? null : (effective.contains(value) ? value : effective.first);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 4, left: 2),
          child: Text(
            label,
            style:  TextStyle(
              fontSize: 11.5,
              color: kMuted,
              letterSpacing: 1.2,
            ),
          ),
        ),
      Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: kInset,
          border: Border.all(color: kHairline, width: 0.9),
          borderRadius: BorderRadius.circular(9),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: safeValue,
            isExpanded: true,
            isDense: true,
            dropdownColor: kSheet,
            borderRadius: BorderRadius.circular(10),
            icon:  Icon(Icons.expand_more, size: 18, color: kGold),
            style:  TextStyle(fontSize: 13.5, color: kInk),
            items: effective
                .map((e) => DropdownMenuItem<T>(
                      value: e,
                      child: Text(display?.call(e) ?? '$e'),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      ),
    ],
  );
}
