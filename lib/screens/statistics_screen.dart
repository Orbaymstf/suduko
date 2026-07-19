import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/settings_provider.dart';
import '../models/sudoku_model.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  String _selectedTab = 'easy';

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        final c = settings.colors;
        final s = settings.strings;

        final int played;
        final int completed;
        final double winRate;
        final int bestTime;
        final int avgTime;
        final int perfectGames;

        if (_selectedTab == 'zen') {
          played = settings.zenPlayed;
          completed = settings.zenCompleted;
          winRate = played > 0 ? (completed / played) * 100 : 0.0;
          bestTime = 0;
          avgTime = completed > 0 ? (settings.zenTotalTime ~/ completed) : 0;
          perfectGames = 0;
        } else {
          final diff = Difficulty.values.firstWhere((e) => e.name == _selectedTab, orElse: () => Difficulty.easy);
          played = settings.getPlayedCount(diff);
          completed = settings.getCompletedCount(diff);
          winRate = played > 0 ? (completed / played) * 100 : 0.0;
          bestTime = settings.getBestTime(diff);
          final totalTime = settings.getTotalTime(diff);
          avgTime = completed > 0 ? (totalTime ~/ completed) : 0;
          perfectGames = settings.getPerfectGamesCount(diff);
        }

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
                  // ── Başlık Barı ──────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                    child: Row(
                      children: [
                        _BackBtn(colors: c),
                        const SizedBox(width: 14),
                        Text(
                          s.statistics,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: c.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Genel Seriler Bölümü ────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _StreakSection(
                      colors: c,
                      strings: s,
                      currentStreak: settings.currentStreak,
                      bestStreak: settings.bestStreak,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _RankProgressSection(
                      colors: c,
                      strings: s,
                      totalXp: settings.totalXp,
                      level: settings.level,
                      xpInLevel: settings.xpInLevel,
                      nextLevelXp: settings.nextLevelXp,
                      rankName: settings.rankName,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Zorluk Sekme Seçici ──────────────────────────
                  _DifficultyTabBar(
                    selected: _selectedTab,
                    strings: s,
                    onChanged: (tab) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _selectedTab = tab;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // ── Detaylı İstatistikler Grid ───────────────────
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          _StatsGrid(
                            colors: c,
                            strings: s,
                            played: played,
                            completed: completed,
                            winRate: winRate,
                            bestTime: bestTime,
                            avgTime: avgTime,
                            perfectGames: perfectGames,
                          ),
                          const SizedBox(height: 20),
                          _AchievementsGallery(settings: settings),
                          const SizedBox(height: 36),

                          // İstatistik Sıfırlama Butonu
                          _ResetBtn(
                            colors: c,
                            strings: s,
                            onReset: () async {
                              await settings.resetStatistics();
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      s.isTr ? 'İstatistikler sıfırlandı.' : 'Statistics has been reset.',
                                      style: GoogleFonts.poppins(),
                                    ),
                                    backgroundColor: const Color(0xFF6C63FF),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 24),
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

// ── Seriler Bölümü ─────────────────────────────────────────────
class _StreakSection extends StatelessWidget {
  final dynamic colors;
  final dynamic strings;
  final int currentStreak;
  final int bestStreak;

  const _StreakSection({
    required this.colors,
    required this.strings,
    required this.currentStreak,
    required this.bestStreak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.settingsTileBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.settingsTileBorder, width: 1),
      ),
      child: Row(
        children: [
          // Alev İkonu
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                colors: [Color(0xFFFA709A), Color(0xFFFEE140)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFA709A).withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.local_fire_department_rounded,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          // Güncel Seri
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.currentStreak,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: colors.secondaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '$currentStreak',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    color: colors.primaryText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          // En İyi Seri
          Container(
            height: 40,
            width: 1,
            color: colors.settingsDivider,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.bestStreak,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: colors.secondaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '$bestStreak',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    color: colors.primaryText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Zorluk Tab Barı ─────────────────────────────────────────────
class _DifficultyTabBar extends StatelessWidget {
  final String selected;
  final dynamic strings;
  final ValueChanged<String> onChanged;

  const _DifficultyTabBar({
    required this.selected,
    required this.strings,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final diffs = [
      _TabInfo('easy', strings.easy, const [Color(0xFF43E97B), Color(0xFF38F9D7)]),
      _TabInfo('medium', strings.medium, const [Color(0xFF4E65FF), Color(0xFF92EFFD)]),
      _TabInfo('hard', strings.hard, const [Color(0xFFFA709A), Color(0xFFFEE140)]),
      _TabInfo('expert', strings.expert, const [Color(0xFF9B59B6), Color(0xFF2980B9)]),
      _TabInfo('custom', strings.custom, const [Color(0xFF2C3E50), Color(0xFF3498DB)]),
      _TabInfo('zen', 'ZEN', const [Color(0xFFFF6584), Color(0xFFFF8A00)]),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: diffs.map((t) {
          final isSel = selected == t.id;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(t.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: isSel ? LinearGradient(colors: t.gradColors) : null,
                  color: isSel ? null : Colors.white.withValues(alpha: 0.05),
                  border: Border.all(
                    color: isSel ? Colors.transparent : Colors.white.withValues(alpha: 0.1),
                    width: 1,
                  ),
                  boxShadow: isSel
                      ? [
                          BoxShadow(
                            color: t.gradColors.first.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : null,
                ),
                child: Text(
                  t.label,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                    color: isSel ? Colors.white : Colors.white70,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TabInfo {
  final String id;
  final String label;
  final List<Color> gradColors;
  _TabInfo(this.id, this.label, this.gradColors);
}

// ── İstatistik Grid Kartları ────────────────────────────────────
class _StatsGrid extends StatelessWidget {
  final dynamic colors;
  final dynamic strings;
  final int played;
  final int completed;
  final double winRate;
  final int bestTime;
  final int avgTime;
  final int perfectGames;

  const _StatsGrid({
    required this.colors,
    required this.strings,
    required this.played,
    required this.completed,
    required this.winRate,
    required this.bestTime,
    required this.avgTime,
    required this.perfectGames,
  });

  String _formatSeconds(int seconds) {
    if (seconds <= 0) return '-:--';
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Kazanma Oranı ve Oynanan/Tamamlanan (Yan yana iki kart)
        Row(
          children: [
            Expanded(
              child: _Card(
                colors: colors,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      strings.winRate,
                      style: GoogleFonts.poppins(fontSize: 12, color: colors.secondaryText, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 12),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 64,
                          height: 64,
                          child: CircularProgressIndicator(
                            value: winRate / 100,
                            strokeWidth: 6,
                            backgroundColor: colors.settingsTileBorder,
                            color: const Color(0xFF6C63FF),
                          ),
                        ),
                        Text(
                          '${winRate.round()}%',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: colors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Card(
                colors: colors,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.played,
                      style: GoogleFonts.poppins(fontSize: 12, color: colors.secondaryText, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$played',
                      style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: colors.primaryText),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.completed,
                      style: GoogleFonts.poppins(fontSize: 12, color: colors.secondaryText, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completed',
                      style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: colors.primaryText),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Süre Kartları (Yan yana iki kart)
        Row(
          children: [
            Expanded(
              child: _Card(
                colors: colors,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD700), size: 18),
                        const SizedBox(width: 6),
                        Text(
                          strings.bestTime,
                          style: GoogleFonts.poppins(fontSize: 12, color: colors.secondaryText, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatSeconds(bestTime),
                      style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: colors.primaryText),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Card(
                colors: colors,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.timer_rounded, color: Color(0xFF6C63FF), size: 18),
                        const SizedBox(width: 6),
                        Text(
                          strings.averageTime,
                          style: GoogleFonts.poppins(fontSize: 12, color: colors.secondaryText, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatSeconds(avgTime),
                      style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: colors.primaryText),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Kusursuz Galibiyet Kartı (Tam Genişlik)
        _Card(
          colors: colors,
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF00E5FF).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.star_rounded, color: Color(0xFF00E5FF), size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.perfectGames,
                      style: GoogleFonts.poppins(fontSize: 13, color: colors.primaryText, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      strings.isTr ? 'Hata yapmadan tamamlanan oyunlar' : 'Games completed with 0 mistakes',
                      style: GoogleFonts.poppins(fontSize: 10.5, color: colors.secondaryText),
                    ),
                  ],
                ),
              ),
              Text(
                '$perfectGames',
                style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: colors.primaryText),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Yardımcı Kart Tasarımı ─────────────────────────────────────
class _Card extends StatelessWidget {
  final dynamic colors;
  final Widget child;

  const _Card({required this.colors, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: colors.settingsTileBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.settingsTileBorder, width: 1),
      ),
      child: child,
    );
  }
}

// ── Sıfırlama Butonu ────────────────────────────────────────────
class _ResetBtn extends StatelessWidget {
  final dynamic colors;
  final dynamic strings;
  final VoidCallback onReset;

  const _ResetBtn({
    required this.colors,
    required this.strings,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showConfirmDialog(context),
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.redAccent.withValues(alpha: 0.1),
          border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3), width: 1.2),
        ),
        child: Text(
          strings.resetStats,
          style: GoogleFonts.poppins(
            color: Colors.redAccent,
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  void _showConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: colors.dialogGradient,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colors.settingsTileBorder, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 28),
                ),
                const SizedBox(height: 16),
                Text(
                  strings.resetStats,
                  style: GoogleFonts.poppins(
                    color: colors.primaryText,
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  strings.resetConfirm,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: colors.secondaryText,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.of(ctx).pop(),
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: colors.glassBg,
                            border: Border.all(color: colors.glassBorder, width: 1),
                          ),
                          child: Text(
                            strings.cancel,
                            style: GoogleFonts.poppins(
                              color: colors.primaryText,
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(ctx).pop();
                          onReset();
                        },
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.redAccent,
                          ),
                          child: Text(
                            strings.yes,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────
class _AchievementsGallery extends StatelessWidget {
  final SettingsProvider settings;
  const _AchievementsGallery({required this.settings});

  @override
  Widget build(BuildContext context) {
    final c = settings.colors;
    final s = settings.strings;

    final badges = [
      _BadgeInfo(
        'time_bender',
        s.isTr ? 'Zaman Bükücü' : 'Time Bender',
        s.isTr ? '3 dk altında bitir' : 'Solve under 3 mins',
        Icons.timer_rounded,
        const [Color(0xFF43E97B), Color(0xFF38F9D7)],
      ),
      _BadgeInfo(
        'perfect_mind',
        s.isTr ? 'Kusursuz Akıl' : 'Perfect Mind',
        s.isTr ? '0 hata ile tamamla' : 'Solve with 0 mistakes',
        Icons.favorite_rounded,
        const [Color(0xFFFA709A), Color(0xFFFEE140)],
      ),
      _BadgeInfo(
        'sudoku_master',
        s.isTr ? 'Sudoku Ustası' : 'Sudoku Master',
        s.isTr ? 'Uzman seviye tamamla' : 'Solve expert difficulty',
        Icons.bolt_rounded,
        const [Color(0xFF9B59B6), Color(0xFF2980B9)],
      ),
      _BadgeInfo(
        'streak_champ',
        s.isTr ? 'Seri Rekortmeni' : 'Streak Champion',
        s.isTr ? '5 galibiyet serisi' : '5 win streak',
        Icons.local_fire_department_rounded,
        const [Color(0xFFFF9F43), Color(0xFFFF5252)],
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.settingsTileBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.settingsTileBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.isTr ? 'Başarımlar ve Rozetler' : 'Achievements & Badges',
            style: GoogleFonts.poppins(
              color: c.primaryText,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.45,
            ),
            itemCount: badges.length,
            itemBuilder: (context, index) {
              final b = badges[index];
              final isUnlocked = settings.isAchievementUnlocked(b.id);
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isUnlocked
                      ? Colors.white.withValues(alpha: 0.04)
                      : Colors.black.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isUnlocked ? c.settingsTileBorder : Colors.transparent,
                    width: 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: isUnlocked ? LinearGradient(colors: b.gradColors) : null,
                        color: isUnlocked ? null : Colors.grey.withValues(alpha: 0.2),
                      ),
                      child: Icon(
                        isUnlocked ? b.icon : Icons.lock_outline_rounded,
                        color: isUnlocked ? Colors.white : Colors.white24,
                        size: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      b.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isUnlocked ? c.primaryText : c.hintText,
                      ),
                    ),
                    Text(
                      b.desc,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 8.5,
                        color: isUnlocked ? c.secondaryText : c.hintText,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BadgeInfo {
  final String id;
  final String name;
  final String desc;
  final IconData icon;
  final List<Color> gradColors;
  _BadgeInfo(this.id, this.name, this.desc, this.icon, this.gradColors);
}

// ─────────────────────────────────────────────────────────────────
class _RankProgressSection extends StatelessWidget {
  final dynamic colors;
  final dynamic strings;
  final int totalXp;
  final int level;
  final int xpInLevel;
  final int nextLevelXp;
  final String rankName;

  const _RankProgressSection({
    required this.colors,
    required this.strings,
    required this.totalXp,
    required this.level,
    required this.xpInLevel,
    required this.nextLevelXp,
    required this.rankName,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final progress = (xpInLevel / nextLevelXp).clamp(0.0, 1.0);
    final isTr = strings.isTr;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: colors.glassBg,
        border: Border.all(color: colors.glassBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: settings.rankGradient,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: settings.rankGradient.first.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Icon(settings.rankIcon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${isTr ? "Rütbe" : "Rank"}: $rankName',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${isTr ? "Seviye" : "Level"} $level',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$totalXp XP',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFFFD700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 8,
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: colors.settingsDivider,
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFD700)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$xpInLevel XP',
                style: GoogleFonts.poppins(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w500,
                  color: colors.secondaryText,
                ),
              ),
              Text(
                '$nextLevelXp XP',
                style: GoogleFonts.poppins(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w500,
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
