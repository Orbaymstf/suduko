import 'dart:math';

enum Difficulty { easy, medium, hard, expert, custom }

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

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'isGiven': isGiven,
      'isSelected': isSelected,
      'hasError': hasError,
      'notes': notes.toList(),
    };
  }

  factory SudokuCell.fromJson(Map<String, dynamic> json) {
    return SudokuCell(
      value: json['value'] as int? ?? 0,
      isGiven: json['isGiven'] as bool? ?? false,
      isSelected: json['isSelected'] as bool? ?? false,
      hasError: json['hasError'] as bool? ?? false,
      notes: (json['notes'] as List<dynamic>?)?.map((e) => e as int).toSet() ?? {},
    );
  }
}

class SudokuGenerator {
  static final Random _random = Random();

  static List<List<int>> generateSolution({Random? customRandom}) {
    List<List<int>> grid = List.generate(9, (_) => List.filled(9, 0));
    _solveSudoku(grid, customRandom ?? _random);
    return grid;
  }

  static bool _solveSudoku(List<List<int>> grid, Random rand) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (grid[row][col] == 0) {
          List<int> numbers = List.generate(9, (i) => i + 1)..shuffle(rand);
          for (int num in numbers) {
            if (_isValid(grid, row, col, num)) {
              grid[row][col] = num;
              if (_solveSudoku(grid, rand)) return true;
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

  static List<List<int>> generatePuzzle(Difficulty difficulty, {Random? customRandom}) {
    final rand = customRandom ?? _random;
    List<List<int>> solution = generateSolution(customRandom: rand);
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
      case Difficulty.custom:
        cellsToRemove = 0;
        break;
    }

    List<int> positions = List.generate(81, (i) => i)..shuffle(rand);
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
    _solveSudoku(grid, _random);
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
  final bool isDailyChallenge;
  final bool isZenMode;
  final String? dailyChallengeDateStr;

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
    this.isDailyChallenge = false,
    this.isZenMode = false,
    this.dailyChallengeDateStr,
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
    bool? isDailyChallenge,
    bool? isZenMode,
    String? dailyChallengeDateStr,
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
      isDailyChallenge: isDailyChallenge ?? this.isDailyChallenge,
      isZenMode: isZenMode ?? this.isZenMode,
      dailyChallengeDateStr: dailyChallengeDateStr ?? this.dailyChallengeDateStr,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'board': board.map((row) => row.map((cell) => cell.toJson()).toList()).toList(),
      'solution': solution,
      'difficulty': difficulty.name,
      'elapsedSeconds': elapsedSeconds,
      'mistakeCount': mistakeCount,
      'isNoteMode': isNoteMode,
      'selectedRow': selectedRow,
      'selectedCol': selectedCol,
      'isCompleted': isCompleted,
      'numberCounts': numberCounts.map((key, val) => MapEntry(key.toString(), val)),
      'isDailyChallenge': isDailyChallenge,
      'isZenMode': isZenMode,
      'dailyChallengeDateStr': dailyChallengeDateStr,
    };
  }

  factory GameState.fromJson(Map<String, dynamic> json) {
    final boardList = (json['board'] as List<dynamic>)
        .map((row) => (row as List<dynamic>)
            .map((cell) => SudokuCell.fromJson(cell as Map<String, dynamic>))
            .toList())
        .toList();
    
    final solutionList = (json['solution'] as List<dynamic>)
        .map((row) => (row as List<dynamic>).map((val) => val as int).toList())
        .toList();
    
    final diff = Difficulty.values.firstWhere(
      (e) => e.name == json['difficulty'],
      orElse: () => Difficulty.easy,
    );
    
    final countsMap = (json['numberCounts'] as Map<String, dynamic>?)?.map(
          (key, val) => MapEntry(int.parse(key), val as int),
        ) ?? {};
    final isDaily = json['isDailyChallenge'] as bool? ?? false;
    final isZen = json['isZenMode'] as bool? ?? false;
    final dailyDateStr = json['dailyChallengeDateStr'] as String?;

    return GameState(
      board: boardList,
      solution: solutionList,
      difficulty: diff,
      elapsedSeconds: json['elapsedSeconds'] as int? ?? 0,
      mistakeCount: json['mistakeCount'] as int? ?? 0,
      isNoteMode: json['isNoteMode'] as bool? ?? false,
      selectedRow: json['selectedRow'] as int?,
      selectedCol: json['selectedCol'] as int?,
      isCompleted: json['isCompleted'] as bool? ?? false,
      numberCounts: countsMap,
      isDailyChallenge: isDaily,
      isZenMode: isZen,
      dailyChallengeDateStr: dailyDateStr,
    );
  }
}
