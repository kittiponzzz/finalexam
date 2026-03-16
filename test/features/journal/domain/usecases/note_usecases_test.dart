import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_exam/features/journal/domain/entities/note.dart';
import 'package:flutter_exam/features/journal/domain/repositories/note_repository.dart';
import 'package:flutter_exam/features/journal/domain/usecases/add_note.dart';
import 'package:flutter_exam/features/journal/domain/usecases/get_notes.dart';
import 'package:flutter_exam/features/journal/domain/usecases/search_notes.dart';
import 'package:mocktail/mocktail.dart';

// Mock repository
class MockNoteRepository extends Mock implements NoteRepository {}

void main() {
  late MockNoteRepository mockNoteRepository;

  setUp(() {
    mockNoteRepository = MockNoteRepository();
  });

  group('GetNotes Usecase', () {
    test('should get all notes from repository', () async {
      final getNotes = GetNotes(mockNoteRepository);
      
      final tNotes = [
        Note(
          id: '1',
          title: 'Test Note',
          content: 'Test Content',
          createdAt: DateTime.now(),
        ),
      ];

      when(() => mockNoteRepository.getNotes()).thenAnswer(
        (_) async => tNotes,
      );

      final result = await getNotes();

      expect(result, tNotes);
      verify(() => mockNoteRepository.getNotes()).called(1);
    });

    test('should throw exception when repository fails', () async {
      final getNotes = GetNotes(mockNoteRepository);

      when(() => mockNoteRepository.getNotes())
          .thenThrow(Exception('Failed to fetch notes'));

      expect(
        () => getNotes(),
        throwsException,
      );
    });
  });

  group('AddNote Usecase', () {
    test('should add note to repository', () async {
      final addNote = AddNote(mockNoteRepository);
      
      final tNote = Note(
        id: '1',
        title: 'New Note',
        content: 'New Content',
        createdAt: DateTime.now(),
      );

      when(() => mockNoteRepository.addNote(any())).thenAnswer(
        (_) async {},
      );

      await addNote(tNote);

      verify(() => mockNoteRepository.addNote(tNote)).called(1);
    });
  });

  group('SearchNotes Usecase', () {
    test('should search notes from repository', () async {
      final searchNotes = SearchNotes(mockNoteRepository);
      
      final tNotes = [
        Note(
          id: '1',
          title: 'Flutter Notes',
          content: 'Content about Flutter',
          createdAt: DateTime.now(),
        ),
      ];

      when(() => mockNoteRepository.searchNotes('Flutter'))
          .thenAnswer((_) async => tNotes);

      final result = await searchNotes('Flutter');

      expect(result, tNotes);
      verify(() => mockNoteRepository.searchNotes('Flutter')).called(1);
    });
  });
}
