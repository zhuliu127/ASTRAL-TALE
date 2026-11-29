import 'dart:math' as math;

import 'package:flutter/material.dart';

/* ════════════════════════════════════════════════════════════
   星命物语 · 视觉底座
   两套调色板：星夜（暗） / 羊皮纸（亮），同一套 RPG 窗格骨架
   ════════════════════════════════════════════════════════════ */

/// 一套完整色板。所有界面颜色都从这里取，切换主题即整体换色。
class Palette {
  final bool dark;

  // 底层
  final Color bg, bgDeep, surface, surfaceAlt, inset, sheet;
  final Color panelHi, panelLo, panelHiSel, panelLoSel;
  final Color navHi, navLo;

  // 文字
  final Color ink, inkStrong, text, muted, muted2, faint;

  // 金属 / 主色
  final Color gold, goldBright, goldDim, primary, onPrimary;

  // 线
  final Color hairline, hairlineSoft, hairlineStrong, corner;

  // 语义色
  final Color accent, accentDim;
  final Color hp, hpDim;
  final Color mp, mpDim;
  final Color fate, fateDim;
  final Color warn, warnDim;
  final Color success, danger;

  // 阴影与背景光斑
  final Color shadow, shadowSoft, dot;
  final Color backdropA, backdropB, backdropC;

  const Palette({
    required this.dark,
    required this.bg,
    required this.bgDeep,
    required this.surface,
    required this.surfaceAlt,
    required this.inset,
    required this.sheet,
    required this.panelHi,
    required this.panelLo,
    required this.panelHiSel,
    required this.panelLoSel,
    required this.navHi,
    required this.navLo,
    required this.ink,
    required this.inkStrong,
    required this.text,
    required this.muted,
    required this.muted2,
    required this.faint,
    required this.gold,
    required this.goldBright,
    required this.goldDim,
    required this.primary,
    required this.onPrimary,
    required this.hairline,
    required this.hairlineSoft,
    required this.hairlineStrong,
    required this.corner,
    required this.accent,
    required this.accentDim,
    required this.hp,
    required this.hpDim,
    required this.mp,
    required this.mpDim,
    required this.fate,
    required this.fateDim,
    required this.warn,
    required this.warnDim,
    required this.success,
    required this.danger,
    required this.shadow,
    required this.shadowSoft,
    required this.dot,
    required this.backdropA,
    required this.backdropB,
    required this.backdropC,
  });
}

/// 暗色：深宵石青 + 古金
const kDarkPalette = Palette(
  dark: true,
  bg: Color(0xFF0B0E1A),
  bgDeep: Color(0xFF06080F),
  surface: Color(0xFF161C2E),
  surfaceAlt: Color(0xFF1F273D),
  inset: Color(0xFF101522),
  sheet: Color(0xFF141A2B),
  panelHi: Color(0xFF1A2237),
  panelLo: Color(0xFF131828),
  panelHiSel: Color(0xFF1E2A3C),
  panelLoSel: Color(0xFF141A2B),
  navHi: Color(0xFF161C2E),
  navLo: Color(0xFF0A0D17),
  ink: Color(0xFFEDE6D6),
  inkStrong: Color(0xFFFBF4E3),
  text: Color(0xFFCFC7B4),
  muted: Color(0xFF9C9481),
  muted2: Color(0xFF8E8775),
  faint: Color(0xFF6E6959),
  gold: Color(0xFFC9A961),
  goldBright: Color(0xFFE8CE8C),
  goldDim: Color(0xFF8B7038),
  primary: Color(0xFFC9A961),
  onPrimary: Color(0xFF1A1408),
  hairline: Color(0x33C9A961),
  hairlineSoft: Color(0x1FC9A961),
  hairlineStrong: Color(0x66C9A961),
  corner: Color(0x99E8CE8C),
  accent: Color(0xFF4FB39B),
  accentDim: Color(0xFF17332F),
  hp: Color(0xFFD9544F),
  hpDim: Color(0xFF381D20),
  mp: Color(0xFF4E8FCB),
  mpDim: Color(0xFF192A40),
  fate: Color(0xFF9184E0),
  fateDim: Color(0xFF252139),
  warn: Color(0xFFE0A44A),
  warnDim: Color(0xFF33261A),
  success: Color(0xFF57C79A),
  danger: Color(0xFFE2726E),
  shadow: Color(0x57000000),
  shadowSoft: Color(0x33000000),
  dot: Color(0xFFFFFFFF),
  backdropA: Color(0xFF1B2340),
  backdropB: Color(0xFF0E1220),
  backdropC: Color(0xFF06080F),
);

