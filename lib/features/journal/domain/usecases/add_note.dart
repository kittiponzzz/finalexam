import 'package:flutter_exam/features/journal/domain/entities/note.dart';
import 'package:flutter_exam/features/journal/domain/repositories/note_repository.dart';

class AddNote {
  final NoteRepository repository;

  AddNote(this.repository);

  Future<void> call(Note note) {
    return repository.addNote(note);
  }
}
