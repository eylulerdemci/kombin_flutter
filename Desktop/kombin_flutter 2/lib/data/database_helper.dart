import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/clothing_item.dart';
import '../models/outfit.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('kombin_planlayici.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onConfigure: _onConfigure,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE clothes ADD COLUMN imagePath TEXT');
    }
  }

  Future _onConfigure(Database db) async {
    // Enable foreign key support
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _createDB(Database db, int version) async {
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
        outfitId TEXT,
        clothingItemId TEXT,
        PRIMARY KEY (outfitId, clothingItemId),
        FOREIGN KEY (outfitId) REFERENCES outfits (id) ON DELETE CASCADE,
        FOREIGN KEY (clothingItemId) REFERENCES clothes (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- Clothing Item CRUD ---

  Future<List<ClothingItem>> getClothes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('clothes');

    return maps.map((map) {
      final categoryStr = map['category'] as String;
      final category = ClothingCategory.values.firstWhere(
        (c) => c.name == categoryStr,
        orElse: () => ClothingCategory.ust,
      );

      return ClothingItem(
        id: map['id'] as String,
        name: map['name'] as String,
        category: category,
        color: Color(map['color'] as int),
        imagePath: map['imagePath'] as String?,
      );
    }).toList();
  }

  Future<void> insertClothingItem(ClothingItem item) async {
    final db = await database;
    await db.insert(
      'clothes',
      {
        'id': item.id,
        'name': item.name,
        'category': item.category.name,
        'color': item.color.toARGB32(),
        'imagePath': item.imagePath,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteClothingItem(String id) async {
    final db = await database;
    // Delete clothing item. Foreign keys cascade deletes from outfit_items,
    // but we also perform a manual delete to be 100% clean.
    await db.delete(
      'outfit_items',
      where: 'clothingItemId = ?',
      whereArgs: [id],
    );
    await db.delete(
      'clothes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Outfit CRUD ---

  Future<List<Outfit>> getOutfits(List<ClothingItem> allClothes) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('outfits');

    final List<Outfit> outfits = [];
    for (final map in maps) {
      final id = map['id'] as String;
      final name = map['name'] as String;
      final createdDate = DateTime.parse(map['createdDate'] as String);

      // Fetch clothing items for this outfit
      final List<Map<String, dynamic>> relationMaps = await db.query(
        'outfit_items',
        where: 'outfitId = ?',
        whereArgs: [id],
      );

      final List<ClothingItem> items = [];
      for (final rel in relationMaps) {
        final itemId = rel['clothingItemId'] as String;
        final match = allClothes.firstWhere(
          (c) => c.id == itemId,
          orElse: () => const ClothingItem(
            id: '',
            name: 'Silinmiş Kıyafet',
            category: ClothingCategory.ust,
            color: Colors.transparent,
          ),
        );
        if (match.id.isNotEmpty) {
          items.add(match);
        }
      }

      outfits.add(Outfit(
        id: id,
        name: name,
        items: items,
        createdDate: createdDate,
      ));
    }

    return outfits;
  }

  Future<void> insertOutfit(Outfit outfit) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert(
        'outfits',
        {
          'id': outfit.id,
          'name': outfit.name,
          'createdDate': outfit.createdDate.toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Insert individual items mapping
      for (final item in outfit.items) {
        await txn.insert(
          'outfit_items',
          {
            'outfitId': outfit.id,
            'clothingItemId': item.id,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deleteOutfit(String id) async {
    final db = await database;
    await db.delete(
      'outfit_items',
      where: 'outfitId = ?',
      whereArgs: [id],
    );
    await db.delete(
      'outfits',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Debug function to check table seed state
  Future<int> getClothesCount() async {
    final db = await database;
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM clothes'));
    return count ?? 0;
  }
}
