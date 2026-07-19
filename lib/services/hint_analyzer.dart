import 'package:flutter/material.dart';
import '../models/sudoku_model.dart';

class HintResult {
  final int row;
  final int col;
  final int value;
  final String explanationTr;
  final String explanationEn;
  final List<Offset> highlightCells;

  HintResult({
    required this.row,
    required this.col,
    required this.value,
    required this.explanationTr,
    required this.explanationEn,
    this.highlightCells = const [],
  });
}

class HintAnalyzer {
  static HintResult analyze(
    List<List<SudokuCell>> board,
    List<List<int>> solution,
    int selectedRow,
    int selectedCol,
  ) {
    final correctValue = solution[selectedRow][selectedCol];

    // Kural 1: Satırda tek kalan boşluk
    int rowEmptyCount = 0;
    int lastEmptyCol = -1;
    for (int c = 0; c < 9; c++) {
      if (board[selectedRow][c].value == 0) {
        rowEmptyCount++;
        lastEmptyCol = c;
      }
    }
    if (rowEmptyCount == 1 && lastEmptyCol == selectedCol) {
      final List<Offset> highlights = List.generate(9, (c) => Offset(selectedRow.toDouble(), c.toDouble()));
      return HintResult(
        row: selectedRow,
        col: selectedCol,
        value: correctValue,
        explanationTr: 'Bu satırda 8 sayı zaten yerleşmiş. Geriye kalan tek boş hücreye mecburen $correctValue gelmeli.',
        explanationEn: '8 numbers are already placed in this row. The last remaining empty cell must be $correctValue.',
        highlightCells: highlights,
      );
    }

    // Kural 2: Sütunda tek kalan boşluk
    int colEmptyCount = 0;
    int lastEmptyRow = -1;
    for (int r = 0; r < 9; r++) {
      if (board[r][selectedCol].value == 0) {
        colEmptyCount++;
        lastEmptyRow = r;
      }
    }
    if (colEmptyCount == 1 && lastEmptyRow == selectedRow) {
      final List<Offset> highlights = List.generate(9, (r) => Offset(r.toDouble(), selectedCol.toDouble()));
      return HintResult(
        row: selectedRow,
        col: selectedCol,
        value: correctValue,
        explanationTr: 'Bu sütunda 8 sayı zaten yerleşmiş. Geriye kalan tek boş hücreye mecburen $correctValue gelmeli.',
        explanationEn: '8 numbers are already placed in this column. The last remaining empty cell must be $correctValue.',
        highlightCells: highlights,
      );
    }

    // Kural 3: 3x3 Blokta tek kalan boşluk
    int boxEmptyCount = 0;
    int lastBoxRow = -1;
    int lastBoxCol = -1;
    int startRow = (selectedRow ~/ 3) * 3;
    int startCol = (selectedCol ~/ 3) * 3;
    final List<Offset> boxHighlights = [];
    for (int r = startRow; r < startRow + 3; r++) {
      for (int c = startCol; c < startCol + 3; c++) {
        boxHighlights.add(Offset(r.toDouble(), c.toDouble()));
        if (board[r][c].value == 0) {
          boxEmptyCount++;
          lastBoxRow = r;
          lastBoxCol = c;
        }
      }
    }
    if (boxEmptyCount == 1 && lastBoxRow == selectedRow && lastBoxCol == selectedCol) {
      return HintResult(
        row: selectedRow,
        col: selectedCol,
        value: correctValue,
        explanationTr: 'Bu 3x3 kutuda 8 sayı zaten yerleşmiş. Geriye kalan tek boş hücreye mecburen $correctValue gelmeli.',
        explanationEn: '8 numbers are already placed in this 3x3 box. The last remaining empty cell must be $correctValue.',
        highlightCells: boxHighlights,
      );
    }

    // Kural 4: Tek Geçerli Aday (Naked Single)
    final validValues = <int>[];
    for (int val = 1; val <= 9; val++) {
      if (_isValid(board, selectedRow, selectedCol, val)) {
        validValues.add(val);
      }
    }
    if (validValues.length == 1 && validValues.first == correctValue) {
      final List<Offset> peers = [];
      for (int i = 0; i < 9; i++) {
        if (board[selectedRow][i].value != 0) peers.add(Offset(selectedRow.toDouble(), i.toDouble()));
        if (board[i][selectedCol].value != 0) peers.add(Offset(i.toDouble(), selectedCol.toDouble()));
      }
      for (int r = startRow; r < startRow + 3; r++) {
        for (int c = startCol; c < startCol + 3; c++) {
          if (board[r][c].value != 0) peers.add(Offset(r.toDouble(), c.toDouble()));
        }
      }
      return HintResult(
        row: selectedRow,
        col: selectedCol,
        value: correctValue,
        explanationTr: 'Bu hücre için satır, sütun ve blok çelişkileri elendiğinde, yazılabilecek tek geçerli sayı $correctValue kalıyor.',
        explanationEn: 'Eliminating all row, column, and box conflicts leaves $correctValue as the only possible value here.',
        highlightCells: peers,
      );
    }

    // Varsayılan/Geri Dönüş: Genel Çözüm
    return HintResult(
      row: selectedRow,
      col: selectedCol,
      value: correctValue,
      explanationTr: 'Izgara yapısı incelendiğinde bu hücreye yerleştirilmesi gereken doğru sayı $correctValue sayısıdır.',
      explanationEn: 'Scanning the grid layout dictates that the correct number for this cell is $correctValue.',
      highlightCells: [
        Offset(selectedRow.toDouble(), selectedCol.toDouble()),
      ],
    );
  }

  static bool _isValid(List<List<SudokuCell>> board, int row, int col, int num) {
    for (int i = 0; i < 9; i++) {
      if (board[row][i].value == num) return false;
      if (board[i][col].value == num) return false;
    }
    int startRow = (row ~/ 3) * 3;
    int startCol = (col ~/ 3) * 3;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[startRow + i][startCol + j].value == num) return false;
      }
    }
    return true;
  }
}
