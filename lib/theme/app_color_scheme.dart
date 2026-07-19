import 'package:flutter/material.dart';

enum ThemeType { defaultTheme, sunset, ocean, emerald }

/// Tema moduna göre tüm renkleri sağlayan merkezi renk şeması.
class AppColorScheme {
  final bool isDark;
  final ThemeType themeType;
  
  const AppColorScheme({
    required this.isDark,
    this.themeType = ThemeType.defaultTheme,
  });

  Color get primaryColor {
    switch (themeType) {
      case ThemeType.defaultTheme:
        return const Color(0xFF6C63FF);
      case ThemeType.sunset:
        return const Color(0xFFFA709A);
      case ThemeType.ocean:
        return const Color(0xFF4E65FF);
      case ThemeType.emerald:
        return const Color(0xFF10B981);
    }
  }

  bool get _useDarkColorStyle => isDark || themeType != ThemeType.defaultTheme;

  // ── Arka Plan ────────────────────────────────────────────────
  List<Color> get bgGradient {
    if (!isDark && themeType == ThemeType.defaultTheme) {
      return const [Color(0xFFEEF0FF), Color(0xFFF5F5FF), Color(0xFFEAF2FF)];
    }
    switch (themeType) {
      case ThemeType.defaultTheme:
        return const [Color(0xFF0B0B1A), Color(0xFF12122A), Color(0xFF0A1628)];
      case ThemeType.sunset:
        return const [Color(0xFF180813), Color(0xFF230D1B), Color(0xFF12050E)];
      case ThemeType.ocean:
        return const [Color(0xFF060F1A), Color(0xFF0B1726), Color(0xFF050B12)];
      case ThemeType.emerald:
        return const [Color(0xFF05170E), Color(0xFF0C2417), Color(0xFF041009)];
    }
  }

  Color get surface {
    if (!isDark && themeType == ThemeType.defaultTheme) return Colors.white;
    switch (themeType) {
      case ThemeType.defaultTheme:
        return const Color(0xFF16163A);
      case ThemeType.sunset:
        return const Color(0xFF331428);
      case ThemeType.ocean:
        return const Color(0xFF142233);
      case ThemeType.emerald:
        return const Color(0xFF102D1E);
    }
  }

  Color get surfaceBorder =>
      _useDarkColorStyle ? _w(0.08) : primaryColor.withValues(alpha: 0.18);

  // ── Metin ────────────────────────────────────────────────────
  Color get primaryText  => _useDarkColorStyle ? Colors.white        : const Color(0xFF1A1A3E);
  Color get secondaryText=> _useDarkColorStyle ? Colors.white60      : const Color(0xFF5A5A8A);
  Color get hintText     => _useDarkColorStyle ? Colors.white30      : const Color(0xFF9B9BB8);

  // ── Üst Bar ──────────────────────────────────────────────────
  Color get glassBg     => _useDarkColorStyle ? _w(0.07)  : _p(0.08);
  Color get glassBorder => _useDarkColorStyle ? _w(0.12)  : _p(0.2);
  Color get glassIcon   => _useDarkColorStyle ? Colors.white70 : primaryColor;

  // ── İstatistik Şeridi ─────────────────────────────────────────
  Color get stripBg      => _useDarkColorStyle ? _w(0.04) : Colors.white.withValues(alpha: 0.85);
  Color get stripBorder  => _useDarkColorStyle ? _w(0.08) : _p(0.18);
  Color get stripDivider => _useDarkColorStyle ? _w(0.10) : _p(0.14);
  Color get stripText    => primaryText;
  Color get stripSubText => _useDarkColorStyle ? Colors.white38 : const Color(0xFF8888AA);

  // ── Tahta ────────────────────────────────────────────────────
  Color get boardOuterBorder => _p(_useDarkColorStyle ? 0.50 : 0.40);
  Color get boardGlow        => _p(_useDarkColorStyle ? 0.14 : 0.10);
  Color get boardBoxBorder   => _p(_useDarkColorStyle ? 0.60 : 0.50);
  Color get boardCellBorder  => _useDarkColorStyle ? _w(0.07) : Colors.black.withValues(alpha: 0.05);

  Color get cellSelected    => _p(_useDarkColorStyle ? 0.55 : 0.45);
  Color get cellSameNumber  => _p(_useDarkColorStyle ? 0.22 : 0.14);
  Color get cellHighlight   => _useDarkColorStyle ? _w(0.045) : _p(0.05);

  Color get givenNumber => primaryText;
  Color get userNumber  => _useDarkColorStyle ? const Color(0xFF00E5FF) : const Color(0xFF0055FF);
  Color get noteNumber  => _useDarkColorStyle ? primaryColor.withValues(alpha: 0.8) : const Color(0xFF5048CC);

  // ── Aksiyon Butonları ─────────────────────────────────────────
  Color get actionBg     => _useDarkColorStyle ? _w(0.05) : _p(0.04);
  Color get actionBorder => _useDarkColorStyle ? _w(0.09) : _p(0.14);

  // ── Sayı Tuş Takımı ──────────────────────────────────────────
  List<Color> get numBtnGradient {
    if (!_useDarkColorStyle) {
      return const [Color(0xFFEEEBFF), Color(0xFFE4E0FF)];
    }
    switch (themeType) {
      case ThemeType.defaultTheme:
        return const [Color(0xFF1C1C48), Color(0xFF252560)];
      case ThemeType.sunset:
        return const [Color(0xFF4C1D3A), Color(0xFF5D2447)];
      case ThemeType.ocean:
        return const [Color(0xFF1C2C48), Color(0xFF24395D)];
      case ThemeType.emerald:
        return const [Color(0xFF123624), Color(0xFF1B4E35)];
    }
  }
  Color get numBtnBorder => _p(_useDarkColorStyle ? 0.35 : 0.28);
  Color get numBtnText   => _useDarkColorStyle ? Colors.white : const Color(0xFF1A1A3E);
  Color get numBtnGlow   => _p(_useDarkColorStyle ? 0.18 : 0.10);

  // ── Diyaloglar ───────────────────────────────────────────────
  List<Color> get dialogGradient {
    if (!_useDarkColorStyle) {
      return const [Colors.white, Color(0xFFF8F7FF)];
    }
    switch (themeType) {
      case ThemeType.defaultTheme:
        return const [Color(0xFF16163A), Color(0xFF0F0F28)];
      case ThemeType.sunset:
        return const [Color(0xFF331428), Color(0xFF230D1B)];
      case ThemeType.ocean:
        return const [Color(0xFF142233), Color(0xFF0B141F)];
      case ThemeType.emerald:
        return const [Color(0xFF102D1E), Color(0xFF0A1E14)];
    }
  }
  Color get dialogText    => primaryText;
  Color get dialogSubText => secondaryText;

  // ── Ayarlar Ekranı ───────────────────────────────────────────
  Color get settingsTileBg     => _useDarkColorStyle ? _w(0.05) : Colors.white;
  Color get settingsTileBorder => _useDarkColorStyle ? _w(0.09) : _p(0.15);
  Color get settingsDivider    => _useDarkColorStyle ? _w(0.08) : _p(0.1);
  Color get settingsSectionLabel => _useDarkColorStyle ? Colors.white38 : const Color(0xFF8888AA);

  // ── Yardımcı ─────────────────────────────────────────────────
  Color _w(double a) => Colors.white.withValues(alpha: a);
  Color _p(double a) => primaryColor.withValues(alpha: a);
}
