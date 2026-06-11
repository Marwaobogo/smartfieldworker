import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
//import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // SECURE STORAGE
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sfw_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }
  // ---------------- DELETE METHOD ----------------

  Future<int> deleteUser(int userId) async {
    final db = await instance.database;
    
    // This deletes the user from the 'users' table
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
  }
Future<List<Map<String, dynamic>>> getAllSupervisors() async {
    final db = await instance.database;
    return await db.query(
      'users',
      where: 'role = ?',
      whereArgs: ['supervisor'],
      orderBy: 'username ASC',
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'fieldworker',
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        latitude REAL,
        longitude REAL,
        resolved_address TEXT,
        user_id INTEGER
      )
    ''');
      

    await db.insert('users', {
      'username': 'preboster',
      'email': 'prebo@gmail.com',
      'password': '123456',
      'role': 'supervisor',
      'createdAt': DateTime.now().toIso8601String(),
    });
     await db.insert('users', {
      'username': 'marwa',
      'email': 'marwa@gmail.com',
      'password': '123456',
      'role': 'admin',
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE activities (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          timestamp TEXT NOT NULL,
          latitude REAL,
          longitude REAL,
          resolved_address TEXT,
          user_email TEXT
        )
      ''');
    }
  }

  // ---------------- USER METHODS ----------------

  Future<bool> checkEmailExists(String email) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      columns: ['email'],
      where: 'email = ?',
      whereArgs: [email],
    );
    return maps.isNotEmpty;
  }

  Future<int> registerUser(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('users', row);
  }

  // 🔥 UPDATED LOGIN (NOW SAVES SESSION)
  Future<Map<String, dynamic>?> loginUser(
    String email,
    String hashedPassword,
  ) async {
    final db = await instance.database;

    final results = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, hashedPassword],
    );

    if (results.isNotEmpty) {
      final user = results.first;

      // STORE SECURE SESSION
      await _storage.write(key: 'id', value: user['id'].toString());
      await _storage.write(key: 'email', value: user['email'].toString());
      await _storage.write(key: 'username', value: user['username'].toString());
      await _storage.write(key: 'role', value: user['role'].toString());

      return user;
    }

    return null;
  }

  // ---------------- ACTIVITY METHODS ----------------

  Future<int> insertActivity(Map<String, dynamic> activityData) async {
    final db = await instance.database;
    return await db.insert('activities', activityData);
  }

  Future<List<Map<String, dynamic>>> getAllActivities() async {
    final db = await instance.database;
    return await db.query('activities', orderBy: 'timestamp DESC');
  }

Future<List<Map<String, dynamic>>> getActivitiesForUser(String userId) async {
  final db = await instance.database;
  
  // We use rawQuery to perform the JOIN.
  // Note: We use an alias for 'users.id' and 'activities.id' to avoid key collisions.
  return await db.rawQuery('''
    SELECT 
      activities.*, 
      users.username, 
      users.role, 
      users.email
    FROM activities
    INNER JOIN users ON activities.user_id = users.id
    WHERE activities.user_id = ?
    ORDER BY activities.timestamp DESC
  ''', [userId]);
}

  Future close() async {
    final db = await _database;
    if (db != null) await db.close();
  }
  // 1. Fetch all registered fieldworkers so the supervisor can select their credentials
  Future<List<Map<String, dynamic>>> getAllFieldWorkers() async {
    final db = await instance.database;
    return await db.query(
      'users',
      where: 'role = ?',
      whereArgs: ['fieldworker'],
      orderBy: 'username ASC',
    );
  }

  // 2. Fetch all unique activity logs along with worker names for a master system log
  Future<List<Map<String, dynamic>>> getMasterActivityRegistry() async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT 
        activities.id AS activity_id,
        activities.title,
        activities.description,
        activities.timestamp,
        activities.latitude,
        activities.longitude,
        activities.resolved_address,
        users.id AS user_id,
        users.username,
        users.email
      FROM activities
      INNER JOIN users ON activities.user_id = users.id
      ORDER BY activities.timestamp DESC
    ''');
  }
}