/// 亮色：羊皮纸 + 暗金
const kLightPalette = Palette(
  dark: false,
  bg: Color(0xFFF5EDDD),
  bgDeep: Color(0xFFE7D9BF),
  surface: Color(0xFFFCF7EC),
  surfaceAlt: Color(0xFFF1E6D1),
  inset: Color(0xFFEFE3CB),
  sheet: Color(0xFFFBF5E7),
  panelHi: Color(0xFFFFFBF3),
  panelLo: Color(0xFFF6EBD6),
  panelHiSel: Color(0xFFFFF6E2),
  panelLoSel: Color(0xFFF2E2C4),
  navHi: Color(0xFFFBF3E3),
  navLo: Color(0xFFEBDBBE),
  ink: Color(0xFF3A3125),
  inkStrong: Color(0xFF221B12),
  text: Color(0xFF4C4234),
  muted: Color(0xFF7A6B53),
  muted2: Color(0xFF87775A),
  faint: Color(0xFF99886B),
  gold: Color(0xFF8A6526),
  goldBright: Color(0xFF6B4B13),
  goldDim: Color(0xFFC3A268),
  primary: Color(0xFF8A6A2A),
  onPrimary: Color(0xFFFFF9EC),
  hairline: Color(0x4D9A7635),
  hairlineSoft: Color(0x269A7635),
  hairlineStrong: Color(0x809A7635),
  corner: Color(0x99956F2E),
  accent: Color(0xFF1B7563),
  accentDim: Color(0xFFDCEAE4),
  hp: Color(0xFFB23732),
  hpDim: Color(0xFFF8DFDB),
  mp: Color(0xFF2A6291),
  mpDim: Color(0xFFDBE7F4),
  fate: Color(0xFF584A96),
  fateDim: Color(0xFFE8E3F6),
  warn: Color(0xFF8C5C14),
  warnDim: Color(0xFFF7E8C7),
  success: Color(0xFF1E7A4C),
  danger: Color(0xFFA32D2D),
  shadow: Color(0x2E5A4620),
  shadowSoft: Color(0x1F5A4620),
  dot: Color(0xFF8A6526),
  backdropA: Color(0xFFFDF8EB),
  backdropB: Color(0xFFF3E8D2),
  backdropC: Color(0xFFE6D7BB),
);

Palette _pal = kDarkPalette;

/// 当前是否暗色
bool get isDarkMode => _pal.dark;

Palette get palette => _pal;

void applyDarkMode(bool dark) => _pal = dark ? kDarkPalette : kLightPalette;

// ── 颜色令牌（运行时随主题切换） ────────────────────────────

Color get kBg => _pal.bg;
Color get kBgDeep => _pal.bgDeep;
Color get kSurface => _pal.surface;
Color get kSurfaceAlt => _pal.surfaceAlt;
Color get kInset => _pal.inset;
Color get kSheet => _pal.sheet;

Color get kPanelHi => _pal.panelHi;
Color get kPanelLo => _pal.panelLo;
Color get kPanelHiSel => _pal.panelHiSel;
Color get kPanelLoSel => _pal.panelLoSel;
Color get kNavHi => _pal.navHi;
Color get kNavLo => _pal.navLo;

Color get kInk => _pal.ink;
Color get kInkStrong => _pal.inkStrong;
Color get kText => _pal.text;
Color get kMuted => _pal.muted;
Color get kMuted2 => _pal.muted2;
Color get kFaint => _pal.faint;

Color get kGold => _pal.gold;
Color get kGoldBright => _pal.goldBright;
Color get kGoldDim => _pal.goldDim;
Color get kPrimary => _pal.primary;
Color get kOnPrimary => _pal.onPrimary;

Color get kHairline => _pal.hairline;
Color get kHairlineSoft => _pal.hairlineSoft;
Color get kHairlineStrong => _pal.hairlineStrong;
Color get kCorner => _pal.corner;

