import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';
import '../models/sudoku_model.dart';
import '../services/sound_service.dart';
import '../theme/app_color_scheme.dart';

class SettingsProvider extends ChangeNotifier {
  bool _isDark  = true;
  String _locale = 'tr';
  bool _sound   = true;

  final Map<String, int> _played = {'easy': 0, 'medium': 0, 'hard': 0, 'expert': 0};
  final Map<String, int> _completed = {'easy': 0, 'medium': 0, 'hard': 0, 'expert': 0};

  bool   get isDark   => _isDark;
  String get locale   => _locale;
  bool   get sound    => _sound;

  AppColorScheme get colors  => AppColorScheme(isDark: _isDark);
  AppStrings     get strings => AppStrings(_locale);

  SettingsProvider() {
    _load();
  }

  String _key(Difficulty d) {
    switch (d) {
      case Difficulty.easy: return 'easy';
      case Difficulty.medium: return 'medium';
      case Difficulty.hard: return 'hard';
      case Difficulty.expert: return 'expert';
    }
  }

  int getPlayedCount(Difficulty d) => _played[_key(d)] ?? 0;
  int getCompletedCount(Difficulty d) => _completed[_key(d)] ?? 0;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark  = prefs.getBool('isDark')   ?? true;
    _locale  = prefs.getString('locale') ?? 'tr';
    _sound   = prefs.getBool('sound')    ?? true;
    SoundService.instance.setEnabled(_sound);

    for (final diff in ['easy', 'medium', 'hard', 'expert']) {
      _played[diff] = prefs.getInt('played_$diff') ?? 0;
      _completed[diff] = prefs.getInt('completed_$diff') ?? 0;
    }

    notifyListeners();
  }

  Future<void> incrementPlayed(Difficulty d) async {
    final diffKey = _key(d);
    _played[diffKey] = (_played[diffKey] ?? 0) + 1;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('played_$diffKey', _played[diffKey]!);
  }

  Future<void> incrementCompleted(Difficulty d) async {
    final diffKey = _key(d);
    _completed[diffKey] = (_completed[diffKey] ?? 0) + 1;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('completed_$diffKey', _completed[diffKey]!);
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
}
