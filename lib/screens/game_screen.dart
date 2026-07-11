import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../models/sudoku_model.dart';
import '../widgets/sudoku_board.dart';
import '../widgets/number_pad.dart';
import '../widgets/action_bar.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final c = settings.colors;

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
          child: Consumer<GameProvider>(
            builder: (context, provider, _) {
              final state = provider.gameState;
              if (state == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.isCompleted && !provider.hasShownEndDialog) {
                provider.setHasShownEndDialog(true);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _showDialog(context, _CompletionDialog(provider: provider));
                });
              }
              if (provider.isGameOver && !provider.hasShownEndDialog) {
                provider.setHasShownEndDialog(true);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _showDialog(context, _GameOverDialog(provider: provider));
                });
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  // Sabit yükseklikler (px)
                  const topBarH   = 54.0;
                  const statsH    = 52.0;
                  const actionH   = 62.0;
                  const numberH   = 64.0;
                  const gaps      = 8.0 + 10.0 + 10.0 + 8.0 + 10.0; // aralar
                  const fixedH    = topBarH + statsH + actionH + numberH + gaps;

                  final available = constraints.maxHeight - fixedH;
                  // Tahtayı kare tut, ekran genişliğini de geçmesin
                  final boardSize = (available < constraints.maxWidth - 20)
                      ? available
                      : constraints.maxWidth - 20;

                  return Column(
                    children: [
                      // ── Üst Bar ───────────────────────
                      SizedBox(height: topBarH, child: _TopBar(provider: provider)),
                      const SizedBox(height: 8),

                      // ── İstatistik ────────────────────
                      SizedBox(height: statsH, child: _StatsStrip(provider: provider)),
                      const SizedBox(height: 10),

                      // ── Tahta ─────────────────────────
                      Center(
                        child: SizedBox(
                          width: boardSize,
                          height: boardSize,
                          child: const SudokuBoard(),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // ── Aksiyon ───────────────────────
                      SizedBox(height: actionH, child: const ActionBar()),
                      const SizedBox(height: 8),

                      // ── Sayı Tuş Takımı ───────────────
                      SizedBox(height: numberH, child: const NumberPad()),
                      const SizedBox(height: 10),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showDialog(BuildContext context, Widget dialog) {
    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => dialog,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  ÜST BAR
// ═══════════════════════════════════════════════════════════════
class _TopBar extends StatelessWidget {
  final GameProvider provider;
  const _TopBar({required this.provider});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final c = settings.colors;
    final s = settings.strings;
    final difficulty = provider.gameState?.difficulty ?? Difficulty.easy;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          _GlassIconBtn(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),
          const Spacer(),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'SUDOKU',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: c.primaryText,
                  letterSpacing: 5,
                ),
              ),
              Text(
                s.diffLabel(_diffKey(difficulty)),
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: const Color(0xFF6C63FF),
                  letterSpacing: 3,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          _GlassIconBtn(
            icon: Icons.refresh_rounded,
            onTap: () => _confirmRestart(context, s, c),
          ),
        ],
      ),
    );
  }

  String _diffKey(Difficulty d) {
    switch (d) {
      case Difficulty.easy:   return 'easy';
      case Difficulty.medium: return 'medium';
      case Difficulty.hard:   return 'hard';
      case Difficulty.expert: return 'expert';
    }
  }

  void _confirmRestart(BuildContext context, dynamic s, dynamic c) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.restartTitle,
            style: GoogleFonts.poppins(
                color: c.primaryText, fontWeight: FontWeight.bold)),
        content: Text(s.restartMsg,
            style: GoogleFonts.poppins(color: c.secondaryText)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel,
                style: GoogleFonts.poppins(color: c.hintText)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              provider.startNewGame(provider.gameState!.difficulty);
            },
            child: Text(s.startBtn,
                style: GoogleFonts.poppins(color: const Color(0xFF6C63FF))),
          ),
        ],
      ),
    );
  }
}

class _GlassIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _GlassIconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<SettingsProvider>().colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: c.glassBg,
          border: Border.all(color: c.glassBorder, width: 1),
        ),
        child: Icon(icon, color: c.glassIcon, size: 18),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  İSTATİSTİK ŞERİDİ
