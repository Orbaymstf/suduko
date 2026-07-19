import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import 'game_screen.dart';

class DailyChallengeScreen extends StatelessWidget {
  const DailyChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final gameProvider = context.watch<GameProvider>();
    final c = settings.colors;
    final isTr = settings.locale == 'tr';

    final now = DateTime.now();
    final year = now.year;
    final month = now.month;
    
    // Ay isimleri
    final monthsTr = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
    final monthsEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    final monthName = isTr ? monthsTr[month - 1] : monthsEn[month - 1];

    final daysInMonth = DateTime(year, month + 1, 0).day;
    final firstDayOffset = DateTime(year, month, 1).weekday - 1; // 0 = Pazartesi, 6 = Pazar

    // Haftanın günleri kısaltmaları
    final weekdaysTr = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    final weekdaysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final weekdays = isTr ? weekdaysTr : weekdaysEn;

    // Tamamlanan günleri sayalım
    int completedCount = 0;
    for (int day = 1; day <= daysInMonth; day++) {
      final dateStr = DateTime(year, month, day).toIso8601String().split('T')[0];
      if (settings.isDailyCompleted(dateStr)) {
        completedCount++;
      }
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
            children: [
              // ── Üst Bar ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: c.glassBg,
                          border: Border.all(color: c.glassBorder, width: 1),
                        ),
                        child: Icon(Icons.arrow_back_ios_new_rounded, color: c.glassIcon, size: 18),
                      ),
                    ),
                    const Spacer(),
                    Column(
                      children: [
                        Text(
                          isTr ? 'GÜNLÜK BULMACA' : 'DAILY CHALLENGE',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: c.primaryText,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          '$monthName $year',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6C63FF),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const SizedBox(width: 40), // Denge için
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ── Seri Bilgisi Şeridi ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: c.glassBg,
                    border: Border.all(color: c.glassBorder, width: 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StreakItem(
                        icon: Icons.workspace_premium_rounded,
                        color: const Color(0xFFF1C40F),
                        label: isTr ? 'Tamamlanan' : 'Completed',
                        value: '$completedCount / $daysInMonth',
                        textColor: c.primaryText,
                        subTextColor: c.secondaryText,
                      ),
                      Container(width: 1, height: 32, color: c.settingsDivider),
                      _StreakItem(
                        icon: Icons.local_fire_department_rounded,
                        color: const Color(0xFFFF5252),
                        label: isTr ? 'Aktif Seri' : 'Current Streak',
                        value: '${settings.currentStreak} ${isTr ? "Gün" : "Days"}',
                        textColor: c.primaryText,
                        subTextColor: c.secondaryText,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Takvim Tablosu Başlıkları (Haftanın Günleri) ────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: weekdays.map((day) {
                    return SizedBox(
                      width: (MediaQuery.of(context).size.width - 40) / 7,
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: c.hintText,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),

              // ── Takvim Izgarası (Grid) ────────────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                    ),
                    itemCount: firstDayOffset + daysInMonth,
                    itemBuilder: (context, index) {
                      if (index < firstDayOffset) {
                        return const SizedBox.shrink(); // Ayın ilk gününden önceki boş hücreler
                      }
                      
                      final dayNum = index - firstDayOffset + 1;
                      final cellDate = DateTime(year, month, dayNum);
                      final cellDateStr = cellDate.toIso8601String().split('T')[0];
                      
                      final isToday = cellDate.day == now.day && cellDate.month == now.month && cellDate.year == now.year;
                      final isFuture = cellDate.isAfter(now);
                      final isCompleted = settings.isDailyCompleted(cellDateStr);

                      return GestureDetector(
                        onTap: () {
                          if (isFuture) return;
                          HapticFeedback.mediumImpact();

                          if (isCompleted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isTr ? '$dayNum $monthName bulmacasını zaten tamamladınız! 🏆' : 'You have already completed the puzzle for $monthName $dayNum! 🏆',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: const Color(0xFFF39C12),
                              ),
                            );
                            return;
                          }

                          gameProvider.startDailyGame(date: cellDate);
                          Navigator.of(context).push(
                            PageRouteBuilder(
                              pageBuilder: (_, anim, __) => const GameScreen(),
                              transitionsBuilder: (_, anim, __, child) {
                                return FadeTransition(opacity: anim, child: child);
                              },
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isToday
                                  ? const Color(0xFF6C63FF)
                                  : (isCompleted ? const Color(0xFFF1C40F).withValues(alpha: 0.5) : c.glassBorder),
                              width: isToday ? 2 : 1,
                            ),
                            gradient: isCompleted
                                ? const LinearGradient(
                                    colors: [Color(0xFFF1C40F), Color(0xFFF39C12)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : (isToday
                                    ? LinearGradient(
                                        colors: [const Color(0xFF6C63FF).withValues(alpha: 0.2), const Color(0xFF6C63FF).withValues(alpha: 0.05)],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      )
                                    : null),
                            color: !isCompleted && !isToday ? c.glassBg : null,
                          ),
                          alignment: Alignment.center,
                          child: isFuture
                              ? Icon(Icons.lock_outline_rounded, color: c.hintText.withValues(alpha: 0.4), size: 16)
                              : (isCompleted
                                  ? const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 18)
                                  : Text(
                                      '$dayNum',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                                        color: isToday ? const Color(0xFF6C63FF) : c.primaryText,
                                      ),
                                    )),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final Color textColor;
  final Color subTextColor;

  const _StreakItem({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.textColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.15),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: subTextColor,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
