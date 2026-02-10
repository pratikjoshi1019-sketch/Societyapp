import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('society_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    String path;
    if (kIsWeb) {
      path = filePath; // On web, just use the filename
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, filePath);
    }

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const boolType = 'BOOLEAN NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    // Users (Residents & Admin)
    await db.execute('''
CREATE TABLE users ( 
  id $idType, 
  name $textType,
  role $textType, -- 'admin', 'resident', 'security'
  email $textType,
  phone $textType,
  flat_no $textType
  )
''');

    // Homes/Units
    await db.execute('''
CREATE TABLE homes ( 
  id $idType, 
  flat_no $textType,
  block $textType,
  owner_id $integerType,
  is_occupied $boolType
  )
''');

    // Maintenance
    await db.execute('''
CREATE TABLE maintenance ( 
  id $idType, 
  title $textType,
  description $textType,
  amount $integerType,
  due_date $textType,
  status $textType, -- 'pending', 'paid'
  user_id $integerType
  )
''');

    // Events
    await db.execute('''
CREATE TABLE events ( 
  id $idType, 
  title $textType,
  description $textType,
  date $textType,
  location $textType
  )
''');

    // Notices
    await db.execute('''
CREATE TABLE notices ( 
  id $idType, 
  title $textType,
  content $textType,
  date $textType,
  priority $textType
  )
''');

    // Service Staff (Maids, Drivers, etc.)
    await db.execute('''
CREATE TABLE staff ( 
  id $idType, 
  name $textType,
  role $textType,
  phone $textType,
  is_inside $boolType
  )
''');

    // Entry/Exit Logs (Staff & Vehicles)
    await db.execute('''
CREATE TABLE entry_logs ( 
  id $idType, 
  type $textType, -- 'staff', 'vehicle', 'guest'
  reference_id $integerType, -- null for guests
  name $textType, -- for guests
  entry_time $textType,
  exit_time $textType
  )
''');

    // Vehicles
    await db.execute('''
CREATE TABLE vehicles ( 
  id $idType, 
  plate_number $textType,
  model $textType,
  owner_id $integerType
  )
''');

    // Documents
    await db.execute('''
CREATE TABLE documents ( 
  id $idType, 
  title $textType,
  type $textType,
  url $textType
  )
''');

    // Initial Seed Data
    await _seedData(db);
  }

  Future _seedData(Database db) async {
    // Admin User
    await db.insert('users', {
      'name': 'Admin User',
      'role': 'admin',
      'email': 'admin@reyond.com',
      'phone': '9876543210',
      'flat_no': 'A-101'
    });

    // Sample Events
    await db.insert('events', {
      'title': 'Diwali Celebration',
      'description': 'Grand celebration in the main hall.',
      'date': DateTime.now().add(const Duration(days: 5)).toIso8601String(),
      'location': 'Community Hall'
    });

    // Sample Notice
    await db.insert('notices', {
      'title': 'Lift Maintenance',
      'content': 'Lift B will be under maintenance on Sunday 10 AM - 2 PM.',
      'date': DateTime.now().toIso8601String(),
      'priority': 'High'
    });
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
