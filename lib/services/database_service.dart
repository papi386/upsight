import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/processed_image.dart';

class DatabaseService {
  // ─── Singleton ────────────────────────────────────────────────
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  // ─── Init & Migrations ────────────────────────────────────────
  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'upsight.db');

    return await openDatabase(
      path,
      version: 4,

      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id TEXT PRIMARY KEY,
            email TEXT UNIQUE,
            username TEXT,
            password TEXT NOT NULL,
            face_signature TEXT,
            avatar_path TEXT,
            created_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE session (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE processed_images (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId TEXT NOT NULL,
            imagePath TEXT NOT NULL,
            extractedText TEXT,
            type INTEGER NOT NULL,
            processedAt INTEGER NOT NULL,
            FOREIGN KEY (userId) REFERENCES users(id)
          )
        ''');

        await db.execute('''
          CREATE TABLE activity_log (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId TEXT NOT NULL,
            action TEXT NOT NULL,
            date TEXT NOT NULL,
            FOREIGN KEY (userId) REFERENCES users(id)
          )
        ''');

        await db.execute(
            'CREATE INDEX idx_activity_user_date ON activity_log (userId, date)');
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
              'ALTER TABLE processed_images ADD COLUMN userId TEXT');
        }
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS users (
              id TEXT PRIMARY KEY,
              email TEXT UNIQUE NOT NULL,
              password TEXT NOT NULL,
              face_signature TEXT,
              created_at INTEGER NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE IF NOT EXISTS session (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 4) {
          try { await db.execute('ALTER TABLE users ADD COLUMN username TEXT'); } catch (_) {}
          try { await db.execute('ALTER TABLE users ADD COLUMN avatar_path TEXT'); } catch (_) {}

          await db.execute('''
            CREATE TABLE IF NOT EXISTS activity_log (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              userId TEXT NOT NULL,
              action TEXT NOT NULL,
              date TEXT NOT NULL,
              FOREIGN KEY (userId) REFERENCES users(id)
            )
          ''');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_activity_user_date ON activity_log (userId, date)');
        }
      },
    );
  }

  // ─── USERS ────────────────────────────────────────────────────

  Future<bool> emailExists(String email) async {
    final db = await database;
    final rows = await db.query('users', where: 'email = ?', whereArgs: [email], limit: 1);
    return rows.isNotEmpty;
  }

  Future<bool> insertUser(User user, String hashedPassword) async {
    final db = await database;
    try {
      await db.insert('users', {
        'id':              user.id,
        'email':           user.email,
        'username':        user.username,
        'password':        hashedPassword,
        'face_signature':  user.faceSignature,
        'avatar_path':     user.avatarPath,
        'created_at':      user.createdAt.millisecondsSinceEpoch,
      });
      return true;
    } on DatabaseException {
      return false;
    }
  }

  Future<User?> authenticateUser(String email, String hashedPassword) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, hashedPassword],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return User.fromMap(rows.first);
  }

  Future<User?> getUserById(String id) async {
    final db = await database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return User.fromMap(rows.first);
  }

  Future<void> updateFaceSignature(String userId, String signature) async {
    final db = await database;
    await db.update('users', {'face_signature': signature}, where: 'id = ?', whereArgs: [userId]);
  }

  Future<void> updateAvatar(String userId, String avatarPath) async {
    final db = await database;
    await db.update('users', {'avatar_path': avatarPath}, where: 'id = ?', whereArgs: [userId]);
  }

  Future<void> updateUsername(String userId, String username) async {
    final db = await database;
    await db.update('users', {'username': username}, where: 'id = ?', whereArgs: [userId]);
  }

  // ─── SESSION ──────────────────────────────────────────────────

  Future<void> saveSession(String userId) async {
    final db = await database;
    await db.insert(
      'session',
      {'key': 'current_user_id', 'value': userId},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Log login activity - only one per day
    await logAction(userId, 'login');
  }

  Future<User?> getSessionUser() async {
    final db = await database;
    final rows = await db.query('session', where: 'key = ?', whereArgs: ['current_user_id'], limit: 1);
    if (rows.isEmpty) return null;
    return getUserById(rows.first['value'] as String);
  }

  Future<void> clearSession() async {
    final db = await database;
    await db.delete('session', where: 'key = ?', whereArgs: ['current_user_id']);
  }

  // ─── PROCESSED IMAGES ─────────────────────────────────────────

  Future<int> insertImage(String userId, ProcessedImage image) async {
    final db = await database;
    final map = image.toMap();
    map['userId'] = userId;
    return await db.insert('processed_images', map);
  }

  Future<List<ProcessedImage>> getImagesByType(String userId, int typeIndex) async {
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

  Future<void> deleteImage(int id) async {
    final db = await database;
    await db.delete('processed_images', where: 'id = ?', whereArgs: [id]);
  }

  // ─── ACTIVITY LOG ─────────────────────────────────────────────
  /// Writes one row per action.
  /// For 'login': only one per day (prevents duplicates).
  /// For other actions: allows multiple per day (one per image processed, etc.).
  Future<void> logAction(String userId, String action) async {
    final db   = await database;
    final today = DateTime.now();
    final date  = '${today.year}-${today.month.toString().padLeft(2,'0')}-${today.day.toString().padLeft(2,'0')}';

    // Only check for duplicates for 'login' action
    if (action == 'login') {
      final existing = await db.query(
        'activity_log',
        where: 'userId = ? AND action = ? AND date = ?',
        whereArgs: [userId, action, date],
        limit: 1,
      );

      if (existing.isEmpty) {
        await db.insert('activity_log', {
          'userId': userId,
          'action':  action,
          'date':    date,
        });
      }
    } else {
      // For non-login actions, always insert (count each action)
      await db.insert('activity_log', {
        'userId': userId,
        'action':  action,
        'date':    date,
      });
    }
  }
}