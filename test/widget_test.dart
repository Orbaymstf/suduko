import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_game/main.dart';
import 'package:sudoku_game/providers/game_provider.dart';
import 'package:sudoku_game/models/sudoku_model.dart';

void main() {
  // ── Uygulama Smoke Testi ─────────────────────────────────────
  testWidgets('Sudoku uygulaması başlatılabilir', (WidgetTester tester) async {
    await tester.pumpWidget(const SudokuApp());
    await tester.pump();

    // Ana ekranda "SUDOKU" başlığı görünmeli
    expect(find.text('SUDOKU'), findsOneWidget);
  });

  // ── GameProvider Testleri ─────────────────────────────────────
  group('GameProvider', () {
    late GameProvider provider;

    setUp(() {
      provider = GameProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('Başlangıçta oyun yok', () {
      expect(provider.gameState, isNull);
      expect(provider.hasGame, isFalse);
    });

    test('Yeni oyun başlatınca durum oluşur', () {
      provider.startNewGame(Difficulty.easy);

      expect(provider.gameState, isNotNull);
      expect(provider.hasGame, isTrue);
      expect(provider.isGameOver, isFalse);
      expect(provider.gameState!.isCompleted, isFalse);
      expect(provider.gameState!.mistakeCount, equals(0));
    });

    test('Tahta 81 hücre içermeli', () {
      provider.startNewGame(Difficulty.easy);
      final board = provider.gameState!.board;

      int total = 0;
      for (final row in board) {
        total += row.length;
      }
      expect(total, equals(81));
    });

    test('Verilen hücreler değiştirilemez', () {
      provider.startNewGame(Difficulty.easy);
      final state = provider.gameState!;

      // İlk verilen hücreyi bul
      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          if (state.board[r][c].isGiven) {
            provider.selectCell(r, c);
            final originalValue = state.board[r][c].value;
            provider.inputNumber(5);
            // Değer değişmemiş olmalı
            expect(provider.gameState!.board[r][c].value, equals(originalValue));
            return;
          }
        }
      }
    });

    test('Süre formatı doğru', () {
      provider.startNewGame(Difficulty.easy);
      // Timer başlamadan format "00:00" olmalı
      expect(provider.formattedTime, matches(RegExp(r'^\d{2}:\d{2}$')));
    });

    test('Not modu toggle çalışır', () {
      provider.startNewGame(Difficulty.easy);
      expect(provider.gameState!.isNoteMode, isFalse);

      provider.toggleNoteMode();
      expect(provider.gameState!.isNoteMode, isTrue);

      provider.toggleNoteMode();
      expect(provider.gameState!.isNoteMode, isFalse);
    });
  });

  // ── SudokuGenerator Testleri ──────────────────────────────────
  group('SudokuGenerator', () {
    test('Çözüm geçerli sudoku kurallarına uyar', () {
      final solution = SudokuGenerator.generateSolution();
      expect(solution.length, equals(9));

      // Her satır 1-9 içermeli
      for (final row in solution) {
        final sorted = List<int>.from(row)..sort();
        expect(sorted, equals([1, 2, 3, 4, 5, 6, 7, 8, 9]));
      }

      // Her sütun 1-9 içermeli
      for (int col = 0; col < 9; col++) {
        final colVals = List.generate(9, (r) => solution[r][col])..sort();
        expect(colVals, equals([1, 2, 3, 4, 5, 6, 7, 8, 9]));
      }
    });

    test('Bulmaca en az 17 boş hücre içerir', () {
      final puzzle = SudokuGenerator.generatePuzzle(Difficulty.easy);
      int empty = 0;
      for (final row in puzzle) {
        empty += row.where((v) => v == 0).length;
      }
      expect(empty, greaterThanOrEqualTo(17));
    });
  });
}
