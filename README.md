# Kombin Planlayıcı

[![Flutter CI](https://github.com/eylulerdemci/kombin_flutter/actions/workflows/flutter_ci.yml/badge.svg)](https://github.com/eylulerdemci/kombin_flutter/actions/workflows/flutter_ci.yml)

Kıyafet dolabını telefonda tutup bu kıyafetlerden kombin oluşturmaya yarayan, **Flutter** ile yazılmış bir mobil uygulama. Veriler cihazda **SQLite** ile saklanır, internet bağlantısı gerektirmez.

<p align="center">
  <img src="docs/screenshots/kiyafetler.png" width="280" alt="Kıyafet dolabı ekranı">
</p>

## Özellikler

- **Kıyafet dolabı:** Ad, kategori, renk ve fotoğrafla kıyafet ekleme, düzenleme ve silme
- **Kamera ve galeri:** Fotoğraf galeriden seçilebilir ya da doğrudan çekilebilir
- **Fotoğraftan renk tespiti:** Fotoğraf eklenince kıyafetin baskın rengi otomatik bulunur
- **Akıllı kombin önerisi:** "Bana Kombin Öner" butonu, dolaptaki kıyafetlerden renk uyumuna göre kombin oluşturur
- **Renk uyumu göstergesi:** Kombin oluştururken seçilen parçaların uyumu anlık gösterilir
- **Arama ve filtre:** Türkçe karakterlere duyarlı arama, kategoriye göre filtreleme
- **Günün kombini:** Ana sayfada her gün değişen kombin
- **Çevrimdışı çalışma:** Tüm veriler cihazdaki SQLite veritabanında

## Nasıl çalışıyor?

**Renk tespiti:** Fotoğraf 48 piksel genişliğe küçültülür, kenarlardaki arka plan atlanır, benzer renkler 512 kutuya toplanır (renk nicemleme) ve en kalabalık kutunun ortalaması en yakın hazır renge eşlenir.

**Kombin önerisi:** Her renk HSL uzayında incelenir; siyah, beyaz, gri, bej, lacivert gibi tonlar "nötr" sayılır. İki renk arasındaki uyum ton farkına göre puanlanır (benzer tonlar ve tamamlayıcı renkler uyumlu, birbirine 30-150 derece uzak canlı renkler çatışan). 200 aday kombin üretilip en yüksek puanlı olan önerilir. Algoritma birim testlerle doğrulanır.

## Kullanılan teknolojiler

| Alan | Teknoloji |
|---|---|
| Arayüz | Flutter, Material 3 |
| Dil | Dart |
| Veritabanı | SQLite (`sqflite`) |
| Fotoğraf | `image_picker`, `path_provider` |
| Durum yönetimi | `ValueNotifier` + `ListenableBuilder` |
| Test ve CI | `flutter_test`, `sqflite_common_ffi`, GitHub Actions |

## Mimari

```
lib/
├── main.dart                     Uygulamanın giriş noktası ve tema
├── models/
│   ├── clothing_item.dart        Kıyafet ve kategori modeli
│   ├── clothing_colors.dart      Hazır renkler ve renk uyumu kuralları
│   └── outfit.dart               Kombin modeli
├── data/
│   ├── database_helper.dart      SQLite tabloları ve sorgular
│   ├── app_data_store.dart       Ekranlara veri sağlayan depo
│   └── seed_data.dart            İlk açılıştaki örnek veriler
├── services/
│   ├── color_extractor.dart      Fotoğraftan baskın renk bulma
│   ├── outfit_suggester.dart     Renk uyumuna göre kombin önerme
│   └── image_storage.dart        Fotoğrafları kalıcı klasörde saklama
├── screens/
│   ├── main_wrapper.dart         Alt menü
│   ├── home_screen.dart          Ana sayfa
│   ├── clothes_screen.dart       Kıyafet dolabı, arama ve filtre
│   ├── clothing_form_sheet.dart  Kıyafet ekleme ve düzenleme formu
│   ├── outfits_screen.dart       Kombin listesi
│   └── outfit_form_sheet.dart    Kombin oluşturma, düzenleme ve öneri
├── widgets/
│   └── clothing_chip.dart        Ortak kullanılan kıyafet bileşenleri
└── utils/
    └── text_utils.dart           Türkçe uyumlu arama
```

**Veritabanı şeması:** `clothes` ve `outfits` tabloları, `outfit_items` ara tablosuyla çoka-çok ilişkilidir. Bir kıyafet silindiğinde ilgili kombin bağlantıları `ON DELETE CASCADE` ile otomatik temizlenir. Kombinler tek bir `JOIN` sorgusuyla okunur.

## Kurulum

Gereksinim: Flutter 3.44 veya üzeri.

```bash
git clone https://github.com/eylulerdemci/kombin_flutter.git
cd kombin_flutter
flutter pub get
flutter run
```

Testleri çalıştırmak için (veritabanı, renk uyumu, renk tespiti ve arama testleri):

```bash
flutter test
```

## Geliştirici

**Eylül Erdemci** — Yazılım Mühendisliği öğrencisi
