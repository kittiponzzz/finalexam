import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class LoggingInterceptor extends Interceptor {
  final Logger _logger = Logger();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.i(
      'REQUEST[${options.method}] => PATH: ${options.path}\n'
      'Headers: ${options.headers}\n'
      'Body: ${options.data}',
    );
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.i(
      'RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}\n'
      'Data: ${response.data}',
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e(
      'ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}\n'
      'Message: ${err.message}\n'
      'Response: ${err.response?.data}',
      error: err,
      stackTrace: err.stackTrace,
    );
    super.onError(err, handler);
  }
}

class AuthInterceptor extends Interceptor {
  // API key is passed as query parameter in LlmApiService,
  // so we don't store it here for Gemini API
  
  AuthInterceptor(String apiKey) {
    // Constructor parameter kept for compatibility
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // For Google Gemini API, key is passed as query parameter
    // Don't add Authorization header as it's not needed for Gemini
    options.headers['Content-Type'] = 'application/json';
    
    // API key is already in the query parameter from LlmApiService
    // So we don't need to add it here for Gemini
    
    super.onRequest(options, handler);
  }
}

class RetryInterceptor extends Interceptor {
  final int maxRetries;
  int _attempts = 0;

  RetryInterceptor({this.maxRetries = 3});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (_isRetryable(err) && _attempts < maxRetries) {
      _attempts++;
      Logger().w('Retrying request... Attempt $_attempts/$maxRetries');
      
      await Future.delayed(Duration(seconds: _attempts));
      return handler.resolve(await _retry(err));
    }
    _attempts = 0;
    super.onError(err, handler);
  }

  bool _isRetryable(DioException err) {
    return err.type == DioExceptionType.unknown ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionTimeout ||
        (err.response?.statusCode == 429) || // Too many requests
        (err.response?.statusCode == 503) || // Service unavailable
        (err.response?.statusCode == 502); // Bad gateway
  }

  Future<Response> _retry(DioException err) async {
    final options = err.requestOptions;
    final dio = Dio();
    return dio.request(
      options.path,
      data: options.data,
      queryParameters: options.queryParameters,
      options: Options(method: options.method),
    );
  }
}