// ═══════════════════════════════════════════════════════════════
class _StatsStrip extends StatelessWidget {
  final GameProvider provider;
  const _StatsStrip({required this.provider});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final c = settings.colors;
    final s = settings.strings;
    return Consumer<GameProvider>(
      builder: (_, prov, __) {
        final state = prov.gameState!;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: c.stripBg,
              border: Border.all(color: c.stripBorder),
            ),
            child: Row(
              children: [
                // Süre
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.timer_rounded,
                          color: Color(0xFF6C63FF), size: 16),
                      const SizedBox(width: 5),
                      Text(
                        prov.formattedTime,
                        style: GoogleFonts.poppins(
                          color: c.stripText,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 26, color: c.stripDivider),
                // Kalpler
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (i) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Icon(
                          i < state.mistakeCount
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: i < state.mistakeCount
                              ? const Color(0xFFFF6584)
                              : c.hintText,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
                Container(width: 1, height: 26, color: c.stripDivider),
                // Not modu
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        state.isNoteMode
                            ? Icons.edit_note_rounded
                            : Icons.grid_view_rounded,
                        color: state.isNoteMode
                            ? const Color(0xFFFFD700)
                            : c.hintText,
                        size: 15,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        state.isNoteMode ? s.noteMode : s.normalMode,
                        style: GoogleFonts.poppins(
                          color: state.isNoteMode
                              ? const Color(0xFFFFD700)
                              : c.hintText,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  DİYALOGLAR
// ═══════════════════════════════════════════════════════════════
class _CompletionDialog extends StatelessWidget {
  final GameProvider provider;
  const _CompletionDialog({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: _DialogBox(
        borderColor: const Color(0xFF6C63FF),
        glowColor: const Color(0xFF6C63FF),
        children: [
          _GlowCircle(
            colors: const [Color(0xFF43E97B), Color(0xFF38F9D7)],
            glow: const Color(0xFF43E97B),
            icon: Icons.check_rounded,
          ),
          const SizedBox(height: 18),
          Text(
            context.watch<SettingsProvider>().strings.congrats,
            style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: context.watch<SettingsProvider>().colors.primaryText)),
          const SizedBox(height: 4),
          Text(
            context.watch<SettingsProvider>().strings.puzzleSolved,
            style: GoogleFonts.poppins(
                fontSize: 13,
                color: context.watch<SettingsProvider>().colors.secondaryText)),
          const SizedBox(height: 18),
          _InfoRow(Icons.timer_rounded,
              context.watch<SettingsProvider>().strings.timeLabel,
              provider.formattedTime),
          const SizedBox(height: 6),
          _InfoRow(Icons.favorite_rounded,
              context.watch<SettingsProvider>().strings.livesLabel,
              '${3 - (provider.gameState?.mistakeCount ?? 0)} / 3'),
          const SizedBox(height: 22),
          Row(children: [
            Expanded(
              child: _DlgBtn(
                  label: context.watch<SettingsProvider>().strings.mainMenu,
                  secondary: true,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  }),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DlgBtn(
                  label: context.watch<SettingsProvider>().strings.newGame,
                  onTap: () {
                    Navigator.of(context).pop();
                    provider.startNewGame(provider.gameState!.difficulty);
                  }),
            ),
          ]),
        ],
      ),
    );
  }
}

class _GameOverDialog extends StatelessWidget {
  final GameProvider provider;
  const _GameOverDialog({required this.provider});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>().strings;
    final c = context.watch<SettingsProvider>().colors;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: _DialogBox(
        borderColor: const Color(0xFFFF6584),
        glowColor: const Color(0xFFFF6584),
        children: [
          _GlowCircle(
            colors: const [Color(0xFFFA709A), Color(0xFFFEE140)],
            glow: const Color(0xFFFA709A),
            icon: Icons.close_rounded,
          ),
          const SizedBox(height: 18),
          Text(s.gameOver,
              style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: c.primaryText)),
          const SizedBox(height: 4),
          Text(s.threeMistakes,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: c.secondaryText)),
          const SizedBox(height: 22),
          Row(children: [
            Expanded(
              child: _DlgBtn(
                  label: s.mainMenu,
                  secondary: true,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  }),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DlgBtn(
                  label: s.retry,
                  onTap: () {
                    Navigator.of(context).pop();
                    provider.startNewGame(provider.gameState!.difficulty);
                  }),
            ),
          ]),
        ],
      ),
    );
  }
}

class _DialogBox extends StatelessWidget {
  final Color borderColor;
  final Color glowColor;
  final List<Widget> children;
  const _DialogBox(
      {required this.borderColor,
      required this.glowColor,
      required this.children});

  @override
  Widget build(BuildContext context) {
    final grad = context.watch<SettingsProvider>().colors.dialogGradient;
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          colors: grad,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: borderColor.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.2),
            blurRadius: 36,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final List<Color> colors;
  final Color glow;
  final IconData icon;
  const _GlowCircle(
      {required this.colors, required this.glow, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: colors),
        boxShadow: [
          BoxShadow(
              color: glow.withValues(alpha: 0.5),
              blurRadius: 20,
              spreadRadius: 3),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 40),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<SettingsProvider>().colors;
    return Row(
      children: [
        Icon(icon, color: c.secondaryText.withValues(alpha: 0.5), size: 14),
        const SizedBox(width: 7),
        Text(label,
            style: GoogleFonts.poppins(color: c.secondaryText, fontSize: 13)),
        const Spacer(),
        Text(value,
            style: GoogleFonts.poppins(
                color: c.primaryText,
                fontWeight: FontWeight.w600,
                fontSize: 13)),
      ],
    );
  }
}

class _DlgBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool secondary;
  const _DlgBtn(
      {required this.label, required this.onTap, this.secondary = false});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final c = settings.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          gradient: secondary
              ? null
              : const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF9B59B6)]),
          color: secondary ? c.glassBg : null,
          border: secondary
              ? Border.all(color: c.glassBorder)
              : null,
        ),
        alignment: Alignment.center,
        child: Text(label,
            style: GoogleFonts.poppins(
                color: secondary ? c.primaryText : Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14)),
      ),
    );
  }
}
