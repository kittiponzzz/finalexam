import 'package:flutter_exam/features/journal/domain/repositories/note_repository.dart';

class ExtractTextFromImage {
  final NoteRepository repository;

  ExtractTextFromImage(this.repository);

  Future<String> call(String imagePath) {
    return repository.extractTextFromImage(imagePath);
  }
}
