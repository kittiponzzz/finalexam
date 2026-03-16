import 'package:flutter_exam/features/journal/domain/repositories/note_repository.dart';

class SummarizeNote {
  final NoteRepository repository;

  SummarizeNote(this.repository);

  Future<String> call(String content) {
    return repository.summarizeNote(content);
  }
}