Color get kAccent => _pal.accent;
Color get kAccentDim => _pal.accentDim;
Color get kHp => _pal.hp;
Color get kHpDim => _pal.hpDim;
Color get kMp => _pal.mp;
Color get kMpDim => _pal.mpDim;
Color get kFate => _pal.fate;
Color get kFateDim => _pal.fateDim;
Color get kWarn => _pal.warn;
Color get kWarnDim => _pal.warnDim;
Color get kSuccess => _pal.success;
Color get kDanger => _pal.danger;

Color get kShadow => _pal.shadow;
Color get kShadowSoft => _pal.shadowSoft;

/// 标题/数字用衬线，正文用系统无衬线
const kDisplayFamily = 'serif';

TextStyle displayStyle(
  double size, {
  Color? color,
  FontWeight weight = FontWeight.w600,
  double letterSpacing = 0.8,
  double? height,
}) =>
    TextStyle(
      fontFamily: kDisplayFamily,
      fontSize: size,
      fontWeight: weight,
      color: color ?? kInkStrong,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

ThemeData? _cachedTheme;
bool? _cachedFor;

/// 构建主题；传入 dark 会同时切换全局色板（幂等）
ThemeData buildFantasyTheme({bool? dark}) {
  if (dark != null) applyDarkMode(dark);
  final isDark = _pal.dark;
  if (_cachedTheme != null && _cachedFor == isDark) return _cachedTheme!;

  final p = _pal;
  final scheme = ColorScheme.fromSeed(
    seedColor: p.primary,
    brightness: isDark ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: p.primary,
    onPrimary: p.onPrimary,
    primaryContainer: p.goldDim,
    onPrimaryContainer: isDark ? p.inkStrong : p.inkStrong,
    secondary: p.accent,
    onSecondary: isDark ? const Color(0xFF06201B) : const Color(0xFFF4FBF8),
    surface: p.surface,
    onSurface: p.ink,
    surfaceContainerHighest: p.surfaceAlt,
    error: p.danger,
    onError: isDark ? const Color(0xFF2A0A08) : const Color(0xFFFFF6F4),
    outline: p.hairlineStrong,
    outlineVariant: p.hairlineSoft,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: isDark ? Brightness.dark : Brightness.light,
    colorScheme: scheme,
  );
  final t = base.textTheme;

  final theme = base.copyWith(
    scaffoldBackgroundColor: p.bg,
    canvasColor: p.bg,
    splashColor: p.gold.withValues(alpha: 0.10),
    highlightColor: p.gold.withValues(alpha: 0.06),
    textTheme: t.copyWith(
      displaySmall: t.displaySmall!.copyWith(
        fontFamily: kDisplayFamily,
        color: p.inkStrong,
        letterSpacing: 1.2,
      ),
      headlineSmall: t.headlineSmall!.copyWith(
        fontFamily: kDisplayFamily,
        color: p.inkStrong,
        letterSpacing: 0.8,
      ),
      headlineMedium: t.headlineMedium!.copyWith(
        fontFamily: kDisplayFamily,
        color: p.inkStrong,
        letterSpacing: 0.8,
      ),
      titleLarge: t.titleLarge!.copyWith(
        fontFamily: kDisplayFamily,
        color: p.inkStrong,
        letterSpacing: 0.6,
      ),
      titleMedium: t.titleMedium!.copyWith(color: p.ink),
      titleSmall: t.titleSmall!.copyWith(color: p.ink),
      bodyLarge: t.bodyLarge!.copyWith(color: p.text),
      bodyMedium: t.bodyMedium!.copyWith(color: p.text),
      bodySmall: t.bodySmall!.copyWith(color: p.muted),
      labelLarge: t.labelLarge!.copyWith(letterSpacing: 0.4),
      labelMedium: t.labelMedium!.copyWith(color: p.muted),
      labelSmall: t.labelSmall!.copyWith(color: p.muted),
    ),
    iconTheme: IconThemeData(color: p.muted, size: 20),
    primaryIconTheme: IconThemeData(color: p.muted),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: p.ink,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: p.gold, size: 20),
      titleTextStyle: displayStyle(17, letterSpacing: 1.4),
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
    ),
    dividerTheme: DividerThemeData(
      color: p.hairlineSoft,
      thickness: 0.7,
      space: 1,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.sheet,
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.hairline, width: 1),
      ),
      titleTextStyle: displayStyle(16, letterSpacing: 1),
      contentTextStyle: TextStyle(fontSize: 13.5, color: p.text, height: 1.55),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.sheet,
      modalBackgroundColor: p.sheet,
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      dragHandleColor: p.goldDim,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: p.hairline, width: 1),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? p.surfaceAlt : p.inkStrong,
      contentTextStyle: TextStyle(
        fontSize: 13,
        color: isDark ? p.ink : p.sheet,
      ),
      actionTextColor: isDark ? p.goldBright : p.goldDim,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: p.hairline, width: 0.9),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.sheet,
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      textStyle: TextStyle(fontSize: 13.5, color: p.ink),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: p.hairline, width: 0.9),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: p.muted,
      textColor: p.ink,
      titleTextStyle: TextStyle(
        fontSize: 14,
        color: p.ink,
      ),
      subtitleTextStyle: TextStyle(fontSize: 12, color: p.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        disabledBackgroundColor: p.surfaceAlt,
        disabledForegroundColor: p.faint,
        textStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.gold,
        side: BorderSide(color: p.hairlineStrong, width: 1),
        textStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          letterSpacing: 1,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.gold,
        textStyle: const TextStyle(fontSize: 13, letterSpacing: 0.6),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: p.primary,
      foregroundColor: p.onPrimary,
      elevation: 4,
      extendedTextStyle: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: p.inset,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      labelStyle: TextStyle(fontSize: 12.5, color: p.muted),
      floatingLabelStyle: TextStyle(fontSize: 12.5, color: p.gold),
      hintStyle: TextStyle(fontSize: 12.5, color: p.faint),
      prefixIconColor: p.muted,
      suffixIconColor: p.muted,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: p.hairline, width: 0.9),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: p.hairline, width: 0.9),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: p.gold, width: 1.2),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: p.goldBright,
      unselectedLabelColor: p.muted,
      indicatorColor: p.gold,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: p.hairlineSoft,
      labelStyle: const TextStyle(
        fontFamily: kDisplayFamily,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 2,
      ),
      unselectedLabelStyle: const TextStyle(fontSize: 13, letterSpacing: 2),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.surfaceAlt,
      selectedColor: p.goldDim,
      disabledColor: p.inset,
      side: BorderSide(color: p.hairline, width: 0.9),
      labelStyle: TextStyle(fontSize: 12, color: p.ink),
      secondaryLabelStyle: TextStyle(fontSize: 12, color: p.inkStrong),
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: p.gold,
      linearTrackColor: p.inset,
      circularTrackColor: p.inset,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.primary : p.faint,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? (isDark ? p.goldDim : p.primary.withValues(alpha: 0.42))
            : p.inset,
      ),
      trackOutlineColor: WidgetStateProperty.all(p.hairline),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.gold,
      selectionColor: p.gold.withValues(alpha: 0.33),
      selectionHandleColor: p.gold,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.hairline, width: 0.9),
      ),
      textStyle: TextStyle(fontSize: 12, color: p.ink),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(p.goldDim.withValues(alpha: 0.6)),
      radius: const Radius.circular(4),
    ),
  );

  _cachedTheme = theme;
  _cachedFor = isDark;
  return theme;
}

