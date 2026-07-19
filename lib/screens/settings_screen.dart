import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/settings_provider.dart';
import '../theme/app_color_scheme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        final c = settings.colors;
        final s = settings.strings;

        return Scaffold(
          backgroundColor: c.bgGradient.first,
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: c.bgGradient,
              ),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Başlık ──────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                    child: Row(
                      children: [
                        _BackBtn(colors: c),
                        const SizedBox(width: 14),
                        Text(
                          s.settings,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: c.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Görünüm Bölümü ───────────────────
                          _SectionLabel(text: s.appearance, color: c.settingsSectionLabel),
                          const SizedBox(height: 10),
                          _ThemeTile(settings: settings),
                          const SizedBox(height: 12),
                          _ThemeSelector(settings: settings),
                          const SizedBox(height: 16),

                          // ── Ses Bölümü ───────────────────────
                          _SoundTile(settings: settings),
                          const SizedBox(height: 24),

                          // ── Dil Bölümü ───────────────────────
                          _SectionLabel(text: s.language, color: c.settingsSectionLabel),
                          const SizedBox(height: 10),
                          _LangSelector(settings: settings),
                          const SizedBox(height: 32),

                          // ── Hakkında ─────────────────────────
                          _SectionLabel(text: s.about, color: c.settingsSectionLabel),
                          const SizedBox(height: 10),
                          _AboutTile(settings: settings),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Geri Butonu ─────────────────────────────────────────────────
class _BackBtn extends StatelessWidget {
  final dynamic colors;
  const _BackBtn({required this.colors});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: colors.glassBg,
          border: Border.all(color: colors.glassBorder, width: 1),
        ),
        child: Icon(Icons.arrow_back_ios_new_rounded,
            color: colors.glassIcon, size: 18),
      ),
    );
  }
}

// ── Bölüm Etiketi ────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  final Color color;
  const _SectionLabel({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: 1.5,
      ),
    );
  }
}

// ── Tema Kartı ───────────────────────────────────────────────────
class _ThemeTile extends StatelessWidget {
  final SettingsProvider settings;
  const _ThemeTile({required this.settings});

  @override
  Widget build(BuildContext context) {
    final c = settings.colors;
    final s = settings.strings;
    final isDark = settings.isDark;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        settings.toggleTheme();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: c.settingsTileBg,
          border: Border.all(color: c.settingsTileBorder, width: 1),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          children: [
            // İkon
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF6C63FF), const Color(0xFF9B59B6)]
                      : [const Color(0xFFFFD700), const Color(0xFFFFA500)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isDark
                            ? const Color(0xFF6C63FF)
                            : const Color(0xFFFFD700))
                        .withValues(alpha: 0.4),
                    blurRadius: 10,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Icon(
                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            // Metin
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isDark ? s.darkMode : s.lightMode,
                    style: GoogleFonts.poppins(
                      color: c.primaryText,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    isDark ? 'Aktif' : 'Active',
                    style: GoogleFonts.poppins(
                      color: c.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            // Toggle
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 52,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: isDark
                    ? const Color(0xFF6C63FF)
                    : const Color(0xFFE0E0E0),
              ),
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    left: isDark ? 24 : 2,
                    top: 2,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dil Seçici ───────────────────────────────────────────────────
class _LangSelector extends StatelessWidget {
  final SettingsProvider settings;
  const _LangSelector({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _LangBtn(settings: settings, locale: 'tr')),
        const SizedBox(width: 12),
        Expanded(child: _LangBtn(settings: settings, locale: 'en')),
      ],
    );
  }
}

class _LangBtn extends StatelessWidget {
  final SettingsProvider settings;
  final String locale;
  const _LangBtn({required this.settings, required this.locale});

