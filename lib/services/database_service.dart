import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/processed_image.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'upsight.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE processed_images (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId TEXT NOT NULL,
            imagePath TEXT NOT NULL,
            extractedText TEXT,
            type INTEGER NOT NULL,
            processedAt INTEGER NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db
              .execute('ALTER TABLE processed_images ADD COLUMN userId TEXT');
        }
      },
    );
  }

  Future<int> insertImage(String userId, ProcessedImage image) async {
    final db = await database;
    final map = image.toMap();
    map['userId'] = userId;
    return await db.insert('processed_images', map);
  }

  Future<List<ProcessedImage>> getImagesByType(
      String userId, int typeIndex) async {
    final db = await database;
    final maps = await db.query(
      'processed_images',
      where: 'userId = ? AND type = ?',
      whereArgs: [userId, typeIndex],
      orderBy: 'processedAt DESC',
    );
    return List.generate(maps.length, (i) => ProcessedImage.fromMap(maps[i]));
  }

  Future<List<ProcessedImage>> getAllImages(String userId) async {
    final db = await database;
    final maps = await db.query(
      'processed_images',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'processedAt DESC',
    );
    return List.generate(maps.length, (i) => ProcessedImage.fromMap(maps[i]));
  }
}
