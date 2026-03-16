// import 'dart:io';
// import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_exam/features/journal/domain/entities/note.dart';
import 'package:flutter_exam/features/journal/presentation/bloc/note_bloc.dart';
import 'package:uuid/uuid.dart';

// @RoutePage() // TODO: Uncomment for auto_route
class CaptureNotePage extends StatefulWidget {
  const CaptureNotePage({super.key});

  @override
  State<CaptureNotePage> createState() => _CaptureNotePageState();
}

class _CaptureNotePageState extends State<CaptureNotePage> {
  final ImagePicker _picker = ImagePicker();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final List<String> _imagePathsForNotes = []; // Store paths for note saving
  final List<Uint8List> _imageBytes = []; // Store bytes for display
  String? _extractedText;
  bool _isProcessing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _captureImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        // Read bytes immediately
        final bytes = await image.readAsBytes();
        
        setState(() {
          _imagePathsForNotes.add(image.path);
          _imageBytes.add(bytes);
          _isProcessing = true;
        });

        // Extract text from the captured image
        if (mounted) {
          context.read<NoteBloc>().add(ExtractTextFromImageEvent(image.path));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error capturing image: $e')),
      );
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        // Read bytes immediately
        final bytes = await image.readAsBytes();
        
        setState(() {
          _imagePathsForNotes.add(image.path);
          _imageBytes.add(bytes);
          _isProcessing = true;
        });

        // Extract text from the picked image
        if (mounted) {
          context.read<NoteBloc>().add(ExtractTextFromImageEvent(image.path));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  void _onSaveNote() {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    final note = Note(
      id: const Uuid().v4(),
      title: _titleController.text,
      content: _contentController.text,
      createdAt: DateTime.now(),
      imageUrls: _imagePathsForNotes,
      ocrText: _extractedText,
    );

    context.read<NoteBloc>().add(AddNoteEvent(note));
    Navigator.pop(context, true);
  }

  void _removeImage(int index) {
    setState(() {
      _imagePathsForNotes.removeAt(index);
      _imageBytes.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture Note'),
      ),
      body: BlocListener<NoteBloc, NoteState>(
        listener: (context, state) {
          if (state is TextExtracted) {
            setState(() {
              _extractedText = state.extractedText;
              _contentController.text = state.extractedText;
              _isProcessing = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Text extracted successfully')),
            );
          } else if (state is NoteError) {
            setState(() {
              _isProcessing = false;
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
              // Title input
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Note Title',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
              ),
              const SizedBox(height: 16),

              // Captured images display
              if (_imageBytes.isNotEmpty) ...[
                const Text('Captured Images:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _imageBytes.length,
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(
                                _imageBytes[index],
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 8,
                            child: GestureDetector(
                              onTap: () => _removeImage(index),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(4),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Image capture buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _captureImage,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Take Photo'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.image),
                      label: const Text('Pick Image'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Extracted text status
              if (_isProcessing)
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 8),
                      Text('Extracting text from image...'),
                    ],
                  ),
                ),

              // Content input
              const SizedBox(height: 8),
              TextField(
                controller: _contentController,
                decoration: InputDecoration(
                  hintText: 'Note Content ${_extractedText != null ? '(Auto-filled from image)' : ''}',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.description),
                ),
                maxLines: 6,
              ),
              const SizedBox(height: 16),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isProcessing ? null : _onSaveNote,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Note'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
