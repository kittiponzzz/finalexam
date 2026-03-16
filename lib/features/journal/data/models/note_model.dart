import 'package:flutter_exam/features/journal/domain/entities/note.dart';

class NoteModel extends Note {
  NoteModel({
    required super.id,
    required super.title,
    required super.content,
    required super.createdAt,
    super.summary,
    super.imageUrls,
    super.ocrText,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      summary: json['summary'] as String?,
      imageUrls: List<String>.from(json['imageUrls'] as List? ?? []),
      ocrText: json['ocrText'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'summary': summary,
      'imageUrls': imageUrls,
      'ocrText': ocrText,
    };
  }

  factory NoteModel.fromEntity(Note note) {
    return NoteModel(
      id: note.id,
      title: note.title,
      content: note.content,
      createdAt: note.createdAt,
      summary: note.summary,
      imageUrls: note.imageUrls,
      ocrText: note.ocrText,
    );
  }
}
