<div align="center">

# Fırın Muhafızları

**Tatlı Tezgâhın Son Savunması** — Tek elle oynanabilen dikey (`Portrait`) 5 sütun × 8 satır özgün **Flutter + Flame** mobil kule savunma oyunu.

[![Flutter](https://img.shields.io/badge/Flutter-3.14+-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Flame](https://img.shields.io/badge/Flame-1.38.2-E05A2B?style=flat-square)](https://flame-engine.org/)
[![Platform](https://img.shields.io/badge/Platform-Android_APK_%7C_Web-2E7D32?style=flat-square)](#-android-apk-indir)
[![Tests](https://img.shields.io/badge/Tests-12%2F12_Passing-22C55E?style=flat-square)](#-geliştirme-ve-derleme)

[Android APK](#-android-apk-indir) · [Ekran Görüntüleri](#-ekran-görüntüleri) · [Muhafızlar & Düşmanlar](#-muhafızlar-ve-düşmanlar) · [Mimari](#-proje-mimarisi) · [Derleme](#-geliştirme-ve-derleme)

</div>

![Fırın Muhafızları Ana Menü](assets/images/menu_hero.png)

---

## Android APK İndir

Kuruluma hazır **Android Release APK** dosyasını tek tıkla indirebilirsiniz:

- **[`firin-muhafizlari-v1.0.0.apk` İndir (48 MB)](https://github.com/Ahmetdemirci17/firin-muhafizlari/raw/main/releases/firin-muhafizlari-v1.0.0.apk)** *(Android 7.0+, dikey ekran kilitli, özel başlatıcı ikonu)*
- **Sürüm Notları:** [GitHub Releases (`v1.0.0`)](https://github.com/Ahmetdemirci17/firin-muhafizlari/releases/tag/v1.0.0)

> **Kurulum:** APK dosyasını telefonunuza indirip açın; gerekirse *"Bilinmeyen kaynaklardan uygulama yüklemeye izin ver"* seçeneğini onaylayın.

---

## Ekran Görüntüleri

<div align="center">

| Ana Menü | Bölüm Haritası (`5 Bölüm + Sonsuz`) | Tarif Kitabı (Muhafız & Düşmanlar) | Canlı Savaş (`5×8 Tezgâh`) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/menu.png" alt="Fırın Muhafızları Ana Menü" width="210" /> | <img src="docs/screenshots/level-select.png" alt="Fırın Yolculuğu Bölüm Haritası" width="210" /> | <img src="docs/screenshots/almanac.png" alt="Usta Fırıncı Tarif Kitabı" width="210" /> | <img src="docs/gameplay.png" alt="Fırın Muhafızları Canlı Oynanış" width="210" /> |

</div>

---

## Öne Çıkan Özellikler

- **Tek Elle Dikey Mobil Ergonomi (`5×8` Tezgâh):** Kartlara dokunup karoya basarak veya doğrudan sürükle-bırak (*drag-and-drop*) ile muhafız yerleştirin; **Altın Maya** kürelerini dokunarak ya da parmağınızı kaydırarak toplayın.
- **Sıcak Tepsi Karoları & Altın Kızartma (Süper Güç):** Özel güçlendirme karoları muhafızlara hız kazandırır; **Altın Kızartma** barı dolduğunda seçilen muhafıza özel süper yetenek tetiklenir.
- **Son Savunma — Merdane Hattı:** Her sütunun dibinde yer alan merdaneler, sınırı aşan ilk düşmanı sütun boyunca ezerek temizler.
- **5 El Yapımı Bölüm + Sonsuz Mod:** *Sabah Açılışı*, *Soğuk Krema*, *Sıcak Tepsi*, *Çifte Fırın*, *Büyük Fırın Baskını* ve 5. bölüm sonrası açılan **Sonsuz Fırın Nöbeti**.
- **Özgün Görsel & Ses Üretim Hattı:** Tüm karakter çizimleri, arka planlar ve ses efektleri proje içinde yerel olarak paketlenir (`assets/images/`, `assets/audio/`).
- **Tam Oyun Döngüsü:** `1× / 2×` hız ayarı, `Spatula` ile kaldırma, duraklatma menüsü, ses açma/kapama, yıldız puanlama (`0/15`), **Tarif Kitabı** ve yerel ilerleme kaydı (`shared_preferences`).

---

## Muhafızlar ve Düşmanlar

### 6 Özgün Muhafız

| Muhafız | Rol | Maliyet | Can | Hasar | Altın Kızartma (Süper Güç) |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Mayalı Fener** | Ekonomi | `50` | `100` | — | Anında 3 Altın Maya küresi (`75 Maya`) saçar |
| **Kurabiye Fırlatıcı** | Menzilli | `100` | `120` | `22` | 5 sn boyunca seri çifte kurabiye yağmuru |
| **Waffle Kalkanı** | Ağır Tank | `50` | `650` | — | Canını yeniler ve `+350 Karamel Zırhı` kuşanır |
| **Naneli Makaron** | Yavaşlatıcı | `150` | `120` | `18` | Sütundaki tüm düşmanları 2.5 sn dondurup hasar verir |
| **Çifte Pretzel Topçu** | Ağır DPS | `200` | `140` | `2×22` | 5 sn boyunca yan sütunlara da çapraz yaylım ateşi |
| **Tarçın Bombası** | `3×3` Patlayıcı | `150` | `300` | `320` | Anlık `3×3` süper tarçın patlaması |

### 6 Fırın Düşmanı

| Düşman | Rol | Efektif Can | Özel Mekanik |
| :--- | :--- | :---: | :--- |
| **Yanık Tost Akıncısı** | Standart Piyade | `110` | Dengeli hız ve hasar |
| **Tava Miğferli Ekmek** | Zırhlı Piyade | `110 + 150 Zırh` | Kırılabilir döküm tava zırhı |
| **Fırın Dumanı Hayaleti** | Hızlı Süzülen | `85` | Karşılaştığı ilk muhafızın üzerinden bir kez atlar |
| **Küflü Hamur Balonu** | Bölünen Tank | `220` | Yok edildiğinde 2 adet **Mini Yanık Kırıntı** doğurur |
| **Mini Yanık Kırıntı** | Hızlı Sürü | `38` | Çok hızlı ama düşük canlı sürü düşmanı |
| **Kömür Fırın Golemi** | Ağır Boss | `720` | Yüksek hasarlı dev bölüm sonu düşmanı |

---

## Proje Mimarisi

```text
firin-muhafizlari/
├── assets/
│   ├── images/                     # Muhafız, düşman, Altın Maya, merdane ve hero görselleri
│   └── audio/                      # Oyun ses efektleri
├── docs/
│   ├── gameplay.png                # Canlı 5×8 savaş görünümü
│   └── screenshots/                # Ana menü, bölüm haritası ve Tarif Kitabı görüntüleri
├── releases/                       # Hazır Android APK (firin-muhafizlari-v1.0.0.apk)
├── lib/
│   ├── main.dart                   # Uygulama giriş noktası ve dikey ekran kilidi
│   ├── audio/sound_manager.dart    # audioplayers ses yöneticisi
│   ├── theme/bakery_theme.dart     # Sıcak fırın renk paleti ve tema
│   ├── storage/progress_repository.dart # Yıldız, kilit ve rekor kaydı (shared_preferences)
│   ├── models/                     # DefenderSpec, EnemySpec ve LevelConfig (5+Sonsuz)
│   ├── game/
│   │   ├── bakery_game.dart        # Flame ana oyun döngüsü
│   │   ├── board_metrics.dart      # 5×8 ızgara ve dokunmatik koordinat hesapları
│   │   ├── hud_state.dart          # Canlı HUD bildirim durumu
│   │   ├── components/             # Tahta, muhafız, düşman, mermi, maya, merdane ve FX bileşenleri
│   │   └── systems/                # Savaş matematiği, ekonomi, ızgara durumu ve dalga üretici
│   └── ui/                         # MainMenu, LevelSelect, Almanac ve GameScreen arayüzleri
└── test/
    └── widget_smoke_test.dart      # Menü, harita, Tarif Kitabı ve oyun ekranı testleri (12/12)
```

---

## Geliştirme ve Derleme

```bash
git clone https://github.com/Ahmetdemirci17/firin-muhafizlari.git
cd firin-muhafizlari
flutter pub get

# Statik analiz ve birim/widget testleri (12/12 passing)
flutter analyze
flutter test

# Android Release APK derleme
flutter build apk --release

# Web Release derleme
flutter build web --release
```

---

## Teknoloji Yığını

| Katman | Teknoloji |
| :--- | :--- |
| **Çatı & Dil** | Flutter, Dart (`^3.14.0`) |
| **Oyun Motoru** | Flame (`^1.38.2`) |
| **Ses & Kayıt** | `audioplayers` (`^6.8.1`), `shared_preferences` (`^2.5.6`) |
| **Arayüz** | `material_ui` (`^1.1.0`), `cupertino_icons` (`^1.0.8`) |
