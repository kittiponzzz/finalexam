// import 'dart:io';
// import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_exam/features/journal/domain/entities/note.dart';
import 'package:flutter_exam/features/journal/presentation/bloc/note_bloc.dart';
import 'package:flutter_exam/core/utils/image_loader.dart';

// @RoutePage() // TODO: Uncomment for auto_route
class NoteDetailPageEnhanced extends StatefulWidget {
  final Note? note;

  const NoteDetailPageEnhanced({super.key, this.note});

  @override
  State<NoteDetailPageEnhanced> createState() => _NoteDetailPageEnhancedState();
}

class _NoteDetailPageEnhancedState extends State<NoteDetailPageEnhanced> {
  String? _summary;
  bool _isLoading = false;

  void _onSummarize() {
    if (widget.note == null) return;
    setState(() {
      _isLoading = true;
    });
    context.read<NoteBloc>().add(SummarizeNoteEvent(widget.note!.content));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.note == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Note')),
        body: const Center(child: Text('No note selected')),
      );
    }

    final note = widget.note!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(note.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Note'),
                  content: const Text('Are you sure you want to delete this note?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        context.read<NoteBloc>().add(DeleteNoteEvent(note.id));
                        Navigator.pop(context); // Close dialog
                        Navigator.pop(context); // Close note detail
                      },
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: BlocListener<NoteBloc, NoteState>(
        listener: (context, state) {
          if (state is NoteSummarized) {
            setState(() {
              _summary = state.summary;
              _isLoading = false;
            });
          } else if (state is NoteError) {
            setState(() {
              _isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${state.message}')),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                note.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),

              // Date and metadata
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${note.createdAt.day}/${note.createdAt.month}/${note.createdAt.year} at ${note.createdAt.hour}:${note.createdAt.minute.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const Divider(height: 24),

              // Images section
              if (note.imageUrls.isNotEmpty) ...[
                Text(
                  'Captured Images',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 150,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: note.imageUrls.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: CrossPlatformImage(
                          imagePath: note.imageUrls[index],
                          width: 150,
                          fit: BoxFit.cover,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // OCR Text section
              if (note.ocrText != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                            Icon(Icons.text_fields, color: Colors.blue[700]),
                          const SizedBox(width: 8),
                          Text(
                            'Extracted Text (OCR)',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(note.ocrText!),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Content
              Text(
                'Note Content',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              SelectableText(
                note.content,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              // Summarize button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _onSummarize,
                  icon: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.summarize),
                  label: const Text('Summarize with AI'),
                ),
              ),

              // Summary section
              if (_summary != null) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lightbulb, color: Colors.green[700]),
                          const SizedBox(width: 8),
                          Text(
                            'AI Summary',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        _summary!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
