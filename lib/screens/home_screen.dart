import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../models/sudoku_model.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';
import 'solver_screen.dart';
import 'daily_challenge_screen.dart';
import '../widgets/unity_banner_widget.dart';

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
                            // Üst Bar (Seviye/Rütbe ve Ayarlar/İstatistikler)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  _RankHeader(colors: c, strings: s),
                                  const Spacer(),
                                  _StatsBtn(colors: c),
                                  const SizedBox(width: 12),
                                  _SettingsBtn(colors: c),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            _Header(colors: c, strings: s),
                            const SizedBox(height: 12),
                            _QuickActionsRow(colors: c, strings: s),
                            _DailyChallengeCard(colors: c, strings: s),
                            const SizedBox(height: 12),
                            _DifficultySection(colors: c, strings: s),
                            const Spacer(),
                            Text(
                              s.version,
                              style: GoogleFonts.poppins(
                                color: c.hintText,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const UnityBannerWidget(),
                            const SizedBox(height: 8),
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
class _StatsBtn extends StatelessWidget {
  final dynamic colors;
  const _StatsBtn({required this.colors});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (_, anim, __) => const StatisticsScreen(),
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
            Icon(Icons.bar_chart_rounded, color: colors.glassIcon, size: 22),
      ),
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
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Text(
            'SUDOKU',
            style: GoogleFonts.poppins(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: colors.primaryText,
              letterSpacing: 8,
              height: 1.0,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4.5),
          child: Text(
            'MIND MASTER',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFFF6584),
              letterSpacing: 4.5,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          strings.challengeMind,
          style: GoogleFonts.poppins(
            fontSize: 11,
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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _DiffCard(info: diffs[0])),
              const SizedBox(width: 12),
              Expanded(child: _DiffCard(info: diffs[1])),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _DiffCard(info: diffs[2])),
              const SizedBox(width: 12),
              Expanded(child: _DiffCard(info: diffs[3])),
            ],
          ),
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
          height: 86,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.info.gradColors,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.info.glow.withValues(alpha: 0.28),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(widget.info.icon, color: Colors.white, size: 20),
                  Text(
                    '${s.completed}: $completedCount',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 8.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.info.label,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    widget.info.sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _start(BuildContext context) {
    final settings = context.read<SettingsProvider>();
    final c = settings.colors;
    final s = settings.strings;
    final isTr = settings.locale == 'tr';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (bCtx) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(26),
              topRight: Radius.circular(26),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                spreadRadius: 2,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: c.hintText.withValues(alpha: 0.3),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                isTr ? 'Oyun Modu Seç' : 'Select Play Mode',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: c.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isTr ? 'Sudoku deneyiminizi nasıl istersiniz?' : 'How would you like to play?',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  color: c.secondaryText,
                ),
              ),
              const SizedBox(height: 20),
              _PlayModeTile(
                colors: c,
                icon: Icons.shield_rounded,
                color: const Color(0xFF6C63FF),
                title: isTr ? 'Klasik Mod' : 'Classic Mode',
                subtitle: isTr ? '3 can hakkı ve zaman yarışı.' : '3 lives limit and timer run.',
                onTap: () {
                  Navigator.pop(bCtx);
                  _launchGame(context, isZenMode: false);
                },
              ),
              const SizedBox(height: 12),
              _PlayModeTile(
                colors: c,
                icon: Icons.all_inclusive_rounded,
                color: const Color(0xFFFF6584),
                title: isTr ? 'Zen Modu' : 'Zen Mode',
                subtitle: isTr ? 'Sınırsız can, baskısız rahatlayıcı oyun.' : 'Infinite lives, relaxed solving.',
                onTap: () {
                  Navigator.pop(bCtx);
                  _launchGame(context, isZenMode: true);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  void _launchGame(BuildContext context, {required bool isZenMode}) {
    context.read<GameProvider>().startNewGame(widget.info.difficulty, isZenMode: isZenMode);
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

// ─────────────────────────────────────────────────────────────────
class _QuickActionsRow extends StatelessWidget {
  final dynamic colors;
  final dynamic strings;
  const _QuickActionsRow({required this.colors, required this.strings});

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final settings = context.watch<SettingsProvider>();
    final isTr = settings.locale == 'tr';
    final hasSaved = gameProvider.hasSavedGame;

    String resumeTitle = isTr ? 'Devam Et' : 'Resume';
    String resumeSub = isTr ? 'Kayıt yok' : 'No save';
    List<Color> resumeGrad = [const Color(0xFF33334C), const Color(0xFF4C4C66)]; // disabled colors
    IconData resumeIcon = Icons.play_arrow_rounded;

    if (hasSaved) {
      final state = gameProvider.gameState;
      final diff = state?.difficulty ?? Difficulty.easy;
      final diffLabel = _diffName(diff, isTr);
      final timeStr = gameProvider.formattedTime;
      resumeTitle = isTr ? 'Devam Et' : 'Resume';
      resumeSub = '$diffLabel • $timeStr';
      resumeGrad = const [Color(0xFF6C63FF), Color(0xFFFF6584)];
    } else {
      resumeTitle = isTr ? 'Hızlı Oyna' : 'Quick Play';
      resumeSub = isTr ? 'Rastgele zorluk' : 'Random difficulty';
      resumeGrad = const [Color(0xFF8E2DE2), const Color(0xFF4A00E0)];
      resumeIcon = Icons.flash_on_rounded;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // Sol: Devam Et / Hızlı Oyna
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                if (hasSaved) {
                  gameProvider.resumeGame();
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (_, anim, __) => const GameScreen(),
                      transitionsBuilder: (_, anim, __, child) {
                        return FadeTransition(opacity: anim, child: child);
                      },
                    ),
                  );
                } else {
                  final randomDiff = Difficulty.values[DateTime.now().millisecond % 4];
                  gameProvider.startNewGame(randomDiff);
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (_, anim, __) => const GameScreen(),
                      transitionsBuilder: (_, anim, __, child) {
                        return FadeTransition(opacity: anim, child: child);
                      },
                    ),
                  );
                }
              },
              child: Container(
                height: 80,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: resumeGrad,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: resumeGrad.first.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                      child: Icon(resumeIcon, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            resumeTitle,
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            resumeSub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Sağ: Çözücü & Tarayıcı
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                Navigator.of(context).push(
                  PageRouteBuilder(
                    pageBuilder: (_, anim, __) => const SolverScreen(),
                    transitionsBuilder: (_, anim, __, child) {
                      return FadeTransition(opacity: anim, child: child);
                    },
                  ),
                );
              },
              child: Container(
                height: 80,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2C3E50), Color(0xFF3498DB)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3498DB).withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                      child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isTr ? 'Çözücü & Tarayıcı' : 'Solver & Scanner',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isTr ? 'Kamera ile çöz' : 'Solve with camera',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _diffName(Difficulty d, bool isTr) {
    switch (d) {
      case Difficulty.easy: return isTr ? 'KOLAY' : 'EASY';
      case Difficulty.medium: return isTr ? 'ORTA' : 'MEDIUM';
      case Difficulty.hard: return isTr ? 'ZOR' : 'HARD';
      case Difficulty.expert: return isTr ? 'UZMAN' : 'EXPERT';
      case Difficulty.custom: return isTr ? 'KENDİN ÇÖZ' : 'CUSTOM';
    }
  }
}

