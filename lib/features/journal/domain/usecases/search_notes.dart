import 'package:flutter_exam/features/journal/domain/entities/note.dart';
import 'package:flutter_exam/features/journal/domain/repositories/note_repository.dart';

class SearchNotes {
  final NoteRepository repository;

  SearchNotes(this.repository);

  Future<List<Note>> call(String query) {
    return repository.searchNotes(query);
  }
}
