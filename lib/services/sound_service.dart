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

/// Oyun ses efektleri servisi
/// Singleton servis: SoundService.instance
class SoundService {
  static final SoundService instance = SoundService._();
  SoundService._();

  bool _enabled = true;
  bool get enabled => _enabled;
  void setEnabled(bool v) => _enabled = v;

  /// Ses efekti çal
  Future<void> play(SoundType type) async {
    if (!_enabled) return;
    try {
      final player = AudioPlayer();
      await player.setReleaseMode(ReleaseMode.release);
      await player.play(AssetSource('sounds/${type.name}.wav'));
    } catch (_) {
      // Ses oynatma hatası sessizce geçilir
    }
  }
}
