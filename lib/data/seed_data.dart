import 'package:flutter/material.dart';
import '../models/clothing_item.dart';
import '../services/image_storage.dart';

/// Uygulamayla birlikte gelen örnek kıyafetler.
///
/// Fotoğraflar Pexels'ten alındı (ücretsiz, ticari kullanım dahil serbest
/// lisans); kaynak sayfaları README'de listelenir. Gerçek kullanımda
/// kullanıcı kendi kıyafetlerini kamerayla çekip ekler.
final List<ClothingItem> catalogClothes = [
  // Üst giyim
  _item('k01', 'Beyaz Basic Tişört', ClothingCategory.ust, 0xFFFFFFFF),
  _item('k02', 'Siyah Basic Tişört', ClothingCategory.ust, 0xFF000000),
  _item('k03', 'Beyaz Oversize Tişört', ClothingCategory.ust, 0xFFFFFFFF),
  _item('k04', 'Beyaz Keten Gömlek', ClothingCategory.ust, 0xFFFFFFFF),
  _item('k05', 'Pembe Oversize Tişört', ClothingCategory.ust, 0xFFEC407A),
  _item('k07', 'Krem Örgü Kazak', ClothingCategory.ust, 0xFFD2B48C),
  // Alt giyim
  _item('k20', 'Açık Mavi Jean', ClothingCategory.alt, 0xFF64B5F6),
  _item('k21', 'Koyu Mavi Jean', ClothingCategory.alt, 0xFF1565C0),
  // Ayakkabı
  _item('k30', 'Beyaz Spor Ayakkabı', ClothingCategory.ayakkabi, 0xFFFFFFFF),
  _item('k32', 'Kahverengi Topuklu Bot', ClothingCategory.ayakkabi, 0xFF795548),
  _item('k33', 'Siyah Rugan Bot', ClothingCategory.ayakkabi, 0xFF000000),
  // Dış giyim
  _item('k40', 'Lacivert Kot Ceket', ClothingCategory.disGiyim, 0xFF1A237E),
  _item('k41', 'Siyah Deri Ceket', ClothingCategory.disGiyim, 0xFF000000),
  _item('k42', 'Bej Trençkot', ClothingCategory.disGiyim, 0xFFD2B48C),
  // Aksesuar
  _item(
    'k50',
    'Gümüş Hasır Kordon Saat',
    ClothingCategory.aksesuar,
    0xFF757575,
  ),
  _item('k51', 'Çelik Kronograf Saat', ClothingCategory.aksesuar, 0xFF757575),
  _item('k52', 'Siyah Güneş Gözlüğü', ClothingCategory.aksesuar, 0xFF000000),
  _item('k54', 'Hasır Şapka', ClothingCategory.aksesuar, 0xFFD2B48C),
  _item('k56', 'Taba Deri Çanta', ClothingCategory.aksesuar, 0xFF795548),
];

ClothingItem _item(
  String id,
  String name,
  ClothingCategory category,
  int color,
) {
  return ClothingItem(
    id: id,
    name: name,
    category: category,
    color: Color(color),
    imagePath: '${ImageStorage.assetPrefix}$id.jpg',
  );
}

/// Hazır kombin: kimlik, ad, kaç gün önce oluşturulduğu ve kıyafet kimlikleri.
typedef CatalogOutfit = (
  String id,
  String name,
  int daysAgo,
  List<String> itemIds,
);

const List<CatalogOutfit> catalogOutfits = [
  ('o01', 'Ofis Şıklığı', 1, ['k04', 'k21', 'k33', 'k42', 'k51']),
  ('o02', 'Hafta Sonu Rahatlığı', 2, ['k01', 'k20', 'k30', 'k52']),
  ('o03', 'Yaz Tatili', 3, ['k03', 'k20', 'k30', 'k54', 'k52']),
  ('o04', 'Akşam Buluşması', 4, ['k02', 'k21', 'k33', 'k41', 'k50']),
  ('o05', 'Pazar Kahvaltısı', 5, ['k05', 'k20', 'k30', 'k56']),
  ('o06', 'Sonbahar Katmanları', 6, ['k07', 'k21', 'k32', 'k42', 'k56']),
  ('o07', 'Kahve Molası', 7, ['k07', 'k20', 'k30', 'k50']),
  ('o08', 'Kot Ceketli Günlük', 8, ['k01', 'k21', 'k30', 'k40', 'k52']),
  ('o09', 'Şehir Turu', 9, ['k02', 'k20', 'k30', 'k40', 'k56']),
];

/// Eski sürümdeki örnek kıyafetlerin (1-10) katalogdaki karşılıkları.
/// Eski sürümden güncelleyen kullanıcıların kombinleri bozulmasın diye kullanılır.
/// Karşılığı olmayan eski kıyafet (4: Bej Kargo Pantolon) olduğu gibi korunur.
const Map<String, String> legacySeedToCatalog = {
  '1': 'k02',
  '2': 'k04',
  '3': 'k20',
  '5': 'k30',
  '6': 'k32',
  '7': 'k40',
  '8': 'k41',
  '9': 'k50',
  '10': 'k52',
};
