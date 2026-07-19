class SudokuSolverEngine {
  /// Verilen 9x9 Sudoku matrisini backtracking algoritmasıyla çözer.
  /// Eğer çözülemiyorsa veya çelişkili girdi varsa null döner.
  static List<List<int>>? solve(List<List<int>> grid) {
    // Derin kopyalama (deep copy) yapıyoruz
    final List<List<int>> board = List.generate(9, (r) => List.from(grid[r]));

    // Girdide kural ihlali var mı? (Örn: satırda iki adet aynı sayı)
    if (!validateInput(board)) {
      return null;
    }

    if (_backtrack(board)) {
      return board;
    }
    return null;
  }

  /// Girdi tahtasında çelişen sayılar olup olmadığını kontrol eder.
  static bool validateInput(List<List<int>> board) {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        final val = board[r][c];
        if (val < 0 || val > 9) return false;
        if (val != 0) {
          // Sayıyı geçici olarak sıfırlayıp kurallara uyup uymadığına bakıyoruz
          board[r][c] = 0;
          final valid = _isValid(board, r, c, val);
          board[r][c] = val;
          if (!valid) return false;
        }
      }
    }
    return true;
  }

  static bool _backtrack(List<List<int>> board) {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (board[r][c] == 0) {
          for (int val = 1; val <= 9; val++) {
            if (_isValid(board, r, c, val)) {
              board[r][c] = val;
              if (_backtrack(board)) return true;
              board[r][c] = 0;
            }
          }
          return false; // Çözüm bulunamadı, geri iz sür (backtrack)
        }
      }
    }
    return true; // Tüm hücreler başarıyla doldu
  }

  static bool _isValid(List<List<int>> board, int row, int col, int val) {
    for (int i = 0; i < 9; i++) {
      if (board[row][i] == val) return false;
      if (board[i][col] == val) return false;
    }
    int startRow = (row ~/ 3) * 3;
    int startCol = (col ~/ 3) * 3;
    for (int r = startRow; r < startRow + 3; r++) {
      for (int c = startCol; c < startCol + 3; c++) {
        if (board[r][c] == val) return false;
      }
    }
    return true;
  }
}