  @override
  Widget build(BuildContext context) {
    final c = settings.colors;
    final isSelected = settings.locale == locale;
    final flag = locale == 'tr' ? '🇹🇷' : '🇬🇧';
    final label = locale == 'tr' ? 'Türkçe' : 'English';

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        settings.setLocale(locale);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 64,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF9B59B6)])
              : null,
          color: isSelected ? null : c.settingsTileBg,
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : c.settingsTileBorder,
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(flag, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: isSelected ? Colors.white : c.secondaryText,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Hakkında Kartı ───────────────────────────────────────────────
class _AboutTile extends StatelessWidget {
  final SettingsProvider settings;
  const _AboutTile({required this.settings});

  @override
  Widget build(BuildContext context) {
    final c = settings.colors;
    final s = settings.strings;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: c.settingsTileBg,
        border: Border.all(color: c.settingsTileBorder, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              gradient: const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
              ),
            ),
            child: const Icon(Icons.grid_4x4_rounded,
                color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.version,
                style: GoogleFonts.poppins(
                  color: c.primaryText,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Orbay Studio',
                style: GoogleFonts.poppins(
                  color: const Color(0xFF6C63FF),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                s.madeWith,
                style: GoogleFonts.poppins(
                    color: c.secondaryText, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Ses Efektleri Tile ──────────────────────────────────────────
class _SoundTile extends StatelessWidget {
  final SettingsProvider settings;
  const _SoundTile({required this.settings});

  @override
  Widget build(BuildContext context) {
    final c = settings.colors;
    final s = settings.strings;
    final isOn = settings.sound;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        settings.toggleSound();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: c.settingsTileBg,
          border: Border.all(color: c.settingsTileBorder, width: 1),
        ),
        child: Row(
          children: [
            // İkon
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                gradient: LinearGradient(
                  colors: isOn
                      ? [const Color(0xFF43E97B), const Color(0xFF38F9D7)]
                      : [const Color(0xFF555555), const Color(0xFF888888)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isOn
                            ? const Color(0xFF43E97B)
                            : const Color(0xFF555555))
                        .withValues(alpha: 0.4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Icon(
                isOn
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.soundEffects,
                    style: GoogleFonts.poppins(
                      color: c.primaryText,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    isOn ? s.soundOn : s.soundOff,
                    style: GoogleFonts.poppins(
                      color: c.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            // Toggle
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 52,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: isOn
                    ? const Color(0xFF43E97B)
                    : const Color(0xFFE0E0E0),
              ),
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    left: isOn ? 24 : 2,
                    top: 2,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
class _ThemeSelector extends StatelessWidget {
  final SettingsProvider settings;
  const _ThemeSelector({required this.settings});

  @override
  Widget build(BuildContext context) {
    final c = settings.colors;

    final themes = [
      _ThemeItem(ThemeType.defaultTheme, settings.locale == 'tr' ? 'Klasik' : 'Classic', const [Color(0xFF6C63FF), Color(0xFF9B59B6)]),
      _ThemeItem(ThemeType.sunset, settings.locale == 'tr' ? 'Gün Batımı' : 'Sunset', const [Color(0xFFFA709A), Color(0xFFFEE140)]),
      _ThemeItem(ThemeType.ocean, settings.locale == 'tr' ? 'Okyanus' : 'Ocean', const [Color(0xFF4E65FF), Color(0xFF92EFFD)]),
      _ThemeItem(ThemeType.emerald, settings.locale == 'tr' ? 'Zümrüt' : 'Emerald', const [Color(0xFF10B981), Color(0xFF38F9D7)]),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: c.settingsTileBg,
        border: Border.all(color: c.settingsTileBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            settings.locale == 'tr' ? 'Tema Paketleri' : 'Theme Packs',
            style: GoogleFonts.poppins(
              color: c.primaryText,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: themes.map((t) {
              final isSelected = settings.themeType == t.type;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  settings.setThemeType(t.type);
                },
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: t.colors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: isSelected ? c.primaryText : Colors.transparent,
                          width: 2.5,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: t.colors.first.withValues(alpha: 0.4),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                )
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
                          : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t.name,
                      style: GoogleFonts.poppins(
                        color: isSelected ? c.primaryText : c.secondaryText,
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ThemeItem {
  final ThemeType type;
  final String name;
  final List<Color> colors;
  _ThemeItem(this.type, this.name, this.colors);
}

