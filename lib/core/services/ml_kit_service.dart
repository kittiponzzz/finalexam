import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

abstract class MlKitService {
  Future<String> extractTextFromImage(String imagePath);
  void dispose();
}

class MlKitServiceImpl implements MlKitService {
  late final TextRecognizer _textRecognizer;

  MlKitServiceImpl() {
    _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  }

  @override
  Future<String> extractTextFromImage(String imagePath) async {
    try {
      final imageFile = File(imagePath);
      if (!imageFile.existsSync()) {
        throw Exception('Image file not found: $imagePath');
      }
      
      final inputImage = InputImage.fromFile(imageFile);
      final recognizedText = await _textRecognizer.processImage(inputImage);
      
      return recognizedText.text;
    } catch (e) {
      throw Exception('Failed to extract text: $e');
    }
  }

  @override
  void dispose() {
    _textRecognizer.close();
  }
}
