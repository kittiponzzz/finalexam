import 'package:dio/dio.dart';

abstract class LlmApiService {
  Future<String> summarizeText(String text);
}

class LlmApiServiceImpl implements LlmApiService {
  final Dio dio;
  final String apiKey;
  final String baseUrl;

  LlmApiServiceImpl({
    required this.dio,
    required this.apiKey,
    this.baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent',
  });

  @override
  Future<String> summarizeText(String text) async {
    try {
      // Using Google Gemini API format
      // Check if API key is already in the baseUrl (as query param)
      final queryParams = baseUrl.contains('?key=') 
        ? <String, dynamic>{} 
        : <String, dynamic>{'key': apiKey};
      
      final response = await dio.post(
        baseUrl,
        queryParameters: queryParams,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'contents': [
            {
              'parts': [
                {
                  'text': 'Summarize the following text in key points (max 5 points):\n\n$text',
                }
              ],
            }
          ],
          'generationConfig': {
            'maxOutputTokens': 500,
            'temperature': 0.7,
          },
        },
      );

      if (response.statusCode == 200) {
        // Extract text from Gemini API response
        final content = response.data['candidates'][0]['content']['parts'][0]['text'];
        return content as String;
      } else {
        throw Exception('Failed to summarize: ${response.statusCode} - ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('API Error: ${e.message}\nResponse: ${e.response?.data}');
    } catch (e) {
      throw Exception('Error summarizing text: $e');
    }
  }
}