/* ── 背景底 ───────────────────────────────────────────── */

class AstralBackdrop extends StatelessWidget {
  final Widget child;
  const AstralBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final p = _pal;
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.55, -0.95),
                radius: 1.5,
                colors: [p.backdropA, p.backdropB, p.backdropC],
                stops: const [0, 0.55, 1],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: RepaintBoundary(
            child: _AtmosphereTexture(dark: p.dark),
          ),
        ),
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _StarFieldPainter(p)),
          ),
        ),
        child,
      ],
    );
  }
}

/// 氛围纹理叠加层：随主题切换，用 AI 生成的无缝水彩纹理，
/// 以低透明度平铺（ImageRepeat）铺满，不拉伸、不变形。
class _AtmosphereTexture extends StatelessWidget {
  final bool dark;
  const _AtmosphereTexture({required this.dark});

  @override
  Widget build(BuildContext context) {
    // 暗色星云本身明亮鲜艳，需更低透明度以免压过前景；
    // 亮色羊皮纸纹理细腻柔和，可稍高一点保留纸感。
    final double opacity = dark ? 0.24 : 0.34;
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: Image.asset(
          dark ? 'assets/textures/dark.png' : 'assets/textures/light.png',
          repeat: ImageRepeat.repeat,
          fit: BoxFit.none,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

class _StarFieldPainter extends CustomPainter {
  final Palette p;
  _StarFieldPainter(this.p);

  @override
  void paint(Canvas canvas, Size size) {
    final dark = p.dark;

    // 两团柔光：左下古金、右上秘银
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          p.gold.withValues(alpha: dark ? 0.10 : 0.16),
          p.gold.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.08, size.height * 0.92),
        radius: size.width * 0.7,
      ));
    canvas.drawRect(Offset.zero & size, glow);

    final glow2 = Paint()
      ..shader = RadialGradient(
        colors: [
          p.accent.withValues(alpha: dark ? 0.08 : 0.10),
          p.accent.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 1.02, size.height * 0.08),
        radius: size.width * 0.6,
      ));
    canvas.drawRect(Offset.zero & size, glow2);

