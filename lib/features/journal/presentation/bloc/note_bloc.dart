import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_exam/features/journal/domain/entities/note.dart';
import 'package:flutter_exam/features/journal/domain/usecases/add_note.dart';
import 'package:flutter_exam/features/journal/domain/usecases/extract_text_from_image.dart';
import 'package:flutter_exam/features/journal/domain/usecases/get_notes.dart';
import 'package:flutter_exam/features/journal/domain/usecases/search_notes.dart';
import 'package:flutter_exam/features/journal/domain/usecases/summarize_note.dart';

part 'note_event.dart';
part 'note_state.dart';

class NoteBloc extends Bloc<NoteEvent, NoteState> {
  final GetNotes getNotes;
  final AddNote addNote;
  final SummarizeNote summarizeNote;
  final ExtractTextFromImage extractTextFromImage;
  final SearchNotes searchNotes;

  NoteBloc({
    required this.getNotes,
    required this.addNote,
    required this.summarizeNote,
    required this.extractTextFromImage,
    required this.searchNotes,
  }) : super(const NoteInitial()) {
    on<FetchNotesEvent>(_onFetchNotes);
    on<AddNoteEvent>(_onAddNote);
    on<SummarizeNoteEvent>(_onSummarizeNote);
    on<ExtractTextFromImageEvent>(_onExtractText);
    on<SearchNotesEvent>(_onSearchNotes);
    on<DeleteNoteEvent>(_onDeleteNote);
  }

  Future<void> _onFetchNotes(
    FetchNotesEvent event,
    Emitter<NoteState> emit,
  ) async {
    emit(const NoteLoading());
    try {
      final notes = await getNotes();
      emit(NotesLoaded(notes));
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }

  Future<void> _onAddNote(
    AddNoteEvent event,
    Emitter<NoteState> emit,
  ) async {
    emit(const NoteLoading());
    try {
      await addNote(event.note);
      emit(const NoteAdded());
      // Fetch updated notes list
      final notes = await getNotes();
      emit(NotesLoaded(notes));
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }

  Future<void> _onSummarizeNote(
    SummarizeNoteEvent event,
    Emitter<NoteState> emit,
  ) async {
    emit(const NoteLoading());
    try {
      final summary = await summarizeNote(event.content);
      emit(NoteSummarized(summary));
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }

  Future<void> _onExtractText(
    ExtractTextFromImageEvent event,
    Emitter<NoteState> emit,
  ) async {
    emit(const NoteLoading());
    try {
      final extractedText = await extractTextFromImage(event.imagePath);
      emit(TextExtracted(extractedText));
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }

  Future<void> _onSearchNotes(
    SearchNotesEvent event,
    Emitter<NoteState> emit,
  ) async {
    emit(const NoteLoading());
    try {
      final results = await searchNotes(event.query);
      emit(NotesSearched(results));
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }

  Future<void> _onDeleteNote(
    DeleteNoteEvent event,
    Emitter<NoteState> emit,
  ) async {
    try {
      // Delete note logic would be in the repository
      emit(const NoteDeleted());
      // Fetch updated notes list
      final notes = await getNotes();
      emit(NotesLoaded(notes));
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }
}
