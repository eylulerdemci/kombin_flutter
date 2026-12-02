import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kombin_flutter/data/database_helper.dart';
import 'package:kombin_flutter/data/seed_data.dart';
import 'package:kombin_flutter/models/clothing_item.dart';
import 'package:kombin_flutter/models/outfit.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Veritabanı testleri, telefon yerine bilgisayarda çalışan SQLite (ffi) ile
/// ve her testte sıfırdan oluşturulan bellek içi bir veritabanında koşar.
void main() {
  final db = DatabaseHelper.instance;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Yeni kurulum', () {
    setUp(() => db.openInMemoryForTesting());

    test('katalog ve hazır kombinler bir kez eklenir', () async {
      final clothes = await db.getClothes();
      final outfits = await db.getOutfits(clothes);

      expect(clothes.length, catalogClothes.length);
      expect(outfits.length, catalogOutfits.length);
      // Her kombinin bütün parçaları katalogda bulunmalı.
      for (final outfit in outfits) {
        final expected = catalogOutfits.firstWhere((o) => o.$1 == outfit.id).$4;
        expect(outfit.items.length, expected.length, reason: outfit.name);
      }
    });

    test(
      'dolap üst giyimle başlar, bütün katalog görselleri tanımlıdır',
      () async {
        final clothes = await db.getClothes();
        expect(clothes.first.id, 'k01');
        expect(
          clothes.every((c) => c.imagePath == 'asset:${c.id}.jpg'),
          isTrue,
        );
      },
    );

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
      // k01 (Beyaz Basic Tişört) "Hafta Sonu Rahatlığı" (o02) kombininde.
      await db.deleteClothingItem('k01');

      final clothes = await db.getClothes();
      final outfit = (await db.getOutfits(
        clothes,
      )).firstWhere((o) => o.id == 'o02');

      expect(clothes.any((c) => c.id == 'k01'), isFalse);
      expect(outfit.items.any((c) => c.id == 'k01'), isFalse);
      expect(outfit.items.length, 3);
    });

    test('kombin güncellenince eski parçalar kalmaz', () async {
      final clothes = await db.getClothes();
      final outfit = (await db.getOutfits(
        clothes,
      )).firstWhere((o) => o.id == 'o01');
      final onlyShoes = clothes.where((c) => c.id == 'k30').toList();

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
      )).firstWhere((o) => o.id == 'o01');
      expect(updated.name, 'Sadece Ayakkabı');
      expect(updated.items.map((c) => c.id), ['k30']);
    });

    test('kıyafet güncellenir', () async {
      final shirt = (await db.getClothes()).firstWhere((c) => c.id == 'k04');
      await db.updateClothingItem(
        shirt.copyWith(name: 'Krem Gömlek', color: const Color(0xFFFFF8E1)),
      );

      final updated = (await db.getClothes()).firstWhere((c) => c.id == 'k04');
      expect(updated.name, 'Krem Gömlek');
      expect(updated.category, ClothingCategory.ust);
    });
  });

  test('eski sürümden (v2) güncellemede kullanıcının kayıtları korunur', () async {
    final dir = await Directory.systemTemp.createTemp('kombin_test');
    final path = p.join(dir.path, 'eski.db');

    // Eski sürümün veritabanını taklit et: görselsiz örnek kıyafetler,
    // eski örnek kombin ve kullanıcının kendi kıyafeti ile kombini.
    final old = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (d, _) async {
          await d.execute(
            'CREATE TABLE clothes (id TEXT PRIMARY KEY, name TEXT NOT NULL, '
            'category TEXT NOT NULL, color INTEGER NOT NULL, imagePath TEXT)',
          );
          await d.execute(
            'CREATE TABLE outfits (id TEXT PRIMARY KEY, name TEXT NOT NULL, createdDate TEXT NOT NULL)',
          );
          await d.execute(
            'CREATE TABLE outfit_items (outfitId TEXT NOT NULL, clothingItemId TEXT NOT NULL, '
            'PRIMARY KEY (outfitId, clothingItemId), '
            'FOREIGN KEY (outfitId) REFERENCES outfits (id) ON DELETE CASCADE, '
            'FOREIGN KEY (clothingItemId) REFERENCES clothes (id) ON DELETE CASCADE)',
          );
          for (final id in legacySeedToCatalog.keys) {
            await d.insert('clothes', {
              'id': id,
              'name': 'Eski $id',
              'category': 'ust',
              'color': 0xFF000000,
            });
          }
          await d.insert('clothes', {
            'id': 'benim',
            'name': 'Benim Kazağım',
            'category': 'ust',
            'color': 0xFF000000,
          });
          final now = DateTime.now().toIso8601String();
          await d.insert('outfits', {
            'id': '101',
            'name': 'Eski Örnek',
            'createdDate': now,
          });
          await d.insert('outfits', {
            'id': 'kendi',
            'name': 'Kendi Kombinim',
            'createdDate': now,
          });
          for (final row in [
            ('101', '1'),
            ('kendi', '3'),
            ('kendi', 'benim'),
          ]) {
            await d.insert('outfit_items', {
              'outfitId': row.$1,
              'clothingItemId': row.$2,
            });
          }
        },
      ),
    );
    await old.close();

    await db.openAtPathForTesting(path);
    final clothes = await db.getClothes();
    final outfits = await db.getOutfits(clothes);

    expect(clothes.any((c) => legacySeedToCatalog.containsKey(c.id)), isFalse);
    expect(clothes.any((c) => c.id == 'benim'), isTrue);
    expect(outfits.any((o) => o.id == '101'), isFalse);

    final mine = outfits.firstWhere((o) => o.id == 'kendi');
    // Eski "3" numaralı jean, katalogdaki görselli jean (k20) ile değişti.
    expect(mine.items.map((c) => c.id).toSet(), {'k20', 'benim'});

    await db.openInMemoryForTesting();
    await dir.delete(recursive: true);
  });
}
