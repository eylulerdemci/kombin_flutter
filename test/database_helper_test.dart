import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kombin_flutter/data/database_helper.dart';
import 'package:kombin_flutter/models/clothing_item.dart';
import 'package:kombin_flutter/models/outfit.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Veritabanı testleri, telefon yerine bilgisayarda çalışan SQLite (ffi) ile
/// ve her testte sıfırdan oluşturulan bellek içi bir veritabanında koşar.
void main() {
  final db = DatabaseHelper.instance;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() => db.openInMemoryForTesting());

  test('ilk oluşturulduğunda örnek veriler bir kez eklenir', () async {
    final clothes = await db.getClothes();
    final outfits = await db.getOutfits(clothes);

    expect(clothes.length, 10);
    expect(outfits.length, 2);
  });

  test('kombinler en yeniden eskiye sıralanır', () async {
    final clothes = await db.getClothes();
    await db.insertOutfit(
      Outfit(
        id: 'yeni',
        name: 'Bugünün Kombini',
        items: [clothes.first],
        createdDate: DateTime.now(),
      ),
    );

    final outfits = await db.getOutfits(clothes);
    expect(outfits.first.id, 'yeni');
  });

  test('kıyafet silinince içinde olduğu kombinlerden de çıkar', () async {
    // Örnek veride "1" numaralı tişört "Günlük Rahat Kombin" içinde.
    await db.deleteClothingItem('1');

    final clothes = await db.getClothes();
    final outfits = await db.getOutfits(clothes);
    final casual = outfits.firstWhere((o) => o.id == '101');

    expect(clothes.any((c) => c.id == '1'), isFalse);
    expect(casual.items.any((c) => c.id == '1'), isFalse);
    expect(casual.items.length, 4);
  });

  test('kombin güncellenince eski parçalar kalmaz', () async {
    final clothes = await db.getClothes();
    final outfit = (await db.getOutfits(
      clothes,
    )).firstWhere((o) => o.id == '101');
    final onlyShoes = clothes.where((c) => c.id == '5').toList();

    await db.updateOutfit(
      Outfit(
        id: outfit.id,
        name: 'Sadece Ayakkabı',
        items: onlyShoes,
        createdDate: outfit.createdDate,
      ),
    );

    final updated = (await db.getOutfits(
      clothes,
    )).firstWhere((o) => o.id == '101');
    expect(updated.name, 'Sadece Ayakkabı');
    expect(updated.items.map((c) => c.id), ['5']);
  });

  test('kıyafet güncellenir', () async {
    final shirt = (await db.getClothes()).firstWhere((c) => c.id == '2');
    await db.updateClothingItem(
      shirt.copyWith(name: 'Krem Gömlek', color: const Color(0xFFFFF8E1)),
    );

    final updated = (await db.getClothes()).firstWhere((c) => c.id == '2');
    expect(updated.name, 'Krem Gömlek');
    expect(updated.category, ClothingCategory.ust);
  });
}