    final rnd = math.Random(1130);
    final count = dark ? 120 : 90;
    final p0 = Paint();
    for (var i = 0; i < count; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      final r = dark ? 0.35 + rnd.nextDouble() * 0.85 : 0.5 + rnd.nextDouble();
      p0.color = dark
          ? p.dot.withValues(alpha: 0.04 + rnd.nextDouble() * 0.16)
          : p.dot.withValues(alpha: 0.02 + rnd.nextDouble() * 0.055);
      canvas.drawCircle(Offset(x, y), r, p0);
    }

    // 亮色：纸面纤维（几道极淡的斜线）
    if (!dark) {
      final fiber = Paint()
        ..color = p.dot.withValues(alpha: 0.018)
        ..strokeWidth = 0.7;
      for (var i = 0; i < 26; i++) {
        final y = rnd.nextDouble() * size.height;
        final x = rnd.nextDouble() * size.width * 0.7;
        canvas.drawLine(Offset(x, y), Offset(x + 60 + rnd.nextDouble() * 90, y + 6), fiber);
      }
      return;
    }

    // 暗色：几颗主星带十字芒
    final bright = Paint()..color = p.goldBright.withValues(alpha: 0.22);
    for (var i = 0; i < 5; i++) {
      final c = Offset(
        size.width * (0.12 + rnd.nextDouble() * 0.78),
        size.height * (0.05 + rnd.nextDouble() * 0.45),
      );
      canvas.drawCircle(c, 1.5, bright);
      canvas.drawRect(
        Rect.fromLTWH(c.dx - 4, c.dy - 0.4, 8, 0.8),
        Paint()..color = p.goldBright.withValues(alpha: 0.12),
      );
      canvas.drawRect(
        Rect.fromLTWH(c.dx - 0.4, c.dy - 4, 0.8, 8),
        Paint()..color = p.goldBright.withValues(alpha: 0.12),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarFieldPainter old) => old.p.dark != p.dark;
}

/* ── 窗格金角 ─────────────────────────────────────────── */

/// 在任意面板四角画 L 形金线，营造 RPG 菜单窗格
class OrnateCorners extends StatelessWidget {
  final Widget child;
  final double inset;
  final double leg;
  final Color? color;
  final double stroke;

