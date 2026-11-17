import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kombin_flutter/models/clothing_item.dart';

void main() {
  group('ClothingItem', () {
    test('veritabanı satırına çevrilip geri okunduğunda aynı kalır', () {
      const item = ClothingItem(
        id: '42',
        name: 'Kırmızı Kazak',
        category: ClothingCategory.disGiyim,
        color: Color(0xFFC62828),
        imagePath: '42.jpg',
      );

      final copy = ClothingItem.fromMap(item.toMap());

      expect(copy.id, item.id);
      expect(copy.name, item.name);
      expect(copy.category, item.category);
      expect(copy.color.toARGB32(), item.color.toARGB32());
      expect(copy.imagePath, item.imagePath);
    });

    test('bilinmeyen kategori gelirse uygulama çökmez', () {
      expect(
        ClothingCategoryExtension.fromName('olmayan'),
        ClothingCategory.ust,
      );
    });

    test('açık renkler doğru algılanır', () {
      const white = ClothingItem(
        id: '1',
        name: 'a',
        category: ClothingCategory.ust,
        color: Colors.white,
      );
      const black = ClothingItem(
        id: '2',
        name: 'b',
        category: ClothingCategory.ust,
        color: Colors.black,
      );
      expect(white.isLightColor, isTrue);
      expect(black.isLightColor, isFalse);
    });
  });
}
