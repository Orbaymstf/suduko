import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_fonts/google_fonts.dart';

class CameraScanScreen extends StatefulWidget {
  const CameraScanScreen({super.key});

  @override
  State<CameraScanScreen> createState() => _CameraScanScreenState();
}

class _CameraScanScreenState extends State<CameraScanScreen> {
  CameraController? _cameraController;
  final TextRecognizer _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  bool _isInitializing = true;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _showError('Kamera bulunamadı.');
        return;
      }

      // En uygun arka kamerayı seçiyoruz
      final backCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    } catch (e) {
      _showError('Kamera başlatılamadı: $e');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: Colors.redAccent,
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _captureAndScan() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized || _isProcessing) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final XFile pictureFile = await _cameraController!.takePicture();
      final inputImage = InputImage.fromFilePath(pictureFile.path);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

      // Algılanan sayıları çıkarıyoruz
      final List<List<int>> grid = _mapRecognizedTextToGrid(recognizedText);

      // Geçici resmi siliyoruz
      try {
        final file = File(pictureFile.path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}

      if (mounted) {
        Navigator.of(context).pop(grid);
      }
    } catch (e) {
      _showError('Tarama hatası: $e');
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  /// OCR metin koordinatlarını 9x9 Sudoku matrisine dönüştürür.
  List<List<int>> _mapRecognizedTextToGrid(RecognizedText recognizedText) {
    final List<List<int>> grid = List.generate(9, (_) => List.filled(9, 0));

    // Yalnızca 1-9 arası tekli rakamları içeren blokları topluyoruz
    final List<_DigitBlock> digitBlocks = [];

    for (final textBlock in recognizedText.blocks) {
      for (final line in textBlock.lines) {
        for (final element in line.elements) {
          final cleanText = element.text.trim();
          if (cleanText.length == 1) {
            final val = int.tryParse(cleanText);
            if (val != null && val >= 1 && val <= 9) {
              final rect = element.boundingBox;
              final centerX = rect.left + rect.width / 2;
              final centerY = rect.top + rect.height / 2;
              digitBlocks.add(_DigitBlock(val, centerX, centerY));
            }
          }
        }
      }
    }

    if (digitBlocks.isEmpty) return grid;

    // Koordinat sınırlarını belirleyerek Sudoku kare alanını buluyoruz
    double minX = digitBlocks.map((b) => b.x).reduce((a, b) => a < b ? a : b);
    double maxX = digitBlocks.map((b) => b.x).reduce((a, b) => a > b ? a : b);
    double minY = digitBlocks.map((b) => b.y).reduce((a, b) => a < b ? a : b);
    double maxY = digitBlocks.map((b) => b.y).reduce((a, b) => a > b ? a : b);

    double width = maxX - minX;
    double height = maxY - minY;

    if (width <= 0 || height <= 0) return grid;

    // Her hücrenin genişlik ve yüksekliği
    double cellW = width / 8.0; // 0'dan 8'e kadar 8 aralık
    double cellH = height / 8.0;

    for (final block in digitBlocks) {
      // Koordinatın 0-8 aralığındaki indeksini buluyoruz
      int col = ((block.x - minX) / cellW).round().clamp(0, 8);
      int row = ((block.y - minY) / cellH).round().clamp(0, 8);

      grid[row][col] = block.value;
    }

    return grid;
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(height: 16),
              Text(
                'Kamera başlatılıyor...',
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Kamera Önizleme ──────────────────────────────────────
          Positioned.fill(
            child: CameraPreview(_cameraController!),
          ),

          // ── Kılavuz Çerçeve Overlay ─────────────────────────────
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final size = w * 0.85;

                return Center(
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.greenAccent, width: 2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        2,
                        (_) => Container(
                          height: 1,
                          color: Colors.greenAccent.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Üst Bilgi Barı
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Bulmacayı Çerçeveye Hizalayın',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                const SizedBox(width: 40),
              ],
            ),
          ),

          // ── Fotoğraf Çek & Tara Butonu ─────────────────────────
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: _isProcessing
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.greenAccent,
                              strokeWidth: 2,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Sayılar Analiz Ediliyor...',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : GestureDetector(
                      onTap: _captureAndScan,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.2),
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: const Icon(Icons.camera_alt_rounded, color: Colors.black, size: 28),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DigitBlock {
  final int value;
  final double x;
  final double y;
  _DigitBlock(this.value, this.x, this.y);
}
