import 'package:flutter_exam/core/services/llm_api_service.dart';
import 'package:flutter_exam/core/services/ml_kit_service.dart';

abstract class AiApiDataSource {
  Future<String> summarizeText(String text);
  Future<String> extractTextFromImage(String imagePath);
}

class AiApiDataSourceImpl implements AiApiDataSource {
  final LlmApiService llmApiService;
  final MlKitService mlKitService;

  AiApiDataSourceImpl({
    required this.llmApiService,
    required this.mlKitService,
  });

  @override
  Future<String> extractTextFromImage(String imagePath) async {
    return await mlKitService.extractTextFromImage(imagePath);
  }

  @override
  Future<String> summarizeText(String text) async {
    return await llmApiService.summarizeText(text);
  }
}
