import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class RecognitionRecord {
  final int? id;
  final String imagePath;
  final String fruit;
  final String region;
  final String specialty;
  final double score;
  final DateTime createdAt;

  RecognitionRecord({
    this.id,
    required this.imagePath,
    required this.fruit,
    required this.region,
    required this.specialty,
    required this.score,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'imagePath': imagePath,
    'fruit': fruit,
    'region': region,
    'specialty': specialty,
    'score': score,
    'createdAt': createdAt.toIso8601String(),
  };

  factory RecognitionRecord.fromMap(Map<String, dynamic> map) =>
      RecognitionRecord(
        id: map['id'],
        imagePath: map['imagePath'],
        fruit: map['fruit'],
        region: map['region'],
        specialty: map['specialty'],
        score: map['score']?.toDouble() ?? 0.0,
        createdAt: DateTime.parse(map['createdAt']),
      );
}

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<int> insert(RecognitionRecord record) async {
    final db = await database;
    return await db.insert('recognitions', record.toMap());
  }

  Future<List<RecognitionRecord>> getAll() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recognitions',
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => RecognitionRecord.fromMap(map)).toList();
  }

  Future<Database> _initDatabase() async {
    final path = await getDatabasesPath();
    return await openDatabase(
      join(path, 'fruit_history.db'),
      version: 2, // Tăng version để cập nhật schema
      onCreate: (db, version) => db.execute('''
        CREATE TABLE recognitions(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          imagePath TEXT,
          fruit TEXT,
          region TEXT,
          specialty TEXT,
          score REAL,                   // cột mới
          createdAt TEXT
        )
      '''),
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE recognitions ADD COLUMN score REAL');
        }
      },
    );
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('recognitions');
  }
}
