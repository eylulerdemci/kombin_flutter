import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/clothing_item.dart';
import '../models/outfit.dart';
import 'seed_data.dart';

/// SQLite işlemlerinin tek noktası.
///
/// Tablolar:
/// - clothes       : kıyafetler
/// - outfits       : kombinler
/// - outfit_items  : hangi kombinde hangi kıyafet var (çoka-çok ilişki)
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    return _database ??= await _initDB('kombin_planlayici.db');
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, fileName),
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  /// Testlerde gerçek dosya yerine bellekte geçici bir veritabanı kullanılır.
  @visibleForTesting
  Future<void> openInMemoryForTesting() async {
    await _database?.close();
    _database = await openDatabase(
      inMemoryDatabasePath,
      version: 2,
      singleInstance: false,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createDB,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE clothes ADD COLUMN imagePath TEXT');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE clothes (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        color INTEGER NOT NULL,
        imagePath TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE outfits (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        createdDate TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE outfit_items (
        outfitId TEXT NOT NULL,
        clothingItemId TEXT NOT NULL,
        PRIMARY KEY (outfitId, clothingItemId),
        FOREIGN KEY (outfitId) REFERENCES outfits (id) ON DELETE CASCADE,
        FOREIGN KEY (clothingItemId) REFERENCES clothes (id) ON DELETE CASCADE
      )
    ''');

    // Örnek veriler sadece veritabanı ilk oluşturulurken eklenir.
    // (Eskiden dolap her boşaldığında uygulama açılışında tekrar ekleniyordu.)
    await _insertSeedData(db);
  }

  Future<void> _insertSeedData(Database db) async {
    final batch = db.batch();
    for (final item in seedClothes) {
      batch.insert('clothes', item.toMap());
    }
    for (final (id, name, daysAgo, itemIds) in seedOutfits) {
      batch.insert('outfits', {
        'id': id,
        'name': name,
        'createdDate': DateTime.now()
            .subtract(Duration(days: daysAgo))
            .toIso8601String(),
      });
      for (final itemId in itemIds) {
        batch.insert('outfit_items', {
          'outfitId': id,
          'clothingItemId': itemId,
        });
      }
    }
    await batch.commit(noResult: true);
  }

  // --- Kıyafet işlemleri ---

  Future<List<ClothingItem>> getClothes() async {
    final db = await database;
    final rows = await db.query('clothes', orderBy: 'rowid DESC');
    return rows.map(ClothingItem.fromMap).toList();
  }

  Future<void> insertClothingItem(ClothingItem item) async {
    final db = await database;
    await db.insert('clothes', item.toMap());
  }

  Future<void> updateClothingItem(ClothingItem item) async {
    final db = await database;
    await db.update(
      'clothes',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Kıyafeti siler. outfit_items içindeki bağlantıları
  /// ON DELETE CASCADE kuralı otomatik siler.
  Future<void> deleteClothingItem(String id) async {
    final db = await database;
    await db.delete('clothes', where: 'id = ?', whereArgs: [id]);
  }

  // --- Kombin işlemleri ---

  /// Tüm kombinleri, en yeni en üstte olacak şekilde getirir.
  /// Her kombin için ayrı sorgu atmak yerine (N+1 sorgu) tek bir JOIN kullanılır.
  Future<List<Outfit>> getOutfits(List<ClothingItem> allClothes) async {
    final db = await database;
    final clothesById = {for (final c in allClothes) c.id: c};

    final rows = await db.rawQuery('''
      SELECT o.id, o.name, o.createdDate, oi.clothingItemId
      FROM outfits o
      LEFT JOIN outfit_items oi ON oi.outfitId = o.id
      ORDER BY o.createdDate DESC
    ''');

    final outfits = <String, Outfit>{};
    for (final row in rows) {
      final id = row['id'] as String;
      final outfit = outfits.putIfAbsent(
        id,
        () => Outfit(
          id: id,
          name: row['name'] as String,
          createdDate: DateTime.parse(row['createdDate'] as String),
          items: [],
        ),
      );
      final item = clothesById[row['clothingItemId']];
      if (item != null) outfit.items.add(item);
    }
    return outfits.values.toList();
  }

  Future<void> insertOutfit(Outfit outfit) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('outfits', {
        'id': outfit.id,
        'name': outfit.name,
        'createdDate': outfit.createdDate.toIso8601String(),
      });
      for (final item in outfit.items) {
        await txn.insert('outfit_items', {
          'outfitId': outfit.id,
          'clothingItemId': item.id,
        });
      }
    });
  }

  /// Kombinin adını ve parçalarını günceller. Eski parça bağlantıları silinip
  /// yenileri yazılır; ikisi tek işlemde (transaction) yapılır, yarıda kalmaz.
  Future<void> updateOutfit(Outfit outfit) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'outfits',
        {'name': outfit.name},
        where: 'id = ?',
        whereArgs: [outfit.id],
      );
      await txn.delete(
        'outfit_items',
        where: 'outfitId = ?',
        whereArgs: [outfit.id],
      );
      for (final item in outfit.items) {
        await txn.insert('outfit_items', {
          'outfitId': outfit.id,
          'clothingItemId': item.id,
        });
      }
    });
  }

  Future<void> deleteOutfit(String id) async {
    final db = await database;
    await db.delete('outfits', where: 'id = ?', whereArgs: [id]);
  }
}
