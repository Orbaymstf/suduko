import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

/// Oyun ses efektleri türleri
enum SoundType {
  tap,      // Sayı yerleştirme
  mistake,  // Yanlış sayı
  erase,    // Silme
  hint,     // İpucu
  complete, // Bulmaca tamamlandı 🎉
  gameOver, // Oyun bitti 😢
}

/// Ses dosyası gerekmez — WAV sesleri Dart ile üretilir.
/// Singleton servis: SoundService.instance
class SoundService {
  static final SoundService instance = SoundService._();
  SoundService._();

  bool _enabled = true;
  bool get enabled => _enabled;
  void setEnabled(bool v) => _enabled = v;

  // Üretilmiş WAV byte'larını önbelleğe al
  final Map<SoundType, Uint8List> _cache = {};

  /// Ses efekti çal
  Future<void> play(SoundType type) async {
    if (!_enabled) return;
    try {
      final bytes =
          _cache.putIfAbsent(type, () => _generate(type));
      final player = AudioPlayer();
      await player.setReleaseMode(ReleaseMode.release);
      await player.play(BytesSource(bytes));
    } catch (_) {
      // Ses oynatma hatası sessizce geçilir
    }
  }

  // ─── Ses üretimi ──────────────────────────────────────────────

  Uint8List _generate(SoundType type) {
    switch (type) {
      case SoundType.tap:
        return _tone(440.0, 0.09, amplitude: 0.30);
      case SoundType.mistake:
        return _sweep(300.0, 140.0, 0.28, amplitude: 0.28);
      case SoundType.erase:
        return _tone(320.0, 0.055, amplitude: 0.22);
      case SoundType.hint:
        return _tone(1046.5, 0.13, amplitude: 0.22);
      case SoundType.complete:
        // C5 - E5 - G5 - C6 arpeji
        return _arpeggio(
          [523.25, 659.25, 783.99, 1046.5],
          0.12,
          amplitude: 0.26,
        );
      case SoundType.gameOver:
        // C5 - A4 - F4 - C4 inen arpeji
        return _arpeggio(
          [523.25, 466.16, 349.23, 261.63],
          0.15,
          amplitude: 0.26,
        );
    }
  }

  // ─── Temel sinyal üreticiler ──────────────────────────────────

  /// Tek frekanslı kısa ton
  Uint8List _tone(
    double freq,
    double dur, {
    double amplitude = 0.3,
    int sr = 22050,
  }) {
    final n = (sr * dur).round();
    final pcm = Int16List(n);
    for (int i = 0; i < n; i++) {
      final t = i / sr;
      final env = _env(i, n);
      pcm[i] = _sample(amplitude * env * sin(2 * pi * freq * t));
    }
    return _wav(pcm, sr);
  }

  /// Başlangıç freqansından bitiş frekansına doğrusal süpürme
  Uint8List _sweep(
    double f0,
    double f1,
    double dur, {
    double amplitude = 0.28,
    int sr = 22050,
  }) {
    final n = (sr * dur).round();
    final pcm = Int16List(n);
    for (int i = 0; i < n; i++) {
      final t = i / sr;
      final p = i / n;
      final f = f0 + (f1 - f0) * p;
      final env = _env(i, n);
      pcm[i] = _sample(amplitude * env * sin(2 * pi * f * t));
    }
    return _wav(pcm, sr);
  }

  /// Birden fazla notadan oluşan arpej (her nota ayrı çalınır)
  Uint8List _arpeggio(
    List<double> freqs,
    double noteDur, {
    double amplitude = 0.26,
    int sr = 22050,
  }) {
    final noteN = (sr * noteDur).round();
    final pcm = Int16List(noteN * freqs.length);
    for (int ni = 0; ni < freqs.length; ni++) {
      final freq = freqs[ni];
      final off = ni * noteN;
      for (int i = 0; i < noteN; i++) {
        final t = i / sr;
        final env = _env(i, noteN);
        pcm[off + i] = _sample(amplitude * env * sin(2 * pi * freq * t));
      }
    }
    return _wav(pcm, sr);
  }

  // ─── Yardımcı fonksiyonlar ────────────────────────────────────

  /// Yumuşak attack-sustain-release envelope (0.0 → 1.0)
  double _env(int i, int n) {
    final attack  = n * 0.04;
    final release = n * 0.35;
    if (i < attack) return i / attack;
    if (i > n - release) return (n - i) / release;
    return 1.0;
  }

  /// [-1,1] değerini Int16'ya çevir
  int _sample(double v) =>
      (v * 32767).round().clamp(-32768, 32767);

  /// Int16List PCM verisini standart WAV dosyasına çevir
  Uint8List _wav(Int16List pcm, int sr) {
    final data = pcm.buffer.asUint8List();
    final h = ByteData(44);
    // RIFF header
    void str4(int off, String s) {
      for (int i = 0; i < 4; i++) {
        h.setUint8(off + i, s.codeUnitAt(i));
      }
    }
    str4(0, 'RIFF');
    h.setUint32(4, 36 + data.length, Endian.little);
    str4(8, 'WAVE');
    // fmt chunk
    str4(12, 'fmt ');
    h.setUint32(16, 16, Endian.little);
    h.setUint16(20, 1, Endian.little);  // PCM
    h.setUint16(22, 1, Endian.little);  // Mono
    h.setUint32(24, sr, Endian.little);
    h.setUint32(28, sr * 2, Endian.little);
    h.setUint16(32, 2, Endian.little);
    h.setUint16(34, 16, Endian.little);
    // data chunk
    str4(36, 'data');
    h.setUint32(40, data.length, Endian.little);
    return Uint8List.fromList([...h.buffer.asUint8List(), ...data]);
  }
}
