import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';
import '../models/sudoku_model.dart';
import '../services/sound_service.dart';
import '../theme/app_color_scheme.dart';

class SettingsProvider extends ChangeNotifier {
  bool _isDark  = true;
  String _locale = 'tr';
  bool _sound   = true;
  ThemeType _themeType = ThemeType.defaultTheme;
  int _totalXp = 0;
  int _zenPlayed = 0;
  int _zenCompleted = 0;
  int _zenTotalTime = 0;

  int _hintsCount = 3;
  DateTime? _lastHintRegenTime;
  Timer? _hintsTimer;

  final Map<String, int> _played = {'easy': 0, 'medium': 0, 'hard': 0, 'expert': 0, 'custom': 0};
  final Map<String, int> _completed = {'easy': 0, 'medium': 0, 'hard': 0, 'expert': 0, 'custom': 0};
  final Map<String, int> _bestTimes = {'easy': 0, 'medium': 0, 'hard': 0, 'expert': 0, 'custom': 0};
  final Map<String, int> _totalTimes = {'easy': 0, 'medium': 0, 'hard': 0, 'expert': 0, 'custom': 0};
  final Map<String, int> _perfectGames = {'easy': 0, 'medium': 0, 'hard': 0, 'expert': 0, 'custom': 0};
  int _currentStreak = 0;
  int _bestStreak = 0;
  final Map<String, bool> _dailyCompletes = {};

  final Map<String, bool> _achievements = {
    'time_bender': false,
    'perfect_mind': false,
    'sudoku_master': false,
    'streak_champ': false,
  };

  bool   get isDark   => _isDark;
  String get locale   => _locale;
  bool   get sound    => _sound;
  ThemeType get themeType => _themeType;
  int    get hintsCount => _hintsCount;
  DateTime? get lastHintRegenTime => _lastHintRegenTime;

  AppColorScheme get colors  => AppColorScheme(isDark: _isDark, themeType: _themeType);
  AppStrings     get strings => AppStrings(_locale);

  SettingsProvider() {
    _load();
    _startHintsTimer();
  }

  String _key(Difficulty d) {
    switch (d) {
      case Difficulty.easy: return 'easy';
      case Difficulty.medium: return 'medium';
      case Difficulty.hard: return 'hard';
      case Difficulty.expert: return 'expert';
      case Difficulty.custom: return 'custom';
    }
  }

  int getPlayedCount(Difficulty d) => _played[_key(d)] ?? 0;
  int getCompletedCount(Difficulty d) => _completed[_key(d)] ?? 0;
  int getBestTime(Difficulty d) => _bestTimes[_key(d)] ?? 0;
  int getTotalTime(Difficulty d) => _totalTimes[_key(d)] ?? 0;
  int getPerfectGamesCount(Difficulty d) => _perfectGames[_key(d)] ?? 0;
  int get currentStreak => _currentStreak;
  int get bestStreak => _bestStreak;

  bool isAchievementUnlocked(String id) => _achievements[id] ?? false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark  = prefs.getBool('isDark')   ?? true;
    _locale  = prefs.getString('locale') ?? 'tr';
    _sound   = prefs.getBool('sound')    ?? true;
    SoundService.instance.setEnabled(_sound);

    final themeName = prefs.getString('themeType') ?? 'defaultTheme';
    _themeType = ThemeType.values.firstWhere((e) => e.name == themeName, orElse: () => ThemeType.defaultTheme);

    _hintsCount = prefs.getInt('hintsCount') ?? 3;
    _totalXp = prefs.getInt('totalXp') ?? 0;
    _zenPlayed = prefs.getInt('zenPlayed') ?? 0;
    _zenCompleted = prefs.getInt('zenCompleted') ?? 0;
    _zenTotalTime = prefs.getInt('zenTotalTime') ?? 0;
    final lastRegenMillis = prefs.getInt('lastHintRegenTime');
    _lastHintRegenTime = lastRegenMillis != null
        ? DateTime.fromMillisecondsSinceEpoch(lastRegenMillis)
        : null;

