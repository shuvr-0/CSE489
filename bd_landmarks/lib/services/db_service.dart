import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/landmark.dart';

class DbService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'landmarks.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE landmarks(
            id TEXT PRIMARY KEY,
            title TEXT,
            lat REAL,
            lon REAL,
            image TEXT,
            score REAL,
            visit_count INTEGER,
            avg_distance REAL
          )
        ''');
        await db.execute('''
          CREATE TABLE visit_history(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            landmark_id TEXT,
            landmark_name TEXT,
            visit_time TEXT,
            distance REAL
          )
        ''');
        await db.execute('''
          CREATE TABLE visit_queue(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            landmark_id TEXT,
            lat REAL,
            lon REAL
          )
        ''');
      },
    );
  }

  // Landmark Cache
  Future<void> saveLandmarks(List<Landmark> landmarks) async {
    final db = await database;
    Batch batch = db.batch();
    for (var l in landmarks) {
      batch.insert('landmarks', l.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit();
  }

  Future<List<Landmark>> getCachedLandmarks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('landmarks');
    return maps.map((m) => Landmark.fromJson(m)).toList();
  }

  // Visit History
  Future<void> saveVisit(String landmarkId, String name, double distance) async {
    final db = await database;
    await db.insert('visit_history', {
      'landmark_id': landmarkId,
      'landmark_name': name,
      'visit_time': DateTime.now().toString(),
      'distance': distance,
    });
  }

  Future<List<Map<String, dynamic>>> getVisitHistory() async {
    final db = await database;
    return await db.query('visit_history', orderBy: 'visit_time DESC');
  }

  // Offline Queue
  Future<void> queueVisit(String landmarkId, double lat, double lon) async {
    final db = await database;
    await db.insert('visit_queue', {
      'landmark_id': landmarkId,
      'lat': lat,
      'lon': lon,
    });
  }

  Future<List<Map<String, dynamic>>> getQueuedVisits() async {
    final db = await database;
    return await db.query('visit_queue');
  }

  Future<void> clearQueue() async {
    final db = await database;
    await db.delete('visit_queue');
  }
}
