import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/settings_provider.dart';
import '../services/sudoku_solver_engine.dart';
import '../theme/app_color_scheme.dart';
import '../services/sound_service.dart';
import '../providers/game_provider.dart';
import 'game_screen.dart';
import 'camera_scan_screen.dart';

class SolverScreen extends StatefulWidget {
  const SolverScreen({super.key});

  @override
  State<SolverScreen> createState() => _SolverScreenState();
}

class _SolverScreenState extends State<SolverScreen> {
  // Kullanıcının elle girdiği sayılar
  List<List<int>> _initialGrid = List.generate(9, (_) => List.filled(9, 0));

  // Çözücü motorundan dönen çözülmüş sayılar
  List<List<int>>? _solvedGrid;

  int? _selectedRow;
  int? _selectedCol;

  bool get _isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  void _clearGrid() {
    HapticFeedback.mediumImpact();
    setState(() {
      _initialGrid = List.generate(9, (_) => List.filled(9, 0));
      _solvedGrid = null;
      _selectedRow = null;
      _selectedCol = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isTr ? 'Tahta temizlendi.' : 'Grid cleared.',
          style: GoogleFonts.poppins(),
        ),
        duration: const Duration(milliseconds: 1500),
      ),
    );
  }

  bool get _isTr {
    final settings = context.read<SettingsProvider>();
    return settings.locale == 'tr';
  }

  void _solveGrid() {
    HapticFeedback.mediumImpact();
    
    // Girdi doğrulama
    final isValid = SudokuSolverEngine.validateInput(_initialGrid);
    if (!isValid) {
      SoundService.instance.play(SoundType.mistake);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTr
                ? 'Bulmacada çelişkili sayılar var! Satır, sütun ve blok kurallarını kontrol edin.'
                : 'Conflict found! Check Sudoku row, column, and block rules.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final solved = SudokuSolverEngine.solve(_initialGrid);
    if (solved == null) {
      SoundService.instance.play(SoundType.mistake);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTr ? 'Bu bulmacanın geçerli bir çözümü yok!' : 'This puzzle has no valid solution!',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } else {
      SoundService.instance.play(SoundType.complete);
      setState(() {
        _solvedGrid = solved;
      });
    }
  }

  void _playCustomGrid() {
    HapticFeedback.mediumImpact();
    final isValid = SudokuSolverEngine.validateInput(_initialGrid);
    if (!isValid) {
      SoundService.instance.play(SoundType.mistake);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTr
                ? 'Bulmacada çelişkili sayılar var! Satır, sütun ve blok kurallarını kontrol edin.'
                : 'Conflict found! Check Sudoku row, column, and block rules.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final solved = SudokuSolverEngine.solve(_initialGrid);
    if (solved == null) {
      SoundService.instance.play(SoundType.mistake);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTr ? 'Bu bulmacanın geçerli bir çözümü yok!' : 'This puzzle has no valid solution!',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final gameProvider = context.read<GameProvider>();
    gameProvider.startCustomGame(_initialGrid, solved);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => const GameScreen(),
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(opacity: anim, child: child);
        },
      ),
    );
  }

  void _inputNumber(int number) {
    if (_selectedRow == null || _selectedCol == null) return;
    HapticFeedback.lightImpact();
    SoundService.instance.play(SoundType.tap);

    setState(() {
      // Eğer önceden çözülmüş bir tahta varsa, düzenleme yapınca çözümü sıfırla
      if (_solvedGrid != null) {
        _solvedGrid = null;
      }
      _initialGrid[_selectedRow!][_selectedCol!] = number;
    });
  }

  Future<void> _startCameraScan() async {
    if (!_isMobile) return;
    HapticFeedback.mediumImpact();

    final List<List<int>>? scanned = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CameraScanScreen(),
      ),
    );

    if (scanned != null) {
      setState(() {
        _initialGrid = scanned;
        _solvedGrid = null;
        _selectedRow = null;
        _selectedCol = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final c = settings.colors;

    final String title = _isTr ? 'Sudoku Çözücü' : 'Sudoku Solver';

    return Scaffold(
      backgroundColor: c.bgGradient.first,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: c.bgGradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Üst Bar ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: c.glassBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.glassBorder),
                        ),
                        child: Icon(Icons.arrow_back_ios_new_rounded, color: c.glassIcon, size: 18),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: c.primaryText,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _clearGrid,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: c.glassBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.glassBorder),
                        ),
                        child: Text(
                          _isTr ? 'Temizle' : 'Clear',
                          style: GoogleFonts.poppins(
                            color: c.primaryText,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Açıklama Metni
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  _isTr
                      ? 'Sayıları boş tahtaya doldurun veya kamerayla taratın, ardından çözüme ulaşın.'
                      : 'Fill numbers manually or scan with camera, then get the solution.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: c.secondaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Sudoku Izgarası ──────────────────────────────────
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: c.boardOuterBorder, width: 2),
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
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 9,
                              ),
                              itemCount: 81,
                              itemBuilder: (context, index) {
                                final r = index ~/ 9;
                                final col = index % 9;
                                final val = _solvedGrid != null ? _solvedGrid![r][col] : _initialGrid[r][col];
                                final isOriginal = _initialGrid[r][col] != 0;
                                final isSelected = _selectedRow == r && _selectedCol == col;

                                return _SolverCell(
                                  row: r,
                                  col: col,
                                  value: val,
                                  isOriginal: isOriginal,
                                  isSelected: isSelected,
                                  colors: c,
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    setState(() {
                                      _selectedRow = r;
                                      _selectedCol = col;
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Kamerayla Tara & Çöz Aksiyon Butonları ─────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    if (_isMobile) ...[
                      GestureDetector(
                        onTap: _startCameraScan,
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: c.glassBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: c.glassBorder),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt_rounded, color: c.glassIcon, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                _isTr ? 'Kamerayla Tara' : 'Scan with Camera',
                                style: GoogleFonts.poppins(
                                  color: c.primaryText,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: _solveGrid,
                            child: Container(
                              height: 44,
                              decoration: BoxDecoration(
                                color: c.glassBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: c.glassBorder),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                _isTr ? 'Otomatik Çöz' : 'Auto Solve',
                                style: GoogleFonts.poppins(
                                  color: c.primaryText,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: _playCustomGrid,
                            child: Container(
                              height: 44,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [c.primaryColor, c.primaryColor.withValues(alpha: 0.75)],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: c.primaryColor.withValues(alpha: 0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                _isTr ? 'Kendin Çöz' : 'Play & Solve',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Sayı Klavyesi ────────────────────────────────────
              Container(
                height: 70,
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ...List.generate(9, (index) {
                      final num = index + 1;
                      return _NumKey(
                        number: num,
                        colors: c,
                        onTap: () => _inputNumber(num),
                      );
                    }),
                    _EraseKey(
                      colors: c,
                      onTap: () => _inputNumber(0),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
class _SolverCell extends StatelessWidget {
  final int row;
  final int col;
  final int value;
  final bool isOriginal;
  final bool isSelected;
  final AppColorScheme colors;
  final VoidCallback onTap;

  const _SolverCell({
    required this.row,
    required this.col,
    required this.value,
    required this.isOriginal,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final thinLine = BorderSide(color: colors.boardCellBorder, width: 0.5);

    // Hücre arka planı
    Color bg;
    if (isSelected) {
      bg = colors.cellSelected;
    } else {
      bg = Colors.transparent;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: bg,
          border: Border(
            right: thinLine,
            bottom: thinLine,
          ),
        ),
        alignment: Alignment.center,
        child: value != 0
            ? Text(
                '$value',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: isOriginal ? FontWeight.w800 : FontWeight.w600,
                  color: isOriginal ? colors.primaryText : colors.primaryColor,
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

// ── 3x3 Kutu Çizgisi Çizici ─────────────────────────────────────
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

    for (final col in [3, 6]) {
      final x = col * cellW;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (final row in [3, 6]) {
      final y = row * cellH;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BoxBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}

// ── Klavye Tuşu ─────────────────────────────────────────────────
class _NumKey extends StatelessWidget {
  final int number;
  final AppColorScheme colors;
  final VoidCallback onTap;

  const _NumKey({
    required this.number,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 48,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors.numBtnGradient,
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.numBtnBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: colors.numBtnGlow,
              blurRadius: 4,
              offset: const Offset(0, 1.5),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          '$number',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: colors.numBtnText,
          ),
        ),
      ),
    );
  }
}

// ── Silme Tuşu ──────────────────────────────────────────────────
class _EraseKey extends StatelessWidget {
  final AppColorScheme colors;
  final VoidCallback onTap;

  const _EraseKey({
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 48,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors.numBtnGradient,
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.numBtnBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: colors.numBtnGlow,
              blurRadius: 4,
              offset: const Offset(0, 1.5),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.backspace_outlined,
          size: 15,
          color: colors.numBtnText,
        ),
      ),
    );
  }
}