    for (final diff in ['easy', 'medium', 'hard', 'expert', 'custom']) {
      _played[diff] = prefs.getInt('played_$diff') ?? 0;
      _completed[diff] = prefs.getInt('completed_$diff') ?? 0;
      _bestTimes[diff] = prefs.getInt('best_time_$diff') ?? 0;
      _totalTimes[diff] = prefs.getInt('total_time_$diff') ?? 0;
      _perfectGames[diff] = prefs.getInt('perfect_games_$diff') ?? 0;
    }
    _currentStreak = prefs.getInt('current_streak') ?? 0;
    _bestStreak = prefs.getInt('best_streak') ?? 0;

    final dailyKeys = prefs.getStringList('dailyCompletedDates') ?? [];
    _dailyCompletes.clear();
    for (final dKey in dailyKeys) {
      _dailyCompletes[dKey] = true;
    }

    for (final key in _achievements.keys) {
      _achievements[key] = prefs.getBool('achievement_$key') ?? false;
    }

    _checkHintRegeneration();
    notifyListeners();
  }

  void _startHintsTimer() {
    _hintsTimer?.cancel();
    _hintsTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _checkHintRegeneration();
    });
  }

  void _checkHintRegeneration() {
    if (_hintsCount >= 3) {
      if (_lastHintRegenTime != null) {
        _lastHintRegenTime = null;
        _saveHintsState();
      }
      return;
    }

    if (_lastHintRegenTime == null) {
      _lastHintRegenTime = DateTime.now();
      _saveHintsState();
      return;
    }

    final now = DateTime.now();
    final difference = now.difference(_lastHintRegenTime!);
    final hours = difference.inHours;

    if (hours >= 1) {
      _hintsCount = (_hintsCount + hours).clamp(0, 3);
      if (_hintsCount >= 3) {
        _lastHintRegenTime = null;
      } else {
        _lastHintRegenTime = _lastHintRegenTime!.add(Duration(hours: hours));
      }
      _saveHintsState();
      notifyListeners();
    }
  }

  Future<void> _saveHintsState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('hintsCount', _hintsCount);
    if (_lastHintRegenTime != null) {
      await prefs.setInt('lastHintRegenTime', _lastHintRegenTime!.millisecondsSinceEpoch);
    } else {
      await prefs.remove('lastHintRegenTime');
    }
  }

  bool consumeHint() {
    _checkHintRegeneration();
    if (_hintsCount <= 0) return false;

    _hintsCount--;
    if (_lastHintRegenTime == null) {
      _lastHintRegenTime = DateTime.now();
    }
    _saveHintsState();
    notifyListeners();
    return true;
  }

  void addHint([int count = 1]) {
    if (count <= 0) return;
    _hintsCount += count;
    if (_hintsCount >= 3) {
      _lastHintRegenTime = null;
    }
    _saveHintsState();
    notifyListeners();
  }

  Future<void> incrementPlayed(Difficulty d) async {
    final diffKey = _key(d);
    _played[diffKey] = (_played[diffKey] ?? 0) + 1;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('played_$diffKey', _played[diffKey]!);
  }

  Future<void> handleGameCompleted({
    required Difficulty difficulty,
    required int seconds,
    required int mistakes,
  }) async {
    final diffKey = _key(difficulty);
    _completed[diffKey] = (_completed[diffKey] ?? 0) + 1;
    _totalTimes[diffKey] = (_totalTimes[diffKey] ?? 0) + seconds;

    final currentBest = _bestTimes[diffKey] ?? 0;
    if (currentBest == 0 || seconds < currentBest) {
      _bestTimes[diffKey] = seconds;
    }

    if (mistakes == 0) {
      _perfectGames[diffKey] = (_perfectGames[diffKey] ?? 0) + 1;
    }

    _currentStreak++;
    if (_currentStreak > _bestStreak) {
      _bestStreak = _currentStreak;
    }

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('completed_$diffKey', _completed[diffKey]!);
    await prefs.setInt('total_time_$diffKey', _totalTimes[diffKey]!);
    await prefs.setInt('best_time_$diffKey', _bestTimes[diffKey]!);
    await prefs.setInt('perfect_games_$diffKey', _perfectGames[diffKey]!);
    await prefs.setInt('current_streak', _currentStreak);
    await prefs.setInt('best_streak', _bestStreak);
  }

  Future<void> handleGameFailed() async {
    _currentStreak = 0;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('current_streak', _currentStreak);
  }

  bool isDailyCompleted(String dateStr) => _dailyCompletes[dateStr] ?? false;

  Future<void> saveDailyCompleted(String dateStr) async {
    _dailyCompletes[dateStr] = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('dailyCompletedDates', _dailyCompletes.keys.toList());
  }

  Future<bool> unlockAchievement(String id) async {
    if (_achievements[id] == true) return false;
    _achievements[id] = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('achievement_$id', true);
    return true;
  }

  Future<void> resetStatistics() async {
    for (final diff in ['easy', 'medium', 'hard', 'expert', 'custom']) {
      _played[diff] = 0;
      _completed[diff] = 0;
      _bestTimes[diff] = 0;
      _totalTimes[diff] = 0;
      _perfectGames[diff] = 0;
    }
    _currentStreak = 0;
    _bestStreak = 0;
    _dailyCompletes.clear();

    for (final key in _achievements.keys) {
      _achievements[key] = false;
    }

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    for (final diff in ['easy', 'medium', 'hard', 'expert', 'custom']) {
      await prefs.remove('played_$diff');
      await prefs.remove('completed_$diff');
      await prefs.remove('best_time_$diff');
      await prefs.remove('total_time_$diff');
      await prefs.remove('perfect_games_$diff');
    }
    await prefs.remove('current_streak');
    await prefs.remove('best_streak');
    await prefs.remove('dailyCompletedDates');
    await prefs.remove('totalXp');
    await prefs.remove('zenPlayed');
    await prefs.remove('zenCompleted');
    await prefs.remove('zenTotalTime');
    for (final key in _achievements.keys) {
      await prefs.remove('achievement_$key');
    }
    _totalXp = 0;
    _zenPlayed = 0;
    _zenCompleted = 0;
    _zenTotalTime = 0;
  }

  Future<void> setThemeType(ThemeType type) async {
    if (_themeType == type) return;
    _themeType = type;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeType', type.name);
  }

  Future<void> toggleTheme() async {
    _isDark = !_isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', _isDark);
    notifyListeners();
  }

  Future<void> setLocale(String locale) async {
    if (_locale == locale) return;
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', _locale);
    notifyListeners();
  }

  Future<void> toggleSound() async {
    _sound = !_sound;
    SoundService.instance.setEnabled(_sound);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound', _sound);
    notifyListeners();
  }

  int get totalXp => _totalXp;
  int get level => _getLevel(_totalXp);
  int get xpInLevel => _getXpInCurrentLevel(_totalXp);
  int get nextLevelXp => level * 1000;
  int get zenPlayed => _zenPlayed;
  int get zenCompleted => _zenCompleted;
  int get zenTotalTime => _zenTotalTime;

  Future<void> handleZenGamePlayed() async {
    _zenPlayed++;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('zenPlayed', _zenPlayed);
  }

  Future<void> handleZenGameCompleted(int seconds) async {
    _zenPlayed++;
    _zenCompleted++;
    _zenTotalTime += seconds;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('zenPlayed', _zenPlayed);
    await prefs.setInt('zenCompleted', _zenCompleted);
    await prefs.setInt('zenTotalTime', _zenTotalTime);
  }

  int _getLevel(int xp) {
    int lvl = 1;
    int needed = 1000;
    int temp = xp;
    while (temp >= needed) {
      temp -= needed;
      lvl++;
      needed = lvl * 1000;
    }
    return lvl;
  }

  int _getXpInCurrentLevel(int xp) {
    int lvl = 1;
    int needed = 1000;
    int temp = xp;
    while (temp >= needed) {
      temp -= needed;
      lvl++;
      needed = lvl * 1000;
    }
    return temp;
  }

  String get rankName {
    final isTr = locale == 'tr';
    final lvl = level;
    if (lvl <= 5) return isTr ? 'Çırak I' : 'Novice I';
    if (lvl <= 10) return isTr ? 'Çırak II' : 'Novice II';
    if (lvl <= 15) return isTr ? 'Çırak III' : 'Novice III';
    if (lvl <= 20) return isTr ? 'Çırak IV' : 'Novice IV';
    if (lvl <= 25) return isTr ? 'Çırak V' : 'Novice V';
    if (lvl <= 35) return isTr ? 'Çözücü I' : 'Solver I';
    if (lvl <= 45) return isTr ? 'Çözücü II' : 'Solver II';
    if (lvl <= 55) return isTr ? 'Çözücü III' : 'Solver III';
    if (lvl <= 70) return isTr ? 'Takipçi' : 'Seeker';
    if (lvl <= 90) return isTr ? 'Analist' : 'Analyst';
    if (lvl <= 110) return isTr ? 'Stratejist' : 'Strategist';
    if (lvl <= 130) return isTr ? 'Koleksiyoncu' : 'Collector';
    if (lvl <= 150) return isTr ? 'Uzman I' : 'Expert I';
    if (lvl <= 175) return isTr ? 'Uzman II' : 'Expert II';
    if (lvl <= 200) return isTr ? 'Yarı Usta' : 'Adept';
    if (lvl <= 240) return isTr ? 'Usta' : 'Master';
    if (lvl <= 290) return isTr ? 'Büyük Usta' : 'Grandmaster';
    if (lvl <= 350) return isTr ? 'Şampiyon' : 'Champion';
    if (lvl <= 420) return isTr ? 'Efsane' : 'Legend';
    return isTr ? 'Sudoku Sensei' : 'Sudoku Sensei';
  }

  Future<bool> addXp(int amount) async {
    final oldLvl = level;
    _totalXp += amount;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('totalXp', _totalXp);

    return level > oldLvl;
  }

  IconData get rankIcon {
    final lvl = level;
    if (lvl <= 25) return Icons.school_rounded; // Novice
    if (lvl <= 55) return Icons.extension_rounded; // Solver
    if (lvl <= 70) return Icons.search_rounded; // Seeker
    if (lvl <= 90) return Icons.insights_rounded; // Analyst
    if (lvl <= 110) return Icons.explore_rounded; // Strategist
    if (lvl <= 130) return Icons.category_rounded; // Collector
    if (lvl <= 175) return Icons.psychology_rounded; // Expert
    if (lvl <= 200) return Icons.auto_awesome_rounded; // Adept
    if (lvl <= 240) return Icons.workspace_premium_rounded; // Master
    if (lvl <= 290) return Icons.emoji_events_rounded; // Grandmaster
    if (lvl <= 350) return Icons.flash_on_rounded; // Champion
    if (lvl <= 420) return Icons.diamond_rounded; // Legend
    return Icons.filter_tilt_shift_rounded; // Sensei
  }

  List<Color> get rankGradient {
    final lvl = level;
    if (lvl <= 25) return const [Color(0xFF7F8C8D), Color(0xFF95A5A6)]; // Bronze/Grey
    if (lvl <= 55) return const [Color(0xFF11998E), Color(0xFF38EF7D)]; // Green
    if (lvl <= 70) return const [Color(0xFF1CB5E0), Color(0xFF000046)]; // Teal
    if (lvl <= 90) return const [Color(0xFF00C6FF), Color(0xFF0072FF)]; // Blue
    if (lvl <= 110) return const [Color(0xFF4A00E0), Color(0xFF8E2DE2)]; // Indigo
    if (lvl <= 130) return const [Color(0xFFF857A6), Color(0xFFFF5858)]; // Magenta
    if (lvl <= 175) return const [Color(0xFFF39C12), Color(0xFFF1C40F)]; // Yellow
    if (lvl <= 200) return const [Color(0xFFEC008C), Color(0xFFFC6767)]; // Pink
    if (lvl <= 240) return const [Color(0xFF6C63FF), Color(0xFFFF6584)]; // Master Purple
    if (lvl <= 290) return const [Color(0xFFF1C40F), Color(0xFFE67E22)]; // Gold
    if (lvl <= 350) return const [Color(0xFFF12711), Color(0xFFF5AF19)]; // Fire Orange
    if (lvl <= 420) return const [Color(0xFF00F260), Color(0xFF0575E6)]; // Emerald Diamond
    return const [Color(0xFF8A2387), Color(0xFFE94057), Color(0xFFF27121)]; // Cosmic Sensei
  }

  @override
  void dispose() {
    _hintsTimer?.cancel();
    super.dispose();
  }
}
