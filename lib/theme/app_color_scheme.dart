import 'package:flutter/material.dart';

/// Tema moduna göre tüm renkleri sağlayan merkezi renk şeması.
class AppColorScheme {
  final bool isDark;
  const AppColorScheme({required this.isDark});

  // ── Arka Plan ────────────────────────────────────────────────
  List<Color> get bgGradient => isDark
      ? const [Color(0xFF0B0B1A), Color(0xFF12122A), Color(0xFF0A1628)]
      : const [Color(0xFFEEF0FF), Color(0xFFF5F5FF), Color(0xFFEAF2FF)];

  Color get surface => isDark ? const Color(0xFF16163A) : Colors.white;
  Color get surfaceBorder =>
      isDark ? _w(0.08) : const Color(0xFF6C63FF).withValues(alpha: 0.18);

  // ── Metin ────────────────────────────────────────────────────
  Color get primaryText  => isDark ? Colors.white        : const Color(0xFF1A1A3E);
  Color get secondaryText=> isDark ? Colors.white60      : const Color(0xFF5A5A8A);
  Color get hintText     => isDark ? Colors.white30      : const Color(0xFF9B9BB8);

  // ── Üst Bar ──────────────────────────────────────────────────
  Color get glassBg     => isDark ? _w(0.07)  : _p(0.08);
  Color get glassBorder => isDark ? _w(0.12)  : _p(0.2);
  Color get glassIcon   => isDark ? Colors.white70 : const Color(0xFF6C63FF);

  // ── İstatistik Şeridi ─────────────────────────────────────────
  Color get stripBg      => isDark ? _w(0.04) : Colors.white.withValues(alpha: 0.85);
  Color get stripBorder  => isDark ? _w(0.08) : _p(0.18);
  Color get stripDivider => isDark ? _w(0.10) : _p(0.14);
  Color get stripText    => primaryText;
  Color get stripSubText => isDark ? Colors.white38 : const Color(0xFF8888AA);

  // ── Tahta ────────────────────────────────────────────────────
  Color get boardOuterBorder => _p(isDark ? 0.50 : 0.40);
  Color get boardGlow        => _p(isDark ? 0.14 : 0.10);
  Color get boardBoxBorder   => _p(isDark ? 0.60 : 0.50);
  Color get boardCellBorder  => isDark ? _w(0.07) : Colors.black.withValues(alpha: 0.05);

  Color get cellSelected    => _p(isDark ? 0.55 : 0.45);
  Color get cellSameNumber  => _p(isDark ? 0.22 : 0.14);
  Color get cellHighlight   => isDark ? _w(0.045) : _p(0.05);

  Color get givenNumber => primaryText;
  Color get userNumber  => isDark ? const Color(0xFF00E5FF) : const Color(0xFF0055FF);
  Color get noteNumber  => isDark ? const Color(0xFF6C63FF) : const Color(0xFF5048CC);

  // ── Aksiyon Butonları ─────────────────────────────────────────
  Color get actionBg     => isDark ? _w(0.05) : _p(0.04);
  Color get actionBorder => isDark ? _w(0.09) : _p(0.14);

  // ── Sayı Tuş Takımı ──────────────────────────────────────────
  List<Color> get numBtnGradient => isDark
      ? const [Color(0xFF1C1C48), Color(0xFF252560)]
      : const [Color(0xFFEEEBFF), Color(0xFFE4E0FF)];
  Color get numBtnBorder => _p(isDark ? 0.35 : 0.28);
  Color get numBtnText   => isDark ? Colors.white : const Color(0xFF1A1A3E);
  Color get numBtnGlow   => _p(isDark ? 0.18 : 0.10);

  // ── Diyaloglar ───────────────────────────────────────────────
  List<Color> get dialogGradient => isDark
      ? const [Color(0xFF16163A), Color(0xFF0F0F28)]
      : const [Colors.white, Color(0xFFF8F7FF)];
  Color get dialogText    => primaryText;
  Color get dialogSubText => secondaryText;

  // ── Ayarlar Ekranı ───────────────────────────────────────────
  Color get settingsTileBg     => isDark ? _w(0.05) : Colors.white;
  Color get settingsTileBorder => isDark ? _w(0.09) : _p(0.15);
  Color get settingsDivider    => isDark ? _w(0.08) : _p(0.1);
  Color get settingsSectionLabel => isDark ? Colors.white38 : const Color(0xFF8888AA);

  // ── Yardımcı ─────────────────────────────────────────────────
  Color _w(double a) => Colors.white.withValues(alpha: a);
  Color _p(double a) => const Color(0xFF6C63FF).withValues(alpha: a);
}
