
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// STUDENT MODEL
class Student {
  final String id;
  final String plate;

  Student({
    required this.id,
    required this.plate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plate': plate,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as String,
      plate: map['plate'] as String,
    );
  }
}

// DATABASE HELPER
class DatabaseHelper {
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance =
      DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'wasa3ly.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE students(
            id TEXT PRIMARY KEY,
            plate TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertStudent(Student student) async {
    final db = await database;

    return await db.insert(
      'students',
      student.toMap(),
    );
  }

  Future<Student?> getStudentById(String id) async {
    final db = await database;

    final result = await db.query(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isEmpty) return null;

    return Student.fromMap(result.first);
  }

  Future<List<Student>> getAllStudents() async {
    final db = await database;

    final result = await db.query('students');

    return result.map((map) => Student.fromMap(map)).toList();
  }
}
