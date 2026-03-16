part of 'note_bloc.dart';

abstract class NoteState extends Equatable {
  const NoteState();

  @override
  List<Object> get props => [];
}

class NoteInitial extends NoteState {
  const NoteInitial();
}

class NoteLoading extends NoteState {
  const NoteLoading();
}

class NotesLoaded extends NoteState {
  final List<Note> notes;

  const NotesLoaded(this.notes);

  @override
  List<Object> get props => [notes];
}

class NoteAdded extends NoteState {
  const NoteAdded();
}

class NoteSummarized extends NoteState {
  final String summary;

  const NoteSummarized(this.summary);

  @override
  List<Object> get props => [summary];
}

class TextExtracted extends NoteState {
  final String extractedText;

  const TextExtracted(this.extractedText);

  @override
  List<Object> get props => [extractedText];
}

class NotesSearched extends NoteState {
  final List<Note> searchResults;

  const NotesSearched(this.searchResults);

  @override
  List<Object> get props => [searchResults];
}

class NoteDeleted extends NoteState {
  const NoteDeleted();
}

class NoteError extends NoteState {
  final String message;

  const NoteError(this.message);

  @override
  List<Object> get props => [message];
}