  const OrnateCorners({
    super.key,
    required this.child,
    this.inset = 5,
    this.leg = 9,
    this.color,
    this.stroke = 1.3,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _CornerPainter(
                inset: inset,
                leg: leg,
                color: color ?? kCorner,
                stroke: stroke,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CornerPainter extends CustomPainter {
  final double inset;
  final double leg;
  final Color color;
  final double stroke;

  _CornerPainter({
    required this.inset,
    required this.leg,
    required this.color,
    required this.stroke,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final i = inset;
    final w = size.width;
    final h = size.height;

    // 左上
    canvas.drawPath(
      Path()
        ..moveTo(i, i + leg)
        ..lineTo(i, i)
        ..lineTo(i + leg, i),
      p,
    );
    // 右上
    canvas.drawPath(
      Path()
        ..moveTo(w - i - leg, i)
        ..lineTo(w - i, i)
        ..lineTo(w - i, i + leg),
      p,
    );
    // 左下
    canvas.drawPath(
      Path()
        ..moveTo(i, h - i - leg)
        ..lineTo(i, h - i)
        ..lineTo(i + leg, h - i),
      p,
    );
    // 右下
    canvas.drawPath(
      Path()
        ..moveTo(w - i - leg, h - i)
        ..lineTo(w - i, h - i)
        ..lineTo(w - i, h - i - leg),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerPainter old) =>
      old.inset != inset ||
      old.leg != leg ||
      old.color != color ||
      old.stroke != stroke;
}

/* ── 小节标题 ─────────────────────────────────────────── */

class PaneTitle extends StatelessWidget {
  final String text;
  final Color? color;
  final Widget? trailing;
  final bool rule;

  const PaneTitle(
    this.text, {
    super.key,
    this.color,
    this.trailing,
    this.rule = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? kGold;
    return Row(
      children: [
        SizedBox(
          width: 17,
          height: 17,
          child: CustomPaint(painter: _FlourishPainter(c)),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: displayStyle(12.5, color: c, letterSpacing: 2.2),
        ),
        if (rule) ...[
          const SizedBox(width: 9),
          Expanded(
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                Container(
                  height: 0.8,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [kHairline, kHairline.withValues(alpha: 0)],
                    ),
                  ),
                ),
                // 线尾的小菱形收束，营造古籍花线感
                Transform.translate(
                  offset: const Offset(2, 0),
                  child: _diamond(c.withValues(alpha: 0.75), 3.4),
                ),
              ],
            ),
          ),
        ],
        if (trailing != null) ...[
          const SizedBox(width: 6),
          trailing!,
        ],
      ],
    );
  }
}

/// 标题前的烫金花体纹样：一枚菱形主珠 + 两侧对称卷叶钩，古籍边框风。
class _FlourishPainter extends CustomPainter {
  final Color color;
  _FlourishPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cx = w / 2, cy = h / 2;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 中央菱形主珠（实心小菱形）
    final dia = Path()
      ..moveTo(cx, cy - 3.1)
      ..lineTo(cx + 3.1, cy)
      ..lineTo(cx, cy + 3.1)
      ..lineTo(cx - 3.1, cy)
      ..close();
    canvas.drawPath(
        dia, Paint()..color = color..style = PaintingStyle.fill);
    canvas.drawPath(dia, p);

    // 左右对称卷叶钩
    for (final dir in [-1.0, 1.0]) {
      final hook = Path()
        ..moveTo(cx + dir * 3.6, cy)
        ..cubicTo(
          cx + dir * (w * 0.30), cy - h * 0.26,
          cx + dir * (w * 0.46), cy + h * 0.10,
          cx + dir * (w * 0.46), cy - h * 0.02,
        );
      canvas.drawPath(hook, p);
      // 钩尖的小卷
      canvas.drawCircle(
        Offset(cx + dir * (w * 0.46), cy - h * 0.02),
        1.15,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FlourishPainter old) => old.color != color;
}

Widget _diamond(Color color, double size) {
  return Transform.rotate(
    angle: math.pi / 4,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(1),
      ),
    ),
  );
}

/* ── 空状态插画 ───────────────────────────────────────── */

/// 空状态：AI 生成的水彩奇幻小插画 + 提示文字。
/// 插画为透明底资源，暗色下略提亮、亮色下略加深，保证两种主题都可读。
class EmptyArt extends StatelessWidget {
  final String asset; // 资源路径，如 'assets/textures/empty_scroll.png'
  final String text;
  final double size;
  final EdgeInsets padding;

  const EmptyArt({
    super.key,
    required this.asset,
    required this.text,
    this.size = 118,
    this.padding = const EdgeInsets.only(top: 28, bottom: 18),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Opacity(
              opacity: isDarkMode ? 0.92 : 0.82,
              child: Image.asset(
                asset,
                width: isDarkMode ? size : size * 0.94,
                height: isDarkMode ? size : size * 0.94,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
            ),
            SizedBox(height: isDarkMode ? 14 : 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.55,
                color: isDarkMode ? kMuted : kFaint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ── 计量条 ───────────────────────────────────────────── */

class GaugeBar extends StatelessWidget {
  final double ratio;
  final Color color;
  final Color? track;
  final double height;
  final bool ticks;
  final Widget? overlay;

  const GaugeBar({
    super.key,
    required this.ratio,
    required this.color,
    this.track,
    this.height = 10,
    this.ticks = true,
    this.overlay,
  });

  @override
  Widget build(BuildContext context) {
    final r = ratio.clamp(0.0, 1.0).toDouble();
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: track ?? kInset,
                borderRadius: BorderRadius.circular(height / 2),
                border: Border.all(color: kHairlineSoft, width: 0.8),
              ),
            ),
          ),
          Positioned.fill(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: r,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(height / 2),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.lerp(color, Colors.white, isDarkMode ? 0.32 : 0.42)!,
                      color,
                      Color.lerp(color, Colors.black, isDarkMode ? 0.28 : 0.18)!,
                    ],
                    stops: const [0, 0.55, 1],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: isDarkMode ? 0.45 : 0.28),
                      blurRadius: 7,
                      spreadRadius: -1,
                    ),
                  ],
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: FractionallySizedBox(
                    heightFactor: 0.42,
                    child: Container(
                      margin: EdgeInsets.symmetric(
                        horizontal: height * 0.5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(height),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.4),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (ticks)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _TickPainter(divisions: 4, height: height),
                ),
              ),
            ),
          if (overlay != null) Positioned.fill(child: overlay!),
        ],
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  final int divisions;
  final double height;
  _TickPainter({required this.divisions, required this.height});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = (isDarkMode ? Colors.black : const Color(0xFF4A3A18))
          .withValues(alpha: isDarkMode ? 0.28 : 0.22)
      ..strokeWidth = 1;
    for (var i = 1; i < divisions; i++) {
      final x = size.width * i / divisions;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
  }