// ─────────────────────────────────────────────────────────────────
class _DailyChallengeCard extends StatelessWidget {
  final dynamic colors;
  final dynamic strings;
  const _DailyChallengeCard({required this.colors, required this.strings});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final gameProvider = context.watch<GameProvider>();
    final isTr = settings.locale == 'tr';

    final now = DateTime.now();
    final dateStr = now.toIso8601String().split('T')[0];
    final isCompleted = settings.isDailyCompleted(dateStr);

    final monthsTr = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
    final monthsEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    final monthName = isTr ? monthsTr[now.month - 1] : monthsEn[now.month - 1];
    final dateDisplay = '${now.day} $monthName';

    final grad = isCompleted
        ? const [Color(0xFFF1C40F), Color(0xFFF39C12)]
        : const [Color(0xFFFF5F6D), Color(0xFFFFC371)];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          Navigator.of(context).push(
            PageRouteBuilder(
              pageBuilder: (_, anim, __) => const DailyChallengeScreen(),
              transitionsBuilder: (_, anim, __, child) {
                return FadeTransition(opacity: anim, child: child);
              },
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: grad,
            ),
            boxShadow: [
              BoxShadow(
                color: grad.first.withValues(alpha: 0.3),
                blurRadius: 12,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                child: Icon(
                  isCompleted ? Icons.workspace_premium_rounded : Icons.today_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isTr ? 'Günlük Bulmaca' : 'Daily Challenge',
                      style: GoogleFonts.poppins(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isCompleted
                          ? (isTr ? 'Tebrikler! Tamamlandı' : 'Congrats! Completed')
                          : '$dateDisplay • ${isTr ? "Bugünün meydan okuması" : "Today\'s challenge"}',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isCompleted ? Icons.check_circle_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
class _RankHeader extends StatelessWidget {
  final dynamic colors;
  final dynamic strings;
  const _RankHeader({required this.colors, required this.strings});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isTr = settings.locale == 'tr';

    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (_, anim, __) => const StatisticsScreen(),
            transitionsBuilder: (_, anim, __, child) => FadeTransition(
              opacity: anim,
              child: child,
            ),
          ),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: settings.rankGradient,
              ),
              boxShadow: [
                BoxShadow(
                  color: settings.rankGradient.first.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              ]
            ),
            child: Icon(settings.rankIcon, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                settings.rankName,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: colors.primaryText,
                ),
              ),
              Text(
                '${isTr ? "Seviye" : "Level"} ${settings.level}',
                style: GoogleFonts.poppins(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: colors.secondaryText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
class _PlayModeTile extends StatelessWidget {
  final dynamic colors;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PlayModeTile({
    required this.colors,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: colors.glassBg,
          border: Border.all(color: colors.glassBorder, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.15),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: colors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.secondaryText, size: 20),
          ],
        ),
      ),
    );
  }
}
