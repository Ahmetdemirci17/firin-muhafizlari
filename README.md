# Fırın Muhafızları

> **Tatlı Tezgâhın Son Savunması** — Tek elle oynanabilen dikey (Portrait) 5 sütun × 8 satır özgün **Flutter + Flame** mobil kule savunma oyunu.

![Fırın Muhafızları Ana Menü](assets/images/menu_hero.png)

## Android APK İndir

Kuruluma hazır **Android Release APK** dosyasını doğrudan tek tıkla indirebilirsiniz:

- **[`firin-muhafizlari-v1.0.0.apk` İndir (48 MB)](https://github.com/Ahmetdemirci17/firin-muhafizlari/raw/main/releases/firin-muhafizlari-v1.0.0.apk)** *(Android 7.0+, dikey kilitli, özel başlatıcı ikonu)*
- Sürüm notları: [Releases (`v1.0.0`)](https://github.com/Ahmetdemirci17/firin-muhafizlari/releases/tag/v1.0.0)

## Öne Çıkan Özellikler

- **Tek Elle Dikey Mobil Ergonomi (5×8 Tezgâh)**: Kartlara dokunup karoya basarak veya doğrudan sürükle-bırak (drag-and-drop) yaparak muhafız yerleştirin; **Altın Maya** kürelerini dokunarak ya da parmağınızı kaydırarak toplayın.
- **6 Özgün Muhafız**:
  - **Mayalı Fener** *(Ekonomi)* — Periyodik Altın Maya küresi üretir.
  - **Kurabiye Fırlatıcı** *(Menzilli)* — Çırpma teli tüfeğiyle damla çikolatalı kurabiye fırlatır.
  - **Waffle Kalkanı** *(Tank)* — Yüksek can, aşamalı hasar görünümü ve Karamel Zırhı.
  - **Naneli Makaron** *(Yavaşlatıcı)* — Buzlu kremayla düşmanları %45 yavaşlatır; süper güçte sütunu dondurur.
  - **Çifte Pretzel Topçu** *(Ağır DPS)* — Çift namlulu susam mermileri; süper güçte 3'lü çapraz yaylım.
  - **Tarçın Bombası** *(3×3 Patlayıcı)* — Kısa fitil sonrası 3×3 karelik yüksek alan hasarı.
- **6 Özgün Düşman**: *Yanık Tost Akıncısı*, *Tava Miğferli Ekmek* (+150 zırh), ilk engelden süzülerek atlayan *Fırın Dumanı Hayaleti*, yok olunca 2 *Mini Yanık Kırıntı* doğuran *Küflü Hamur Balonu* ve final patronu *Kömür Fırın Golemi*.
- **Özgün Mekanikler**:
  - **Altın Kızartma (Golden Overdrive)**: Düşman yenildikçe dolan bar %100 olduğunda herhangi bir muhafıza 5 saniyelik özel süper güç verir.
  - **Sıcak Tepsi Karoları**: 3. bölümden itibaren altın parlayan karolarda +%20 üretim/ateş hızı.
  - **Ahşap Merdane Süpürücüler**: Her sütun sonunda tek kullanımlık acil savunma.
- **5 El Yapımı Bölüm + Sonsuz Mod + Tarif Kitabı**: 1–3 yıldız derecelendirmesi ve `shared_preferences` ile yerel kayıt.
- **Özgün Görsel & Ses Hattı**: 14 şeffaf 2D PNG karakter/nesne sprite'ı ve 11 adet sentezlenmiş telifsiz WAV ses efekti (açılışta RAM'e ön-yüklenir).

## Canlı Oynanış Görünümü

<p align="center">
  <img src="docs/gameplay.png" alt="Fırın Muhafızları Canlı Oynanış" width="320" />
</p>

## Geliştirme ve Derleme

```bash
flutter pub get
flutter analyze
flutter test

# Android Release APK derleme
flutter build apk --release

# Web Release derleme
flutter build web --release
```

*(Not: Maven Central'ın hız sınırı (`HTTP 429`) döndürdüğü ortamlarda `android/maven_mirror.init.gradle` ile resmi Google Maven Central aynası kullanılabilir.)*
