import 'package:flutter/material.dart';

/// Colours from design/design-tokens/design-tokens.json.
@immutable
class SakColors extends ThemeExtension<SakColors> {
  const SakColors(
      {required this.bg,
      required this.surface,
      required this.raised,
      required this.text,
      required this.muted,
      required this.border,
      required this.gold});

  static const dark = SakColors(
      bg: Color(0xFF03182B),
      surface: Color(0xFF092A40),
      raised: Color(0xFF12384F),
      text: Color(0xFFFFF8EB),
      muted: Color(0xFFBAC8D4),
      border: Color(0xFF36566C),
      gold: Color(0xFFF4C66D));
  static const light = SakColors(
      bg: Color(0xFFF7F1E7),
      surface: Color(0xFFFFFBF4),
      raised: Color(0xFFF0E5D4),
      text: Color(0xFF082344),
      muted: Color(0xFF536170),
      border: Color(0xFFDCC9AB),
      gold: Color(0xFFA66B13));

  static const navy = Color(0xFF05263D);
  static const ink = Color(0xFF082344);
  static const ivory = Color(0xFFFFF8EB);
  static const brightGold = Color(0xFFF4C66D);
  static const goldGradient = LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFE3A0), Color(0xFFD99A36)]);

  final Color bg, surface, raised, text, muted, border, gold;

  @override
  SakColors copyWith() => this;
  @override
  SakColors lerp(SakColors? o, double t) {
    if (o == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return SakColors(
        bg: c(bg, o.bg),
        surface: c(surface, o.surface),
        raised: c(raised, o.raised),
        text: c(text, o.text),
        muted: c(muted, o.muted),
        border: c(border, o.border),
        gold: c(gold, o.gold));
  }
}

extension SakTheme on BuildContext {
  SakColors get c => Theme.of(this).extension<SakColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

/// Has ﷺ, which Tajawal lacks and an offline browser cannot fetch.
const _fallback = ['AmiriQuran'];

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark, c = dark ? SakColors.dark : SakColors.light;
  final base = ThemeData(brightness: b, fontFamily: 'Tajawal', fontFamilyFallback: _fallback, useMaterial3: true);
  final text = base.textTheme.apply(bodyColor: c.text, displayColor: c.text, fontFamily: 'Tajawal', fontFamilyFallback: _fallback);
  return base.copyWith(
    colorScheme: ColorScheme.fromSeed(seedColor: c.gold, brightness: b).copyWith(
        primary: c.gold,
        onPrimary: dark ? SakColors.ink : Colors.white,
        surface: c.surface,
        onSurface: c.text,
        onSurfaceVariant: c.muted,
        outline: c.border,
        outlineVariant: c.border),
    scaffoldBackgroundColor: c.bg,
    extensions: [c],
    textTheme: text.copyWith(
        bodyMedium: text.bodyMedium!.copyWith(fontSize: 15, height: 1.45),
        titleMedium: text.titleMedium!.copyWith(fontSize: 17, fontWeight: FontWeight.w700)),
    appBarTheme: AppBarTheme(
        backgroundColor: c.bg,
        foregroundColor: c.text,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: TextStyle(fontFamily: 'Tajawal', fontSize: 20, fontWeight: FontWeight.w700, color: c.text)),
    dividerTheme: DividerThemeData(color: c.border.withValues(alpha: .5), space: 1),
    switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected)
            ? (dark ? const Color(0xFFD99A36) : const Color(0xFF06406A))
            : c.muted.withValues(alpha: .45))),
    inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        hintStyle: TextStyle(color: c.muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: _border(c.border),
        enabledBorder: _border(c.border),
        focusedBorder: _border(c.gold)),
    dialogTheme: DialogThemeData(backgroundColor: c.surface),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: c.surface, showDragHandle: true),
    chipTheme: base.chipTheme.copyWith(
        backgroundColor: c.surface,
        selectedColor: c.gold.withValues(alpha: .25),
        side: BorderSide(color: c.border),
        labelStyle: TextStyle(fontFamily: 'Tajawal', color: c.text)),
    snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SakColors.navy,
        contentTextStyle: const TextStyle(fontFamily: 'Tajawal', color: SakColors.ivory)),
  );
}

OutlineInputBorder _border(Color c) =>
    OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c));
