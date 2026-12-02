# Qord — Google Play Store Yayın Paketi & Mağaza Metinleri

Bu klasördeki tüm görseller **Google Play Console** için birebir istenen piksel boyutlarında (512×512, 1024×500 ve 1080×1920) hazırlanmıştır.

---

## 1. Uygulama Kimliği (Play Console)
- **Uygulama Adı (App Name):** `Qord` *(veya `Qord: Demo, Cover & Collab`)*
- **Paket Adı (Application ID):** `app.qord.music`
- **Kategori:** `Müzik ve Ses` *(Music & Audio)*
- **Etiketler:** Müzik, Demo, Cover, İş Birliği, Sosyal, Bağımsız Müzik
- **Gizlilik Politikası URL'si:** `https://3g3m3n.github.io/eco-music-mvp/privacy.html` *(veya kendi domainin: `https://qord.app/privacy.html`)*
- **İletişim E-postası:** `egemenazyr123@gmail.com` *(veya `support@qord.app`)*

---

## 2. Kısa Açıklama (Short Description — Maks. 80 Karakter)

**Türkçe (74 karakter):**
```text
Bağımsız müzisyenler için ham demo, cover, video ve iş birliği platformu.
```

**English (73 characters):**
```text
Share raw demos, covers & videos. Connect and collaborate with musicians.
```

---

## 3. Tam Açıklama (Full Description — Maks. 4000 Karakter)

**Türkçe:**
```text
Qord — Spotify'dan önceki durak.

Bağımsız müzisyenlerin ham demolarını, cover performanslarını, stüdyo kesitlerini ve orijinal parçalarını paylaştığı; müzik odaklı sosyal keşif ve iş birliği (collab) platformu.

NE YAPABİLİRSİN?

• KEŞİF AKIŞI (SES, VİDEO & COVER)
Cover, Rap, Indie, Alternatif Rock, Elektronik, Pop ve daha fazla türde ham demoları ve performansları keşfet. Etkileşimli ses dalgası (waveform) oynatıcısı ile parçaların tam belirli saniyesine (örn. 0:24) nokta atışı yorum bırak.

• KENDİ SANATÇI ODAN (ÖZELLEŞTİRİLEBİLİR PROFİL)
Koyu mor ve stüdyo renk temalarıyla kendi sanatçı odanı tasarla. Profilinin en üstüne tek tıkla çalınabilen "İmza Parçanı" sabitle, yaptığın müzik türlerini ve rollerini (Vokal, Beatmaker, Gitarist, Prodüktör, Mix/Mastering) sergile.

• EARLY SUPPORTER ROZETİ
Henüz 100 takipçiye ulaşmamış bağımsız sanatçıları erkenden keşfedip takip ettiğinde otomatik olarak "Early Supporter" rozeti kazan.

• SOSYAL & İŞ BİRLİĞİ (COLLAB)
Kullanıcı adı, müzik tarzı veya enstrümana göre müzisyen ara, arkadaş ekle ve doğrudan "Collab Teklifi" göndererek yeni parçalar üret.

• TEK TIKLA PAYLAŞIM (SES, VİDEO, YOUTUBE, TIKTOK, INSTAGRAM)
MP3/WAV/M4A ses kaydını, performans videonu ya da YouTube, TikTok ve Instagram Reels bağlantılarını saniyeler içinde Qord'da paylaş.

• GÜVENLİ TOPLULUK & TELİF HAKLARI (UGC / DMCA)
Tüm paylaşımlar telif beyanıyla güvence altındadır. Tek tıkla içerik bildirme ve kullanıcı engelleme özellikleriyle güvenli, sanatçı dostu bir ortam sunar.
```

**English:**
```text
Qord — The stop before Spotify.

A dark, studio-grade social discovery and collaboration platform built for independent musicians to share raw demos, acoustic covers, unreleased snippets, and video performances.

KEY FEATURES:
• Audio & Video Feed: Discover Cover, Rap, Indie, Alternative Rock, Electronic, and more. Leave timestamped comments directly on interactive waveforms (e.g., 0:24).
• Customizable Artist Room: Personalize your profile theme, pin your signature track at the top, showcase your music styles & roles, and toggle "Open to Collab".
• Early Supporter Badge: Follow emerging artists before they hit 100 followers to automatically earn the Early Supporter badge.
• Social & Collab Hub: Search musicians by username, genre, or role, add friends, and send structured Collab Requests with reference tracks.
• Instant Cross-Platform Sharing: Upload audio (MP3/WAV/M4A), video, or embed YouTube, TikTok, and Instagram Reels directly in your feed.
```

---

## 4. Klasördeki Hazır Görseller (`play_store_assets/`)
1. `qord_app_icon_512x512.png` → **Uygulama Simgesi** (512 × 512 px)
2. `qord_feature_graphic_1024x500.png` → **Özellik Grafiği / Feature Graphic** (1024 × 500 px)
3. `screenshot_1_feed_1080x1920.png` → **Ekran Görüntüsü 1 — Akış & Waveform** (1080 × 1920 px)
4. `screenshot_2_profile_1080x1920.png` → **Ekran Görüntüsü 2 — Sanatçı Odası & İmza Parça** (1080 × 1920 px)
5. `screenshot_3_social_1080x1920.png` → **Ekran Görüntüsü 3 — Sosyal, Arkadaşlar & Collab** (1080 × 1920 px)
6. `screenshot_4_upload_1080x1920.png` → **Ekran Görüntüsü 4 — YouTube / TikTok / Ses Paylaş** (1080 × 1920 px)

---

## 5. Google Play Console İmzalı `.aab` (App Bundle) Oluşturma Adımları

Google Play Store yalnızca kendi özel anahtarınla imzalanmış `.aab` dosyasını kabul eder. Tek seferlik şu 2 adımı terminalde çalıştırman yeterlidir:

### Adım 1: Yükleme Anahtarını (Keystore) Oluştur
```powershell
keytool -genkey -v -keystore android/app/qord-upload-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias qord
```
*(Bu dosyayı ve şifresini mutlaka yedekle!)*

### Adım 2: `android/key.properties` Dosyasını Oluştur
`android/key.properties` adında bir dosya açıp kendi belirlediğin şifreyi yaz:
```properties
storePassword=SENIN_SIFREN
keyPassword=SENIN_SIFREN
keyAlias=qord
storeFile=qord-upload-key.jks
```

### Adım 3: İmzalı Play Store `.aab` Dosyasını Üret
```powershell
flutter build appbundle --release
```
Çıktı dosyası: `build/app/outputs/bundle/release/app-release.aab` — Bunu doğrudan Google Play Console'a yükleyebilirsin!
