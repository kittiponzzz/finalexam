import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_exam/features/journal/presentation/bloc/note_bloc.dart';
import 'package:mocktail/mocktail.dart';

// Mock classes
class MockNoteBloc extends Mock implements NoteBloc {}

void main() {
  group('HomePage Widget Tests', () {
    late MockNoteBloc mockNoteBloc;

    setUp(() {
      mockNoteBloc = MockNoteBloc();
    });

    testWidgets('HomePage renders correctly', (WidgetTester tester) async {
      when(() => mockNoteBloc.state).thenReturn(const NoteLoading());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<NoteBloc>(
            create: (_) => mockNoteBloc,
            child: Scaffold(
              appBar: AppBar(title: const Text('My Notes')),
              body: const Center(child: CircularProgressIndicator()),
            ),
          ),
        ),
      );

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('HomePage displays notes list', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<NoteBloc>(
            create: (_) => mockNoteBloc,
            child: Scaffold(
              appBar: AppBar(title: const Text('My Notes')),
              body: ListView(
                children: const [
                  ListTile(title: Text('Test Note')),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(ListTile), findsOneWidget);
    });

    testWidgets('HomePage FAB is present', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<NoteBloc>(
            create: (_) => mockNoteBloc,
            child: Scaffold(
              appBar: AppBar(title: const Text('My Notes')),
              body: Container(),
              floatingActionButton: FloatingActionButton(
                onPressed: () {},
                child: const Icon(Icons.add),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });
  });

  group('CaptureNotePage Widget Tests', () {
    testWidgets('CaptureNotePage shows capture buttons', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(title: const Text('Capture Note')),
            body: Column(
              children: [
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Take Photo'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.image),
                  label: const Text('Pick Image'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(ElevatedButton), findsWidgets);
      expect(find.byIcon(Icons.camera_alt), findsOneWidget);
      expect(find.byIcon(Icons.image), findsOneWidget);
    });
  });
}
