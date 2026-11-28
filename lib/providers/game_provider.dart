import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sudoku_model.dart';
import '../services/sound_service.dart';
import '../services/hint_analyzer.dart';
import 'settings_provider.dart';

class GameProvider extends ChangeNotifier {
  SettingsProvider? settingsProvider;
  GameState? _gameState;
  int _xpGainedThisGame = 0;
  bool _leveledUpThisGame = false;

  int get xpGainedThisGame => _xpGainedThisGame;
  bool get leveledUpThisGame => _leveledUpThisGame;
  Timer? _timer;
  List<GameState> _history = [];
  final int _maxMistakes = 3;
  bool _hasShownEndDialog = false;

  bool _hasSavedGame = false;
  bool get hasSavedGame => _hasSavedGame;

  List<String> _newlyUnlockedAchievements = [];
  List<String> get newlyUnlockedAchievements => _newlyUnlockedAchievements;

  void clearNewlyUnlockedAchievements() {
    _newlyUnlockedAchievements = [];
  }

  HintResult? _activeHint;
  HintResult? get activeHint => _activeHint;

  void clearActiveHint() {
    if (_activeHint != null) {
      _activeHint = null;
      notifyListeners();
    }
  }

  GameProvider() {
    _loadSavedGameOnStart();
  }

  Future<void> _loadSavedGameOnStart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString('saved_game');
      if (jsonStr != null) {
        final Map<String, dynamic> jsonMap = json.decode(jsonStr);
        _gameState = GameState.fromJson(jsonMap);
        _hasSavedGame = true;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveGameToPrefs() async {
    if (_gameState == null || _gameState!.isCompleted || isGameOver) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = json.encode(_gameState!.toJson());
      await prefs.setString('saved_game', jsonStr);
      _hasSavedGame = true;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _clearSavedGame() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('saved_game');
      _hasSavedGame = false;
      notifyListeners();
    } catch (_) {}
  }

  void resumeGame() {
    if (_gameState == null) return;
    _startTimer();
    notifyListeners();
  }

  void pauseGame() {
    _timer?.cancel();
    _timer = null;
    if (_gameState != null && !_gameState!.isCompleted && !isGameOver) {
      _saveGameToPrefs();
    }
  }

  GameState? get gameState => _gameState;
  bool get hasGame => _gameState != null;
  bool get isGameOver =>
      _gameState != null && !_gameState!.isZenMode && _gameState!.mistakeCount >= _maxMistakes;
  bool get hasShownEndDialog => _hasShownEndDialog;

  void setHasShownEndDialog(bool v) {
    _hasShownEndDialog = v;
  }

  /// Ödüllü reklam izlendikten sonra +1 can vererek oyuna devam ettirir.
  void reviveGame() {
    if (_gameState == null || _gameState!.isCompleted) return;
    final currentMistakes = _gameState!.mistakeCount;
    if (currentMistakes <= 0) return;
    _gameState = _gameState!.copyWith(mistakeCount: currentMistakes - 1);
    _hasShownEndDialog = false;
    _startTimer();
    _saveGameToPrefs();
    notifyListeners();
  }

  void startNewGame(Difficulty difficulty, {bool isZenMode = false}) {
    _timer?.cancel();
    _history = [];
    _hasShownEndDialog = false;
    _xpGainedThisGame = 0;
    _leveledUpThisGame = false;

    final puzzle = SudokuGenerator.generatePuzzle(difficulty);
    final solution = SudokuGenerator.getSolution(puzzle);

    final board = List.generate(9, (row) {
      return List.generate(9, (col) {
        final val = puzzle[row][col];
        return SudokuCell(value: val, isGiven: val != 0);
      });
    });

    final counts = <int, int>{};
    for (int n = 1; n <= 9; n++) {
      counts[n] = board
          .expand((row) => row)
          .where((c) => c.value == n)
          .length;
    }

    _gameState = GameState(
      board: board,
      solution: solution,
      difficulty: difficulty,
      elapsedSeconds: 0,
      mistakeCount: 0,
      isNoteMode: false,
      isCompleted: false,
      numberCounts: counts,
      isZenMode: isZenMode,
    );

    _startTimer();
    notifyListeners();
    if (isZenMode) {
      settingsProvider?.handleZenGamePlayed();
    } else {
      settingsProvider?.incrementPlayed(difficulty);
    }
    _saveGameToPrefs();
  }