  @override
  bool shouldRepaint(covariant _TickPainter old) =>
      old.divisions != divisions || old.height != height;
}

/* ── 底部导航 ─────────────────────────────────────────── */

class FantasyNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<NavSpec> items;

  const FantasyNavBar({
    super.key,
    required this.index,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [kNavHi, kNavLo],
        ),
        border: Border(top: BorderSide(color: kHairlineStrong, width: 1)),
        boxShadow: [
          BoxShadow(
            color: kShadow,
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavItem(
                    spec: items[i],
                    selected: i == index,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class NavSpec {
  final NavGlyph glyph;
  final String label;
  const NavSpec(this.glyph, this.label);
}

/// 底部导航图标：统一暗金线描风格，用矢量手绘（CustomPainter）而非系统 Material 图标，
/// 选中态加粗发亮、未选中态细描淡色。属"简单图形"，保持矢量、不 blur。
enum NavGlyph { panel, data, log, roster, settings }

class NavGlyphIcon extends StatelessWidget {
  final NavGlyph glyph;
  final bool selected;
  final double size;
  const NavGlyphIcon({
    super.key,
    required this.glyph,
    required this.selected,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? kGoldBright : kFaint;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _NavGlyphPainter(
          glyph: glyph,
          color: color,
          selected: selected,
        ),
      ),
    );
  }
}

class _NavGlyphPainter extends CustomPainter {
  final NavGlyph glyph;
  final Color color;
  final bool selected;
  _NavGlyphPainter({
    required this.glyph,
    required this.color,
    required this.selected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 以 24x24 设计坐标系绘制，按 size 等比缩放，保证任意密度清晰
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = selected ? 1.9 : 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color.withValues(alpha: selected ? 0.20 : 0.10)
      ..style = PaintingStyle.fill;

    switch (glyph) {
      case NavGlyph.panel:
        _shield(canvas, stroke, fill);
        break;
      case NavGlyph.data:
        _book(canvas, stroke, fill);
        break;
      case NavGlyph.log:
        _scroll(canvas, stroke, fill);
        break;
      case NavGlyph.roster:
        _crest(canvas, stroke, fill);
        break;
      case NavGlyph.settings:
        _gear(canvas, stroke, fill);
        break;
    }
    canvas.restore();
  }

  // 面板：盾牌 + 中心星芒
  void _shield(Canvas canvas, Paint stroke, Paint fill) {
    final shield = Path()
      ..moveTo(12, 3.2)
      ..lineTo(19.2, 6)
      ..cubicTo(19.2, 13.2, 16.4, 18.2, 12, 20.8)
      ..cubicTo(7.6, 18.2, 4.8, 13.2, 4.8, 6)
      ..close();
    canvas.drawPath(shield, fill);
    canvas.drawPath(shield, stroke);
    // 中心星
    final star = Path();
    final cx = 12.0, cy = 10.6, r = 2.5;
    for (var i = 0; i < 8; i++) {
      final ang = i * math.pi / 4;
      final rr = i.isEven ? r : r * 0.42;
      final x = cx + math.cos(ang) * rr;
      final y = cy + math.sin(ang) * rr;
      if (i == 0) {
        star.moveTo(x, y);
      } else {
        star.lineTo(x, y);
      }
    }
    star.close();
    canvas.drawPath(star, stroke);
  }

  // 资料：摊开的书
  void _book(Canvas canvas, Paint stroke, Paint fill) {
    final book = Path()
      ..moveTo(12, 6.2)
      ..cubicTo(9.8, 4.8, 6.4, 4.6, 3.6, 5.6)
      ..lineTo(3.6, 18.4)
      ..cubicTo(6.4, 17.4, 9.8, 17.6, 12, 19)
      ..cubicTo(14.2, 17.6, 17.6, 17.4, 20.4, 18.4)
      ..lineTo(20.4, 5.6)
      ..cubicTo(17.6, 4.6, 14.2, 4.8, 12, 6.2)
      ..close();
    canvas.drawPath(book, fill);
    canvas.drawPath(book, stroke);
    canvas.drawLine(const Offset(12, 6.2), const Offset(12, 19), stroke);
  }

  // 记录：卷轴
  void _scroll(Canvas canvas, Paint stroke, Paint fill) {
    final body = Path()
      ..moveTo(7.2, 6)
      ..lineTo(16.8, 6)
      ..cubicTo(18.4, 6, 19.4, 7, 19.4, 8.4)
      ..lineTo(19.4, 16.4)
      ..cubicTo(19.4, 17.8, 18.4, 18.8, 16.8, 18.8)
      ..lineTo(7.2, 18.8)
      ..cubicTo(5.6, 18.8, 4.6, 17.8, 4.6, 16.4)
      ..lineTo(4.6, 8.4)
      ..cubicTo(4.6, 7, 5.6, 6, 7.2, 6)
      ..close();
    canvas.drawPath(body, fill);
    canvas.drawPath(body, stroke);
    // 卷轴上下卷边
    canvas.drawLine(const Offset(6.4, 9.6), const Offset(17.6, 9.6), stroke);
    canvas.drawLine(const Offset(6.4, 13.2), const Offset(15.4, 13.2), stroke);
    canvas.drawLine(const Offset(6.4, 15.6), const Offset(17.6, 15.6), stroke);
  }

  // 角色：纹章/人形徽记
  void _crest(Canvas canvas, Paint stroke, Paint fill) {
    // 头部
    canvas.drawCircle(const Offset(12, 8.2), 3.0, stroke);
    canvas.drawCircle(
        const Offset(12, 8.2), 3.0, Paint()..color = color.withValues(alpha: selected ? 0.18 : 0.09)..style = PaintingStyle.fill);
    // 肩身
    final body = Path()
      ..moveTo(5.6, 19.4)
      ..cubicTo(5.6, 15.4, 8.4, 13.2, 12, 13.2)
      ..cubicTo(15.6, 13.2, 18.4, 15.4, 18.4, 19.4);
    canvas.drawPath(body, stroke);
  }

  // 设置：齿轮
  void _gear(Canvas canvas, Paint stroke, Paint fill) {
    const cx = 12.0, cy = 12.0;
    const outer = 8.4, inner = 6.2;
    const teeth = 8;
    final gear = Path();
    for (var i = 0; i < teeth * 2; i++) {
      final ang = i * math.pi / teeth;
      final r = i.isEven ? outer : inner;
      final x = cx + math.cos(ang) * r;
      final y = cy + math.sin(ang) * r;
      if (i == 0) {
        gear.moveTo(x, y);
      } else {
        gear.lineTo(x, y);
      }
    }
    gear.close();
    canvas.drawPath(gear, fill);
    canvas.drawPath(gear, stroke);
    canvas.drawCircle(const Offset(cx, cy), 3.0, stroke);
  }

  @override
  bool shouldRepaint(covariant _NavGlyphPainter old) =>
      old.glyph != glyph || old.color != color || old.selected != selected;
}

class _NavItem extends StatelessWidget {
  final NavSpec spec;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? kGoldBright : kFaint;
    return InkResponse(
      onTap: onTap,
      radius: 34,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: selected ? 16 : 4,
            height: 2.4,
            decoration: BoxDecoration(
              color: selected ? kGold : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: kGold.withValues(alpha: 0.7),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(height: 5),
          NavGlyphIcon(glyph: spec.glyph, selected: selected, size: 23),
          const SizedBox(height: 2),
          Text(
            spec.label,
            style: TextStyle(
              fontSize: 10,
              height: 1.1,
              letterSpacing: 1.4,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
