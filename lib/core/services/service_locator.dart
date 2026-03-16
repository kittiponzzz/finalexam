import 'package:dio/dio.dart';
import 'package:flutter_exam/core/services/llm_api_service.dart';
import 'package:flutter_exam/core/services/ml_kit_service.dart';
import 'package:flutter_exam/core/services/local_storage.dart';
import 'package:flutter_exam/core/services/hive_service.dart';
import 'package:flutter_exam/core/services/dio_interceptors.dart';
import 'package:flutter_exam/features/journal/data/datasources/local/note_db.dart';
import 'package:flutter_exam/features/journal/data/datasources/remote/ai_api.dart';
import 'package:flutter_exam/features/journal/data/repositories/note_repository_impl.dart';
import 'package:flutter_exam/features/journal/domain/repositories/note_repository.dart';
import 'package:flutter_exam/features/journal/domain/usecases/add_note.dart';
import 'package:flutter_exam/features/journal/domain/usecases/extract_text_from_image.dart';
import 'package:flutter_exam/features/journal/domain/usecases/get_notes.dart';
import 'package:flutter_exam/features/journal/domain/usecases/search_notes.dart';
import 'package:flutter_exam/features/journal/domain/usecases/summarize_note.dart';
import 'package:flutter_exam/features/journal/presentation/bloc/note_bloc.dart';

/// Service Locator - Manages all dependencies
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();

  factory ServiceLocator() {
    return _instance;
  }

  ServiceLocator._internal();

  late LlmApiService _llmApiService;
  late MlKitService _mlKitService;
  late NoteLocalDataSource _localDataSource;
  late AiApiDataSource _remoteDataSource;
  late NoteRepository _noteRepository;
  late GetNotes _getNotes;
  late AddNote _addNote;
  late SummarizeNote _summarizeNote;
  late ExtractTextFromImage _extractTextFromImage;
  late SearchNotes _searchNotes;
  late NoteBloc _noteBloc;
  late LocalStorage _localStorage;
  late HiveService _hiveService;

  /// Initialize all dependencies
  Future<void> setup({
    required String llmApiKey,
    required String llmBaseUrl,
    required LocalStorage localStorage,
    required HiveService hiveService,
    bool isWeb = false,
  }) async {
    _localStorage = localStorage;
    _hiveService = hiveService;

    // Core services
    _mlKitService = MlKitServiceImpl();

    // Configure Dio with interceptors
    final dio = Dio(BaseOptions(
      baseUrl: llmBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ));

    // Add interceptors
    dio.interceptors.add(LoggingInterceptor());
    dio.interceptors.add(AuthInterceptor(llmApiKey));
    dio.interceptors.add(RetryInterceptor(maxRetries: 3));

    _llmApiService = LlmApiServiceImpl(
      dio: dio,
      apiKey: llmApiKey,
      baseUrl: llmBaseUrl,
    );

    // Data sources
    _localDataSource = NoteLocalDataSourceImpl();
    _remoteDataSource = AiApiDataSourceImpl(
      llmApiService: _llmApiService,
      mlKitService: _mlKitService,
    );

    // Repository
    _noteRepository = NoteRepositoryImpl(
      localDataSource: _localDataSource,
      remoteDataSource: _remoteDataSource,
      hiveService: _hiveService,
    );

    // Use cases
    _getNotes = GetNotes(_noteRepository);
    _addNote = AddNote(_noteRepository);
    _summarizeNote = SummarizeNote(_noteRepository);
    _extractTextFromImage = ExtractTextFromImage(_noteRepository);
    _searchNotes = SearchNotes(_noteRepository);

    // BLoC
    _noteBloc = NoteBloc(
      getNotes: _getNotes,
      addNote: _addNote,
      summarizeNote: _summarizeNote,
      extractTextFromImage: _extractTextFromImage,
      searchNotes: _searchNotes,
    );
  }

  // Getters
  NoteBloc get noteBloc => _noteBloc;
  NoteRepository get noteRepository => _noteRepository;
  GetNotes get getNotes => _getNotes;
  AddNote get addNote => _addNote;
  LocalStorage get localStorage => _localStorage;
  HiveService get hiveService => _hiveService;
}

