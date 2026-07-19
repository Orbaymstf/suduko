import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../models/sudoku_model.dart';
import '../theme/app_color_scheme.dart';

class SudokuBoard extends StatelessWidget {
  const SudokuBoard({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final c = settings.colors;

    return Consumer<GameProvider>(
      builder: (context, provider, _) {
        final state = provider.gameState;
        if (state == null) return const SizedBox.shrink();

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: c.boardOuterBorder,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: c.boardGlow,
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CustomPaint(
              foregroundPainter: _BoxBorderPainter(color: c.boardBoxBorder),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 9,
                ),
                itemCount: 81,
                itemBuilder: (context, index) {
                  final row = index ~/ 9;
                  final col = index % 9;
                  final cell = state.board[row][col];
                  return _SudokuCell(
                    row: row,
                    col: col,
                    cell: cell,
                    state: state,
                    onTap: () => provider.selectCell(row, col),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 3×3 kutu sınırlarını üst katmanda çizer
class _BoxBorderPainter extends CustomPainter {
  final Color color;
  _BoxBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    final cellW = size.width / 9;
    final cellH = size.height / 9;

    // Dikey çizgiler: col 3 ve col 6
    for (final col in [3, 6]) {
      final x = col * cellW;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Yatay çizgiler: row 3 ve row 6
    for (final row in [3, 6]) {
      final y = row * cellH;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BoxBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _SudokuCell extends StatelessWidget {
  final int row;
  final int col;
  final SudokuCell cell;
  final GameState state;
  final VoidCallback onTap;

  const _SudokuCell({
    required this.row,
    required this.col,
    required this.cell,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final c = settings.colors;

    final selRow = state.selectedRow;
    final selCol = state.selectedCol;

    final isSelected = selRow == row && selCol == col;
    final isSameRow = selRow == row;
    final isSameCol = selCol == col;
    final isSameBox = selRow != null &&
        selCol != null &&
        (row ~/ 3 == selRow ~/ 3) &&
        (col ~/ 3 == selCol ~/ 3);
    final selValue = (selRow != null && selCol != null)
        ? state.board[selRow][selCol].value
        : 0;
    final isSameNumber = state.difficulty != Difficulty.expert &&
        selValue != 0 &&
        cell.value == selValue &&
        !isSelected;

    final provider = context.watch<GameProvider>();
    final activeHint = provider.activeHint;
    final isTargetHintCell = activeHint != null && activeHint.row == row && activeHint.col == col;
    final isHintHighlight = activeHint != null &&
        activeHint.highlightCells.contains(Offset(row.toDouble(), col.toDouble())) &&
        !isTargetHintCell;

    // ── Arka plan rengi ──────────────────────────────────────────
    Color bg;
    if (isSelected) {
      bg = c.cellSelected;
    } else if (isTargetHintCell) {
      bg = c.primaryColor.withValues(alpha: 0.3);
    } else if (isHintHighlight) {
      bg = c.primaryColor.withValues(alpha: 0.15);
    } else if (isSameNumber) {
      bg = c.cellSameNumber;
    } else if (isSameRow || isSameCol || isSameBox) {
      bg = c.cellHighlight;
    } else {
      bg = Colors.transparent;
    }

    // ── Hücre çizgisi (ince) ─────────────────────────────────────
    final thinLine = BorderSide(
      color: c.boardCellBorder,
      width: 0.5,
    );

    final border = isTargetHintCell
        ? Border.all(color: c.primaryColor, width: 2)
        : Border(
            right: thinLine,
            bottom: thinLine,
          );

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: bg,
          border: border,
        ),
        child: cell.value != 0
            ? _buildValue(c)
            : cell.notes.isNotEmpty
                ? _buildNotes(c)
                : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildValue(AppColorScheme c) {
    final Color color = cell.isGiven ? c.givenNumber : c.userNumber;
    final FontWeight weight = cell.isGiven ? FontWeight.w700 : FontWeight.w500;

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '${cell.value}',
          style: TextStyle(
            color: color,
            fontWeight: weight,
            fontSize: 19,
            height: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildNotes(AppColorScheme c) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(1.5),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 0,
        crossAxisSpacing: 0,
      ),
      itemCount: 9,
      itemBuilder: (_, i) {
        final n = i + 1;
        return Center(
          child: cell.notes.contains(n)
              ? FittedBox(
                  child: Text(
                    '$n',
                    style: TextStyle(
                      color: c.noteNumber,
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}
