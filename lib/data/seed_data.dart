import 'package:flutter/material.dart';
import '../models/clothing_item.dart';

/// Uygulama ilk kez açıldığında dolaba eklenen örnek kıyafetler.
/// Sadece veritabanı ilk oluşturulurken bir kez yazılır.
final List<ClothingItem> seedClothes = [
  const ClothingItem(
    id: '1',
    name: 'Siyah Basic Tişört',
    category: ClothingCategory.ust,
    color: Colors.black,
  ),
  const ClothingItem(
    id: '2',
    name: 'Beyaz Keten Gömlek',
    category: ClothingCategory.ust,
    color: Colors.white,
  ),
  ClothingItem(
    id: '3',
    name: 'Mavi Slim Fit Jean',
    category: ClothingCategory.alt,
    color: Colors.blue.shade800,
  ),
  const ClothingItem(
    id: '4',
    name: 'Bej Kargo Pantolon',
    category: ClothingCategory.alt,
    color: Color(0xFFD2B48C),
  ),
  const ClothingItem(
    id: '5',
    name: 'Beyaz Spor Ayakkabı',
    category: ClothingCategory.ayakkabi,
    color: Colors.white,
  ),
  const ClothingItem(
    id: '6',
    name: 'Kahverengi Deri Bot',
    category: ClothingCategory.ayakkabi,
    color: Colors.brown,
  ),
  ClothingItem(
    id: '7',
    name: 'Mavi Kot Ceket',
    category: ClothingCategory.disGiyim,
    color: Colors.blue.shade300,
  ),
  const ClothingItem(
    id: '8',
    name: 'Siyah Deri Mont',
    category: ClothingCategory.disGiyim,
    color: Colors.black,
  ),
  const ClothingItem(
    id: '9',
    name: 'Gümüş Kol Saati',
    category: ClothingCategory.aksesuar,
    color: Colors.grey,
  ),
  const ClothingItem(
    id: '10',
    name: 'Siyah Güneş Gözlüğü',
    category: ClothingCategory.aksesuar,
    color: Colors.black,
  ),
];

/// Örnek kombinler: (id, ad, kaç gün önce, kıyafet id'leri)
final List<(String, String, int, List<String>)> seedOutfits = [
  ('101', 'Günlük Rahat Kombin', 2, ['1', '3', '5', '7', '10']),
  ('102', 'Şık Yaz Akşamı', 1, ['2', '4', '5', '9']),
];
