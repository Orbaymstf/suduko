import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/sudoku_model.dart';
import '../services/sound_service.dart';
import 'settings_provider.dart';

class GameProvider extends ChangeNotifier {
  SettingsProvider? settingsProvider;
  GameState? _gameState;
  Timer? _timer;
  List<GameState> _history = [];
  final int _maxMistakes = 3;
  bool _hasShownEndDialog = false;

  GameState? get gameState => _gameState;
  bool get hasGame => _gameState != null;
  bool get isGameOver =>
      _gameState != null && _gameState!.mistakeCount >= _maxMistakes;
  bool get hasShownEndDialog => _hasShownEndDialog;

  void setHasShownEndDialog(bool v) {
    _hasShownEndDialog = v;
  }

  void startNewGame(Difficulty difficulty) {
    _timer?.cancel();
    _history = [];
    _hasShownEndDialog = false;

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
    );

    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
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
      } else {
        _checkCompletion();
      }
    }

    notifyListeners();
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
    _saveHistory();

    _updateBoard((board) {
      board[row][col].value = correctValue;
      board[row][col].hasError = false;
      board[row][col].notes.clear();
      board[row][col].isGiven = true;
    });

    final counts = _recalculateCounts();
    _gameState = _gameState!.copyWith(numberCounts: counts);
    _checkCompletion();
    notifyListeners();
  }

  void undo() {
    if (_history.isEmpty) return;
    _gameState = _history.removeLast();
    notifyListeners();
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
      
      // İstatistikleri artır
      settingsProvider?.incrementPlayed(_gameState!.difficulty);
      settingsProvider?.incrementCompleted(_gameState!.difficulty);
    }
  }

  String get formattedTime {
    if (_gameState == null) return '00:00';
    final seconds = _gameState!.elapsedSeconds;
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
