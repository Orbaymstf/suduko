import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../models/sudoku_model.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            const SizedBox(height: 16),
                            // Ayarlar butonu
                            Align(
                              alignment: Alignment.centerRight,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 16),
                                child: _SettingsBtn(colors: c),
                              ),
                            ),
                            const SizedBox(height: 20),
                            _Header(colors: c, strings: s),
                            const SizedBox(height: 36),
                            _DifficultySection(colors: c, strings: s),
                            const Spacer(),
                            Text(
                              s.version,
                              style: GoogleFonts.poppins(
                                color: c.hintText,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────
class _SettingsBtn extends StatelessWidget {
  final dynamic colors;
  const _SettingsBtn({required this.colors});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (_, anim, __) => const SettingsScreen(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                      begin: const Offset(0.08, 0), end: Offset.zero)
                  .animate(
                      CurvedAnimation(parent: anim, curve: Curves.easeOut)),
              child: child,
            ),
          ),
          transitionDuration: const Duration(milliseconds: 300),
        ),
      ),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          color: colors.glassBg,
          border: Border.all(color: colors.glassBorder, width: 1),
        ),
        child:
            Icon(Icons.settings_rounded, color: colors.glassIcon, size: 22),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final dynamic colors;
  final dynamic strings;
  const _Header({required this.colors, required this.strings});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 82,
          height: 82,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.45),
                blurRadius: 28,
                spreadRadius: 3,
              ),
            ],
          ),
          child: const Icon(Icons.grid_4x4_rounded,
              color: Colors.white, size: 44),
        ),
        const SizedBox(height: 18),
        Text(
          'SUDOKU',
          style: GoogleFonts.poppins(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: colors.primaryText,
            letterSpacing: 8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          strings.challengeMind,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: colors.hintText,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
class _DifficultySection extends StatelessWidget {
  final dynamic colors;
  final dynamic strings;
  const _DifficultySection({required this.colors, required this.strings});

  @override
  Widget build(BuildContext context) {
    final diffs = [
      _DiffInfo(
        difficulty: Difficulty.easy,
        label: strings.easy,
        sub: strings.easySub,
        icon: Icons.sentiment_satisfied_alt_rounded,
        gradColors: const [Color(0xFF43E97B), Color(0xFF38F9D7)],
        glow: const Color(0xFF43E97B),
      ),
      _DiffInfo(
        difficulty: Difficulty.medium,
        label: strings.medium,
        sub: strings.mediumSub,
        icon: Icons.psychology_rounded,
        gradColors: const [Color(0xFF4E65FF), Color(0xFF92EFFD)],
        glow: const Color(0xFF4E65FF),
      ),
      _DiffInfo(
        difficulty: Difficulty.hard,
        label: strings.hard,
        sub: strings.hardSub,
        icon: Icons.local_fire_department_rounded,
        gradColors: const [Color(0xFFFA709A), Color(0xFFFEE140)],
        glow: const Color(0xFFFA709A),
      ),
      _DiffInfo(
        difficulty: Difficulty.expert,
        label: strings.expert,
        sub: strings.expertSub,
        icon: Icons.bolt_rounded,
        gradColors: const [Color(0xFF9B59B6), Color(0xFF2980B9)],
        glow: const Color(0xFF9B59B6),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.selectDiff,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: colors.settingsSectionLabel,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          ...diffs.map((d) => Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: _DiffCard(info: d),
              )),
        ],
      ),
    );
  }
}

class _DiffInfo {
  final Difficulty difficulty;
  final String label;
  final String sub;
  final IconData icon;
  final List<Color> gradColors;
  final Color glow;

  const _DiffInfo({
    required this.difficulty,
    required this.label,
    required this.sub,
    required this.icon,
    required this.gradColors,
    required this.glow,
  });
}

class _DiffCard extends StatefulWidget {
  final _DiffInfo info;
  const _DiffCard({required this.info});

  @override
  State<_DiffCard> createState() => _DiffCardState();
}

class _DiffCardState extends State<_DiffCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
      lowerBound: 0.96,
      upperBound: 1.0,
    )..value = 1.0;
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final s = settings.strings;
    final playedCount = settings.getPlayedCount(widget.info.difficulty);
    final completedCount = settings.getCompletedCount(widget.info.difficulty);

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) =>
          Transform.scale(scale: _ctrl.value, child: child),
      child: GestureDetector(
        onTapDown: (_) => _ctrl.reverse(),
        onTapUp: (_) {
          _ctrl.forward();
          _start(context);
        },
        onTapCancel: () => _ctrl.forward(),
        child: Container(
          height: 74,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(colors: widget.info.gradColors),
            boxShadow: [
              BoxShadow(
                color: widget.info.glow.withValues(alpha: 0.32),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 18),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(widget.info.icon,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.info.label,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      widget.info.sub,
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 10.5,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${s.played}: $playedCount  •  ${s.completed}: $completedCount',
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded,
                  color: Colors.white70, size: 15),
              const SizedBox(width: 18),
            ],
          ),
        ),
      ),
    );
  }

  void _start(BuildContext context) {
    context.read<GameProvider>().startNewGame(widget.info.difficulty);
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => const GameScreen(),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
                    begin: const Offset(0, 0.06), end: Offset.zero)
                .animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOut)),
            child: child,
          ),
        ),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }
}
