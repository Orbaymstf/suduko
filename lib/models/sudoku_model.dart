import 'dart:math';

enum Difficulty { easy, medium, hard, expert }

class SudokuCell {
  int value;
  bool isGiven;
  bool isSelected;
  bool hasError;
  Set<int> notes;

  SudokuCell({
    this.value = 0,
    this.isGiven = false,
    this.isSelected = false,
    this.hasError = false,
    Set<int>? notes,
  }) : notes = notes ?? {};

  SudokuCell copyWith({
    int? value,
    bool? isGiven,
    bool? isSelected,
    bool? hasError,
    Set<int>? notes,
  }) {
    return SudokuCell(
      value: value ?? this.value,
      isGiven: isGiven ?? this.isGiven,
      isSelected: isSelected ?? this.isSelected,
      hasError: hasError ?? this.hasError,
      notes: notes ?? Set.from(this.notes),
    );
  }
}

class SudokuGenerator {
  static final Random _random = Random();

  static List<List<int>> generateSolution() {
    List<List<int>> grid = List.generate(9, (_) => List.filled(9, 0));
    _solveSudoku(grid);
    return grid;
  }

  static bool _solveSudoku(List<List<int>> grid) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (grid[row][col] == 0) {
          List<int> numbers = List.generate(9, (i) => i + 1)..shuffle(_random);
          for (int num in numbers) {
            if (_isValid(grid, row, col, num)) {
              grid[row][col] = num;
              if (_solveSudoku(grid)) return true;
              grid[row][col] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  static bool _isValid(List<List<int>> grid, int row, int col, int num) {
    for (int i = 0; i < 9; i++) {
      if (grid[row][i] == num) return false;
      if (grid[i][col] == num) return false;
    }
    int startRow = (row ~/ 3) * 3;
    int startCol = (col ~/ 3) * 3;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (grid[startRow + i][startCol + j] == num) return false;
      }
    }
    return true;
  }

  static int _countSolutions(List<List<int>> grid, int limit) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (grid[row][col] == 0) {
          int count = 0;
          for (int num = 1; num <= 9; num++) {
            if (_isValid(grid, row, col, num)) {
              grid[row][col] = num;
              count += _countSolutions(grid, limit - count);
              grid[row][col] = 0;
              if (count >= limit) return count;
            }
          }
          return count;
        }
      }
    }
    return 1;
  }

  static List<List<int>> generatePuzzle(Difficulty difficulty) {
    List<List<int>> solution = generateSolution();
    List<List<int>> puzzle = solution.map((row) => List<int>.from(row)).toList();

    int cellsToRemove;
    switch (difficulty) {
      case Difficulty.easy:
        cellsToRemove = 36;
        break;
      case Difficulty.medium:
        cellsToRemove = 46;
        break;
      case Difficulty.hard:
        cellsToRemove = 52;
        break;
      case Difficulty.expert:
        cellsToRemove = 57;
        break;
    }

    List<int> positions = List.generate(81, (i) => i)..shuffle(_random);
    int removed = 0;
    for (int pos in positions) {
      if (removed >= cellsToRemove) break;
      int row = pos ~/ 9;
      int col = pos % 9;
      int backup = puzzle[row][col];
      puzzle[row][col] = 0;

      List<List<int>> testGrid =
          puzzle.map((r) => List<int>.from(r)).toList();
      if (_countSolutions(testGrid, 2) == 1) {
        removed++;
      } else {
        puzzle[row][col] = backup;
      }
    }

    return puzzle;
  }

  static List<List<int>> getSolution(List<List<int>> puzzle) {
    List<List<int>> grid = puzzle.map((r) => List<int>.from(r)).toList();
    _solveSudoku(grid);
    return grid;
  }
}

class GameState {
  final List<List<SudokuCell>> board;
  final List<List<int>> solution;
  final Difficulty difficulty;
  final int elapsedSeconds;
  final int mistakeCount;
  final bool isNoteMode;
  final int? selectedRow;
  final int? selectedCol;
  final bool isCompleted;
  final Map<int, int> numberCounts;

  const GameState({
    required this.board,
    required this.solution,
    required this.difficulty,
    required this.elapsedSeconds,
    required this.mistakeCount,
    required this.isNoteMode,
    this.selectedRow,
    this.selectedCol,
    required this.isCompleted,
    required this.numberCounts,
  });

  GameState copyWith({
    List<List<SudokuCell>>? board,
    List<List<int>>? solution,
    Difficulty? difficulty,
    int? elapsedSeconds,
    int? mistakeCount,
    bool? isNoteMode,
    int? selectedRow,
    int? selectedCol,
    bool? isCompleted,
    Map<int, int>? numberCounts,
    bool clearSelection = false,
  }) {
    return GameState(
      board: board ?? this.board,
      solution: solution ?? this.solution,
      difficulty: difficulty ?? this.difficulty,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      mistakeCount: mistakeCount ?? this.mistakeCount,
      isNoteMode: isNoteMode ?? this.isNoteMode,
      selectedRow: clearSelection ? null : (selectedRow ?? this.selectedRow),
      selectedCol: clearSelection ? null : (selectedCol ?? this.selectedCol),
      isCompleted: isCompleted ?? this.isCompleted,
      numberCounts: numberCounts ?? this.numberCounts,
    );
  }
}
