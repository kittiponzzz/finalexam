import 'package:flutter_exam/features/journal/domain/entities/note.dart';

abstract class NoteRepository {
  Future<List<Note>> getNotes();
  Future<void> addNote(Note note);
  Future<String> summarizeNote(String content);
  Future<String> extractTextFromImage(String imagePath);
  Future<List<Note>> searchNotes(String query);
  Future<void> deleteNote(String id);
}
