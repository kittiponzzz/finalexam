import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_exam/features/journal/domain/entities/note.dart';
import 'package:flutter_exam/features/journal/domain/usecases/add_note.dart';
import 'package:flutter_exam/features/journal/domain/usecases/extract_text_from_image.dart';
import 'package:flutter_exam/features/journal/domain/usecases/get_notes.dart';
import 'package:flutter_exam/features/journal/domain/usecases/search_notes.dart';
import 'package:flutter_exam/features/journal/domain/usecases/summarize_note.dart';
import 'package:flutter_exam/features/journal/presentation/bloc/note_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Mock classes
class MockGetNotes extends Mock implements GetNotes {}

class MockAddNote extends Mock implements AddNote {}

class MockSummarizeNote extends Mock implements SummarizeNote {}

class MockExtractTextFromImage extends Mock
    implements ExtractTextFromImage {}

class MockSearchNotes extends Mock implements SearchNotes {}

void main() {
  late MockGetNotes mockGetNotes;
  late MockAddNote mockAddNote;
  late MockSummarizeNote mockSummarizeNote;
  late MockExtractTextFromImage mockExtractTextFromImage;
  late MockSearchNotes mockSearchNotes;
  late NoteBloc noteBloc;

  setUp(() {
    mockGetNotes = MockGetNotes();
    mockAddNote = MockAddNote();
    mockSummarizeNote = MockSummarizeNote();
    mockExtractTextFromImage = MockExtractTextFromImage();
    mockSearchNotes = MockSearchNotes();

    noteBloc = NoteBloc(
      getNotes: mockGetNotes,
      addNote: mockAddNote,
      summarizeNote: mockSummarizeNote,
      extractTextFromImage: mockExtractTextFromImage,
      searchNotes: mockSearchNotes,
    );
  });

  tearDown(() {
    noteBloc.close();
  });

  group('NoteBloc - FetchNotesEvent', () {
    blocTest<NoteBloc, NoteState>(
      'emits [NoteLoading, NotesLoaded] when FetchNotesEvent is added',
      setUp: () {
        final tNotes = [
          Note(
            id: '1',
            title: 'Test Note',
            content: 'Test Content',
            createdAt: DateTime.now(),
          ),
        ];

        when(() => mockGetNotes()).thenAnswer((_) async => tNotes);
      },
      build: () => noteBloc,
      act: (bloc) => bloc.add(const FetchNotesEvent()),
      expect: () => [
        const NoteLoading(),
        isA<NotesLoaded>(),
      ],
    );

    blocTest<NoteBloc, NoteState>(
      'emits [NoteLoading, NoteError] when FetchNotesEvent fails',
      setUp: () {
        when(() => mockGetNotes())
            .thenThrow(Exception('Failed to fetch'));
      },
      build: () => noteBloc,
      act: (bloc) => bloc.add(const FetchNotesEvent()),
      expect: () => [
        const NoteLoading(),
        isA<NoteError>(),
      ],
    );
  });

  group('NoteBloc - SearchNotesEvent', () {
    blocTest<NoteBloc, NoteState>(
      'emits [NoteLoading, NotesSearched] when SearchNotesEvent is added',
      setUp: () {
        final tNotes = [
          Note(
            id: '1',
            title: 'Flutter',
            content: 'Flutter Content',
            createdAt: DateTime.now(),
          ),
        ];

        when(() => mockSearchNotes('Flutter'))
            .thenAnswer((_) async => tNotes);
      },
      build: () => noteBloc,
      act: (bloc) => bloc.add(const SearchNotesEvent('Flutter')),
      expect: () => [
        const NoteLoading(),
        isA<NotesSearched>(),
      ],
    );
  });

  group('NoteBloc - SummarizeNoteEvent', () {
    blocTest<NoteBloc, NoteState>(
      'emits [NoteLoading, NoteSummarized] when SummarizeNoteEvent is added',
      setUp: () {
        when(() => mockSummarizeNote('Test content'))
            .thenAnswer((_) async => 'Summary');
      },
      build: () => noteBloc,
      act: (bloc) => bloc.add(const SummarizeNoteEvent('Test content')),
      expect: () => [
        const NoteLoading(),
        isA<NoteSummarized>(),
      ],
    );
  });
}
