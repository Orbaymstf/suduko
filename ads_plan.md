# Sudoku Oyunu Reklam Yerleşim Stratejisi (Gelecek Planı)

Bu belge, ileride oyuna eklenecek reklam modellerini, teknik yerleşim noktalarını ve kullanıcı deneyimi (UX) tavsiyelerini içermektedir.

---

## 1. Reklam Modelleri ve Yerleşimleri

### 💎 Ödüllü Reklamlar (Rewarded Ads) - *Birinci Öncelik*
Oyuncuların kendi istekleriyle izleyip karşılığında oyun içi avantaj elde ettiği reklam türüdür.
* **Can Kurtarma (Game Over Ekranı):**
  - **Ne Zaman:** Oyuncu 3 hata yapıp yandığında tetiklenir.
  - **Kazanç:** Reklamı sonuna kadar izlerse +1 can (veya +2 can) kazanarak kaldığı tahtadan devam eder.
  - **UX Etkisi:** Oyunu sıfırdan başlamak istemeyen kullanıcılar için son derece yararlıdır.
* **Ekstra İpucu (Hint):**
  - **Ne Zaman:** Oyuncu varsayılan ücretsiz ipuçlarını tükettiğinde.
  - **Kazanç:** Reklam izleyerek yeni bir ipucu kazanır.

### 🎬 Geçiş Reklamları (Interstitial Ads)
Ekran geçişleri sırasında gösterilen tam ekran reklamlardır.
* **Oyun Tamamlandığında / Kaybedildiğinde:**
  - **Ne Zaman:** Oyuncu bulmacayı başarıyla çözüp diyalogdaki "Yeni Oyun" veya "Ana Menü" butonuna bastığında tetiklenir.
  - **UX Kuralı:** Asla oyun oynanırken (tahtanın ortasında) gösterilmemelidir.
  - **Sıklık Limiti (Frequency Capping):** Kullanıcıyı boğmamak için en fazla **2 veya 3 oyunda bir** gösterilecek şekilde sınırlandırılmalıdır.

### 📌 Banner Reklamları (Banner Ads)
Ekranın alt veya üst sınırında sabit duran şerit reklamlardır.
* **Ana Menü (HomeScreen):** En alt kısımda, versiyon bilgisinin hemen altında sabit duracak şekilde yerleştirilebilir.
* **Oyun Ekranı (GameScreen):** Sayı tuş takımının (`NumberPad`) hemen altında konumlandırılabilir.
  - *Önemli UX Notu:* Cihaz boyutlarına göre sayı tuşlarının kesilmemesi için ekran yükseklik hesabı doğru şekilde ayarlanmalıdır.

---

## 2. Teknik Entegrasyon Adımları (Gelecekte Yapılacaklar)

Reklamları aktifleştirmek istediğimizde izleyeceğimiz adımlar şunlardır:

1. **Paket Ekleme:** `pubspec.yaml` dosyasına güncel Google Mobile Ads paketi eklenecek:
   ```yaml
   dependencies:
     google_mobile_ads: ^5.1.0
   ```
2. **Platform Ayarları:**
   - **Android:** `AndroidManifest.xml` içerisine AdMob uygulama kimliği (`APPLICATION_ID`) eklenecek.
   - **iOS:** `Info.plist` içerisine gerekli reklam ağları kimlikleri (SKAdNetwork) tanımlanacak.
3. **Başlatma (Initialization):** `main.dart` dosyasında SDK başlatılacak:
   ```dart
   WidgetsFlutterBinding.ensureInitialized();
   MobileAds.instance.initialize();
   ```
4. **Reklam Yöneticisi:** Reklam yükleme ve dinleme (load/show) fonksiyonlarını yöneten bir `AdHelper` servisi yazılacak.
