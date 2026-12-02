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
- **Hazır örnekler:** Gerçek fotoğraflı 19 kıyafet ve 9 hazır kombinle gelir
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
│   ├── clothing_image.dart       Kıyafet fotoğrafı (yoksa kategori ikonu)
│   └── outfit_card.dart          Kombin kartı, kıyafet kutusu, uyum etiketi
├── theme/
│   └── app_theme.dart            Renkler ve bileşen stilleri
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

## Fotoğraf kaynakları

Uygulamadaki örnek kıyafet fotoğrafları [Pexels](https://www.pexels.com)'ten alınmıştır. Pexels lisansı, fotoğrafların ücretsiz ve ticari kullanım dahil serbestçe kullanılmasına izin verir. Fotoğraflar uygulama için kare olarak kırpılmıştır.

| Kıyafet | Kaynak |
|---|---|
| Beyaz Basic Tişört | [pexels.com/photo/12039633](https://www.pexels.com/photo/12039633/) |
| Siyah Basic Tişört | [pexels.com/photo/8532638](https://www.pexels.com/photo/8532638/) |
| Beyaz Oversize Tişört | [pexels.com/photo/11671964](https://www.pexels.com/photo/11671964/) |
| Beyaz Keten Gömlek | [pexels.com/photo/28576622](https://www.pexels.com/photo/28576622/) |
| Pembe Oversize Tişört | [pexels.com/photo/9558761](https://www.pexels.com/photo/9558761/) |
| Krem Örgü Kazak | [pexels.com/photo/6630834](https://www.pexels.com/photo/6630834/) |
| Açık Mavi Jean | [pexels.com/photo/1082529](https://www.pexels.com/photo/1082529/) |
| Koyu Mavi Jean | [pexels.com/photo/4109797](https://www.pexels.com/photo/4109797/) |
| Beyaz Spor Ayakkabı | [pexels.com/photo/1461048](https://www.pexels.com/photo/1461048/) |
| Kahverengi Topuklu Bot | [pexels.com/photo/26861940](https://www.pexels.com/photo/26861940/) |
| Siyah Rugan Bot | [pexels.com/photo/27274312](https://www.pexels.com/photo/27274312/) |
| Lacivert Kot Ceket | [pexels.com/photo/16428589](https://www.pexels.com/photo/16428589/) |
| Siyah Deri Ceket | [pexels.com/photo/6044127](https://www.pexels.com/photo/6044127/) |
| Bej Trençkot | [pexels.com/photo/5424917](https://www.pexels.com/photo/5424917/) |
| Gümüş Hasır Kordon Saat | [pexels.com/photo/20118030](https://www.pexels.com/photo/20118030/) |
| Çelik Kronograf Saat | [pexels.com/photo/18136803](https://www.pexels.com/photo/18136803/) |
| Siyah Güneş Gözlüğü | [pexels.com/photo/31305965](https://www.pexels.com/photo/31305965/) |
| Hasır Şapka | [pexels.com/photo/8054321](https://www.pexels.com/photo/8054321/) |
| Taba Deri Çanta | [pexels.com/photo/1152077](https://www.pexels.com/photo/1152077/) |

## Geliştirici

**Eylül Erdemci** — Yazılım Mühendisliği öğrencisi
