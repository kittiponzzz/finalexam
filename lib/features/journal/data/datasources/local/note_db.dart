import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_exam/features/journal/data/models/note_model.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';

abstract class NoteLocalDataSource {
  Future<List<NoteModel>> getNotes();
  Future<void> addNote(NoteModel note);
  Future<void> deleteNote(String id);
  Future<void> updateNote(NoteModel note);
  Future<List<NoteModel>> searchNotes(String query);
}

class NoteLocalDataSourceImpl implements NoteLocalDataSource {
  static const String tableName = 'notes';
  Database? _database;

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('SQLite is not supported on Web. Use Hive instead.');
    }
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'notes.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        ocrText TEXT,
        imageUrls TEXT,
        summary TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    // Create index for search functionality
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_title ON $tableName(title)
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_content ON $tableName(content)
    ''');
  }

  @override
  Future<void> addNote(NoteModel note) async {
    if (kIsWeb) {
      // Skip SQLite on web - use Hive instead
      return;
    }
    final db = await database;
    await db.insert(tableName, _modelToMap(note));
  }

  @override
  Future<void> deleteNote(String id) async {
    if (kIsWeb) {
      // Skip SQLite on web - use Hive instead
      return;
    }
    final db = await database;
    await db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<NoteModel>> getNotes() async {
    if (kIsWeb) {
      // Return empty list on web - use Hive instead
      return [];
    }
    final db = await database;
    final maps = await db.query(tableName, orderBy: 'createdAt DESC');
    return maps.map((map) => _mapToModel(map)).toList();
  }

  @override
  Future<void> updateNote(NoteModel note) async {
    if (kIsWeb) {
      // Skip SQLite on web - use Hive instead
      return;
    }
    final db = await database;
    await db.update(tableName, _modelToMap(note), where: 'id = ?', whereArgs: [note.id]);
  }

  @override
  Future<List<NoteModel>> searchNotes(String query) async {
    if (kIsWeb) {
      // Return empty list on web - use Hive instead
      return [];
    }
    final db = await database;
    final maps = await db.query(
      tableName,
      where: 'title LIKE ? OR content LIKE ? OR ocrText LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => _mapToModel(map)).toList();
  }

  NoteModel _mapToModel(Map<String, dynamic> map) {
    return NoteModel.fromJson(map);
  }

  Map<String, dynamic> _modelToMap(NoteModel note) {
    return note.toJson();
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
