import 'package:flutter/foundation.dart';
import 'package:flutter_exam/features/journal/domain/entities/note.dart';
import 'package:flutter_exam/features/journal/domain/repositories/note_repository.dart';
import 'package:flutter_exam/features/journal/data/datasources/local/note_db.dart';
import 'package:flutter_exam/features/journal/data/datasources/remote/ai_api.dart';
import 'package:flutter_exam/features/journal/data/models/note_model.dart';
import 'package:flutter_exam/core/services/hive_service.dart';

class NoteRepositoryImpl implements NoteRepository {
  final NoteLocalDataSource localDataSource;
  final AiApiDataSource remoteDataSource;
  final HiveService hiveService;

  NoteRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.hiveService,
  });

  NoteHiveModel _toHive(Note note) {
    return NoteHiveModel(
      id: note.id,
      title: note.title,
      content: note.content,
      createdAt: note.createdAt,
      summary: note.summary,
      imageUrls: note.imageUrls,
      ocrText: note.ocrText,
    );
  }

  Note _fromHive(NoteHiveModel hiveModel) {
    return Note(
      id: hiveModel.id,
      title: hiveModel.title,
      content: hiveModel.content,
      createdAt: hiveModel.createdAt,
      summary: hiveModel.summary,
      imageUrls: hiveModel.imageUrls,
      ocrText: hiveModel.ocrText,
    );
  }

  @override
  Future<void> addNote(Note note) async {
    if (kIsWeb) {
      final hiveModel = _toHive(note);
      await hiveService.addNote(hiveModel);
      return;
    }

    final noteModel = NoteModel.fromEntity(note);
    await localDataSource.addNote(noteModel);
  }

  @override
  Future<void> deleteNote(String id) async {
    if (kIsWeb) {
      await hiveService.deleteNote(id);
      return;
    }
    await localDataSource.deleteNote(id);
  }

  @override
  Future<String> extractTextFromImage(String imagePath) async {
    return await remoteDataSource.extractTextFromImage(imagePath);
  }

  @override
  Future<List<Note>> getNotes() async {
    if (kIsWeb) {
      final hiveNotes = await hiveService.getAllNotes();
      return hiveNotes.map(_fromHive).toList();
    }
    return await localDataSource.getNotes();
  }

  @override
  Future<List<Note>> searchNotes(String query) async {
    if (kIsWeb) {
      final hiveNotes = await hiveService.searchNotes(query);
      return hiveNotes.map(_fromHive).toList();
    }
    return await localDataSource.searchNotes(query);
  }

  @override
  Future<String> summarizeNote(String content) async {
    return await remoteDataSource.summarizeText(content);
  }
}
