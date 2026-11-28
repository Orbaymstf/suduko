/// Uygulamadaki tüm metinler — Türkçe / İngilizce
class AppStrings {
  final String locale; // 'tr' | 'en'
  const AppStrings(this.locale);

  bool get isTr => locale == 'tr';

  // ── Ana Menü ─────────────────────────────────────────────────
  String get challengeMind   => isTr ? 'Zihnini Zorla'             : 'Challenge Your Mind';
  String get selectDiff      => isTr ? 'Zorluk Seç'                : 'Select Difficulty';

  // Zorluk etiketleri
  String get easy            => isTr ? 'KOLAY'                     : 'EASY';
  String get easySub         => isTr ? 'Başlangıç'                 : 'Beginner';
  String get medium          => isTr ? 'ORTA'                      : 'MEDIUM';
  String get mediumSub       => isTr ? 'Sıradan'                   : 'Regular';
  String get hard            => isTr ? 'ZOR'                       : 'HARD';
  String get hardSub         => isTr ? 'Zorlayıcı'                 : 'Challenging';
  String get expert          => isTr ? 'UZMAN'                     : 'EXPERT';
  String get expertSub       => isTr ? 'Sadece Profesyoneller'      : 'Pros Only';
  String get custom          => isTr ? 'ÖZEL'                      : 'CUSTOM';
  String get customSub       => isTr ? 'Kendi Bulmacan'             : 'Your Puzzle';

  // ── Oyun Ekranı ───────────────────────────────────────────────
  String get undo            => isTr ? 'Geri Al'                   : 'Undo';
  String get erase           => isTr ? 'Sil'                       : 'Erase';
  String get note            => isTr ? 'Not'                       : 'Note';
  String get hint            => isTr ? 'İpucu'                     : 'Hint';
  String get normalMode      => isTr ? 'Normal'                    : 'Normal';
  String get noteMode        => isTr ? 'Not'                       : 'Note';

  // İstatistik şeridi
  String diffLabel(String d) {
    switch (d) {
      case 'easy':   return easy;
      case 'medium': return medium;
      case 'hard':   return hard;
      case 'expert': return expert;
      case 'custom': return custom;
      default:       return d;
    }
  }

  // ── Diyaloglar ────────────────────────────────────────────────
  String get congrats        => isTr ? 'Tebrikler! 🎉'             : 'Congratulations! 🎉';
  String get puzzleSolved    => isTr ? 'Bulmacayı çözdün!'         : 'Puzzle solved!';
  String get gameOver        => isTr ? 'Oyun Bitti!'               : 'Game Over!';
  String get threeMistakes   => isTr ? '3 hata yaptın.'            : 'You made 3 mistakes.';
  String get timeLabel       => isTr ? 'Süre'                      : 'Time';
  String get livesLabel      => isTr ? 'Kalan Can'                 : 'Lives Left';
  String get mainMenu        => isTr ? 'Ana Menü'                  : 'Main Menu';
  String get newGame         => isTr ? 'Yeni Oyun'                 : 'New Game';
  String get retry           => isTr ? 'Tekrar'                    : 'Retry';
  String get restartTitle    => isTr ? 'Yeniden Başla?'            : 'Restart?';
  String get restartMsg      => isTr ? 'Mevcut oyunu kaybedeceksin.' : 'You will lose the current game.';
  String get cancel          => isTr ? 'İptal'                     : 'Cancel';
  String get startBtn        => isTr ? 'Başlat'                    : 'Start';
  String get noHintsTitle    => isTr ? 'İpucu Kalmadı'             : 'Out of Hints';
  String get noHintsMsg      => isTr ? 'Yeni bir ipucu için 1 saat bekleyebilir veya reklam izleyerek hemen +1 ipucu kazanabilirsin.' : 'Wait 1 hour for a new hint or watch an ad to earn +1 hint right now.';
  String get watchAdForHint  => isTr ? 'Reklam İzle (+1 İpucu)'   : 'Watch Ad (+1 Hint)';
  String get watchAdForLife  => isTr ? 'Reklam İzle (+1 Can)'     : 'Watch Ad (+1 Life)';
  String get adNotReady      => isTr ? 'Reklam yükleniyor, lütfen biraz sonra tekrar dene.' : 'Ad is loading, please try again shortly.';

  // ── Ayarlar ───────────────────────────────────────────────────
  String get settings        => isTr ? 'Ayarlar'                   : 'Settings';
  String get appearance      => isTr ? 'Görünüm'                   : 'Appearance';
  String get darkMode        => isTr ? 'Karanlık Mod'              : 'Dark Mode';
  String get lightMode       => isTr ? 'Aydınlık Mod'              : 'Light Mode';
  String get language        => isTr ? 'Dil'                       : 'Language';
  String get langTr          => 'Türkçe';
  String get langEn          => 'English';
  String get soundEffects    => isTr ? 'Ses Efektleri'             : 'Sound Effects';
  String get soundOn         => isTr ? 'Açık'                      : 'On';
  String get soundOff        => isTr ? 'Kapalı'                    : 'Off';
  String get played          => isTr ? 'Oynandı'                   : 'Played';
  String get completed       => isTr ? 'Tamamlandı'                : 'Completed';
  String get about           => isTr ? 'Hakkında'                  : 'About';
  String get version         => 'Sudoku v1.0.1';
  String get madeWith        => isTr ? 'Orbay Studio tarafından Flutter ile yapıldı ❤️' : 'Made with Flutter by Orbay Studio ❤️';

  // ── İstatistikler ──────────────────────────────────────────────
  String get statistics      => isTr ? 'İstatistikler'             : 'Statistics';
  String get winRate         => isTr ? 'Kazanma Oranı'             : 'Win Rate';
  String get bestTime        => isTr ? 'En İyi Süre'               : 'Best Time';
  String get averageTime     => isTr ? 'Ortalama Süre'             : 'Avg Time';
  String get perfectGames    => isTr ? 'Kusursuz Galibiyet'        : 'Perfect Games';
  String get currentStreak   => isTr ? 'Güncel Seri'               : 'Current Streak';
  String get bestStreak      => isTr ? 'En İyi Seri'               : 'Best Streak';
  String get noData          => isTr ? 'Veri Yok'                  : 'No Data';
  String get resetStats      => isTr ? 'İstatistikleri Sıfırla'     : 'Reset Stats';
  String get resetConfirm    => isTr ? 'Tüm istatistikleri sıfırlamak istediğinize emin misiniz?' : 'Are you sure you want to reset all statistics?';
  String get yes             => isTr ? 'Evet'                      : 'Yes';

  // ── Devam Etme ────────────────────────────────────────────────
  String get resume          => isTr ? 'Devam Et'                  : 'Resume';
  String get resumeGame      => isTr ? 'Oyuna Devam Et'            : 'Resume Game';
}
