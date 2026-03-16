import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

/// NOTE: We are not using code generation for Hive adapters in this repo.
/// This manual `TypeAdapter` implementation ensures Hive works on all platforms.
class NoteHiveModel {
  String id;
  String title;
  String content;
  DateTime createdAt;
  String? summary;
  List<String> imageUrls;
  String? ocrText;

  NoteHiveModel({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.summary,
    this.imageUrls = const [],
    this.ocrText,
  });
}

class NoteHiveModelAdapter extends TypeAdapter<NoteHiveModel> {
  @override
  final int typeId = 0;

  @override
  NoteHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return NoteHiveModel(
      id: fields[0] as String,
      title: fields[1] as String,
      content: fields[2] as String,
      createdAt: fields[3] as DateTime,
      summary: fields[4] as String?,
      imageUrls: (fields[5] as List).cast<String>(),
      ocrText: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, NoteHiveModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.summary)
      ..writeByte(5)
      ..write(obj.imageUrls)
      ..writeByte(6)
      ..write(obj.ocrText);
  }
}

abstract class HiveService {
  Future<void> init();
  Future<void> addNote(NoteHiveModel note);
  Future<void> updateNote(NoteHiveModel note);
  Future<void> deleteNote(String id);
  Future<NoteHiveModel?> getNote(String id);
  Future<List<NoteHiveModel>> getAllNotes();
  Future<List<NoteHiveModel>> searchNotes(String query);
  Future<void> clearAll();
}

class HiveServiceImpl implements HiveService {
  static const String notesBoxName = 'notes';
  late Box<NoteHiveModel> _notesBox;

  @override
  Future<void> init() async {
    try {
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(NoteHiveModelAdapter());
      }
      _notesBox = await Hive.openBox<NoteHiveModel>(notesBoxName);
    } catch (e) {
      // If init fails, we still want to continue but log the error.
      // This will make failures visible during development.
      debugPrint('HiveService init failed: $e');
      rethrow;
    }
  }

  @override
  Future<void> addNote(NoteHiveModel note) async {
    await _notesBox.put(note.id, note);
  }

  @override
  Future<void> updateNote(NoteHiveModel note) async {
    await _notesBox.put(note.id, note);
  }

  @override
  Future<void> deleteNote(String id) async {
    await _notesBox.delete(id);
  }

  @override
  Future<NoteHiveModel?> getNote(String id) async {
    return _notesBox.get(id);
  }

  @override
  Future<List<NoteHiveModel>> getAllNotes() async {
    return _notesBox.values.toList();
  }

  @override
  Future<List<NoteHiveModel>> searchNotes(String query) async {
    final allNotes = _notesBox.values.toList();
    return allNotes
        .where((note) =>
            note.title.toLowerCase().contains(query.toLowerCase()) ||
            note.content.toLowerCase().contains(query.toLowerCase()) ||
            (note.ocrText?.toLowerCase().contains(query.toLowerCase()) ?? false))
        .toList();
  }

  @override
  Future<void> clearAll() async {
    await _notesBox.clear();
  }
}
