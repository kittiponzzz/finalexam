part of 'note_bloc.dart';

abstract class NoteEvent extends Equatable {
  const NoteEvent();

  @override
  List<Object> get props => [];
}

class FetchNotesEvent extends NoteEvent {
  const FetchNotesEvent();
}

class AddNoteEvent extends NoteEvent {
  final Note note;

  const AddNoteEvent(this.note);

  @override
  List<Object> get props => [note];
}

class SummarizeNoteEvent extends NoteEvent {
  final String content;

  const SummarizeNoteEvent(this.content);

  @override
  List<Object> get props => [content];
}

class ExtractTextFromImageEvent extends NoteEvent {
  final String imagePath;

  const ExtractTextFromImageEvent(this.imagePath);

  @override
  List<Object> get props => [imagePath];
}

class SearchNotesEvent extends NoteEvent {
  final String query;

  const SearchNotesEvent(this.query);

  @override
  List<Object> get props => [query];
}

class DeleteNoteEvent extends NoteEvent {
  final String noteId;

  const DeleteNoteEvent(this.noteId);

  @override
  List<Object> get props => [noteId];
}
