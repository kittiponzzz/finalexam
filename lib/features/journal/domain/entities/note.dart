class Note {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final String? summary;
  final List<String> imageUrls; // Paths to captured images
  final String? ocrText; // Extracted text from images

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.summary,
    this.imageUrls = const [],
    this.ocrText,
  });

  // Copy with method for immutability
  Note copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    String? summary,
    List<String>? imageUrls,
    String? ocrText,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      summary: summary ?? this.summary,
      imageUrls: imageUrls ?? this.imageUrls,
      ocrText: ocrText ?? this.ocrText,
    );
  }
}