  void startCustomGame(List<List<int>> initialBoard, List<List<int>> solvedSolution) {
    _timer?.cancel();
    _history = [];
    _hasShownEndDialog = false;
    _xpGainedThisGame = 0;
    _leveledUpThisGame = false;

    final board = List.generate(9, (row) {
      return List.generate(9, (col) {
        final val = initialBoard[row][col];
        return SudokuCell(value: val, isGiven: val != 0);
      });
    });

    final counts = <int, int>{};
    for (int n = 1; n <= 9; n++) {
      counts[n] = board
          .expand((row) => row)
          .where((c) => c.value == n)
          .length;
    }

    _gameState = GameState(
      board: board,
      solution: solvedSolution,
      difficulty: Difficulty.custom,
      elapsedSeconds: 0,
      mistakeCount: 0,
      isNoteMode: false,
      isCompleted: false,
      numberCounts: counts,
    );

    _startTimer();
    notifyListeners();
    _saveGameToPrefs();
  }

  void startDailyGame({DateTime? date}) {
    _timer?.cancel();
    _history = [];
    _hasShownEndDialog = false;
    _xpGainedThisGame = 0;
    _leveledUpThisGame = false;

    final targetDate = date ?? DateTime.now();
    final seed = targetDate.year * 10000 + targetDate.month * 100 + targetDate.day;
    final rand = Random(seed);

    final puzzle = SudokuGenerator.generatePuzzle(Difficulty.medium, customRandom: rand);
    final solution = SudokuGenerator.getSolution(puzzle);

    final board = List.generate(9, (row) {
      return List.generate(9, (col) {
        final val = puzzle[row][col];
        return SudokuCell(value: val, isGiven: val != 0);
      });
    });

    final counts = <int, int>{};
    for (int n = 1; n <= 9; n++) {
      counts[n] = board
          .expand((row) => row)
          .where((c) => c.value == n)
          .length;
    }

    final dateStr = targetDate.toIso8601String().split('T')[0];

    _gameState = GameState(
      board: board,
      solution: solution,
      difficulty: Difficulty.medium,
      elapsedSeconds: 0,
      mistakeCount: 0,
      isNoteMode: false,
      isCompleted: false,
      numberCounts: counts,
      isDailyChallenge: true,
      dailyChallengeDateStr: dateStr,
    );

    _startTimer();
    notifyListeners();
    _saveGameToPrefs();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_gameState != null && !_gameState!.isCompleted && !isGameOver) {
        _gameState = _gameState!.copyWith(
          elapsedSeconds: _gameState!.elapsedSeconds + 1,
        );
        notifyListeners();
      }
    });
  }

  void selectCell(int row, int col) {
    if (_gameState == null) return;
    _activeHint = null;
    _updateBoard((board) {
      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          board[r][c].isSelected = (r == row && c == col);
        }
      }
    });
    _gameState = _gameState!.copyWith(selectedRow: row, selectedCol: col);
    notifyListeners();
  }

  void inputNumber(int number) {
    if (_gameState == null) return;
    _activeHint = null;
    final row = _gameState!.selectedRow;
    final col = _gameState!.selectedCol;
    if (row == null || col == null) return;

    final cell = _gameState!.board[row][col];
    if (cell.isGiven) return;
    if (_gameState!.isCompleted || isGameOver) return;

    _saveHistory();

    if (_gameState!.isNoteMode && number != 0) {
      // Not modu: tonu çal
      SoundService.instance.play(SoundType.tap);
      _updateBoard((board) {
        final c = board[row][col];
        if (c.notes.contains(number)) {
          c.notes.remove(number);
        } else {
          c.notes.add(number);
        }
        c.value = 0;
      });
    } else {
      if (number == 0) {
        // Silme
        SoundService.instance.play(SoundType.erase);
      } else {
        final isCorrect = _gameState!.solution[row][col] == number;
        if (isCorrect) {
          SoundService.instance.play(SoundType.tap);
        } else {
          SoundService.instance.play(SoundType.mistake);
        }
      }

      final isCorrect =
          number == 0 || _gameState!.solution[row][col] == number;
      int mistakes = _gameState!.mistakeCount;
      if (number != 0 && !isCorrect) {
        mistakes++;
      }

      _updateBoard((board) {
        board[row][col].value = number;
        board[row][col].notes.clear();
      });

      final counts = _recalculateCounts();
      _gameState = _gameState!.copyWith(
        mistakeCount: mistakes,
        numberCounts: counts,
      );

      // Oyun bitti mi?
      if (mistakes >= _maxMistakes) {
        _timer?.cancel();
        SoundService.instance.play(SoundType.gameOver);
        settingsProvider?.handleGameFailed();
        _clearSavedGame();
      } else {
        _checkCompletion();
      }
    }

    notifyListeners();
    if (_gameState != null && !_gameState!.isCompleted && !isGameOver) {
      _saveGameToPrefs();
    }
  }

  void toggleNoteMode() {
    if (_gameState == null) return;
    _gameState = _gameState!.copyWith(isNoteMode: !_gameState!.isNoteMode);
    notifyListeners();
  }

  void eraseCell() {
    inputNumber(0);
  }

  void useHint() {
    if (_gameState == null) return;
    final row = _gameState!.selectedRow;
    final col = _gameState!.selectedCol;
    if (row == null || col == null) return;

    final cell = _gameState!.board[row][col];
    if (cell.isGiven) return;

    // Zaten doğru değer girilmişse ipucunu harcama
    final correctValue = _gameState!.solution[row][col];
    if (cell.value == correctValue) return;

    if (settingsProvider == null || !settingsProvider!.consumeHint()) return;

    SoundService.instance.play(SoundType.hint);

    // Akıllı İpucunu Analiz Et ve Sakla
    _activeHint = HintAnalyzer.analyze(_gameState!.board, _gameState!.solution, row, col);
    notifyListeners();
  }

  void applyActiveHint() {
    if (_gameState == null || _activeHint == null) return;

    final row = _activeHint!.row;
    final col = _activeHint!.col;
    final value = _activeHint!.value;

    _saveHistory();

    _updateBoard((board) {
      board[row][col].value = value;
      board[row][col].hasError = false;
      board[row][col].notes.clear();
      board[row][col].isGiven = true;
    });

    _activeHint = null;
    final counts = _recalculateCounts();
    _gameState = _gameState!.copyWith(numberCounts: counts);
    _checkCompletion();
    notifyListeners();

    if (_gameState != null && !_gameState!.isCompleted) {
      _saveGameToPrefs();
    }
  }

  void undo() {
    if (_history.isEmpty) return;
    _gameState = _history.removeLast();
    notifyListeners();
    _saveGameToPrefs();
  }

  void _saveHistory() {
    if (_gameState == null) return;
    final boardCopy = List.generate(9, (r) {
      return List.generate(9, (c) {
        return _gameState!.board[r][c].copyWith();
      });
    });
    _history.add(_gameState!.copyWith(board: boardCopy));
    if (_history.length > 30) _history.removeAt(0);
  }

  void _updateBoard(Function(List<List<SudokuCell>>) updater) {
    if (_gameState == null) return;
    updater(_gameState!.board);
  }

  Map<int, int> _recalculateCounts() {
    final counts = <int, int>{};
    for (int n = 1; n <= 9; n++) {
      int count = 0;
      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          final cell = _gameState!.board[r][c];
          if (cell.value == n && cell.value == _gameState!.solution[r][c]) {
            count++;
          }
        }
      }
      counts[n] = count;
    }
    return counts;
  }

  void _checkCompletion() {
    if (_gameState == null) return;
    bool complete = true;
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (_gameState!.board[r][c].value != _gameState!.solution[r][c]) {
          complete = false;
          break;
        }
      }
      if (!complete) break;
    }
    if (complete) {
      _timer?.cancel();
      _gameState = _gameState!.copyWith(isCompleted: true);
      SoundService.instance.play(SoundType.complete);
      
      final currentDifficulty = _gameState!.difficulty;
      final elapsed = _gameState!.elapsedSeconds;
      final mistakes = _gameState!.mistakeCount;

      if (_gameState!.isZenMode) {
        settingsProvider?.handleZenGameCompleted(elapsed);
      } else {
        // İstatistikleri artır
        settingsProvider?.handleGameCompleted(
          difficulty: currentDifficulty,
          seconds: elapsed,
          mistakes: mistakes,
        );
      }

      if (_gameState!.isDailyChallenge && _gameState!.dailyChallengeDateStr != null) {
        settingsProvider?.saveDailyCompleted(_gameState!.dailyChallengeDateStr!);
      }

      // XP Hesaplama ve Ekleme
      int xpGained = 0;
      switch (currentDifficulty) {
        case Difficulty.easy: xpGained = 100; break;
        case Difficulty.medium: xpGained = 200; break;
        case Difficulty.hard: xpGained = 350; break;
        case Difficulty.expert: xpGained = 500; break;
        case Difficulty.custom: xpGained = 150; break;
      }

      if (elapsed < 600) {
        xpGained += ((600 - elapsed) ~/ 3).clamp(0, 150);
      }

      if (mistakes == 0) {
        xpGained += 100;
      } else if (mistakes == 1) {
        xpGained += 50;
      }

      if (_gameState!.isDailyChallenge) {
        xpGained += 150;
      }

      // Zen modu XP cezası (%30 indirim)
      if (_gameState!.isZenMode) {
        xpGained = (xpGained * 0.7).toInt();
      }

      _xpGainedThisGame = xpGained;
      _leveledUpThisGame = false;

      settingsProvider?.addXp(xpGained).then((leveledUp) {
        if (leveledUp) {
          _leveledUpThisGame = true;
          notifyListeners();
        }
      });

      _checkAchievements(currentDifficulty, elapsed, mistakes);
      _clearSavedGame();
    }
  }

  String get formattedTime {
    if (_gameState == null) return '00:00';
    final seconds = _gameState!.elapsedSeconds;
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _checkAchievements(Difficulty difficulty, int elapsedSeconds, int mistakeCount) async {
    if (settingsProvider == null) return;
    _newlyUnlockedAchievements = [];

    // 1. Zaman Bükücü (3 dakika = 180 saniye)
    if (elapsedSeconds < 180) {
      final unlocked = await settingsProvider!.unlockAchievement('time_bender');
      if (unlocked) _newlyUnlockedAchievements.add('time_bender');
    }

    // 2. Kusursuz Akıl
    if (mistakeCount == 0) {
      final unlocked = await settingsProvider!.unlockAchievement('perfect_mind');
      if (unlocked) _newlyUnlockedAchievements.add('perfect_mind');
    }

    // 3. Sudoku Ustası
    if (difficulty == Difficulty.expert) {
      final unlocked = await settingsProvider!.unlockAchievement('sudoku_master');
      if (unlocked) _newlyUnlockedAchievements.add('sudoku_master');
    }

    // 4. Seri Rekortmeni
    if (settingsProvider!.currentStreak >= 5) {
      final unlocked = await settingsProvider!.unlockAchievement('streak_champ');
      if (unlocked) _newlyUnlockedAchievements.add('streak_champ');
    }

    if (_newlyUnlockedAchievements.isNotEmpty) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
