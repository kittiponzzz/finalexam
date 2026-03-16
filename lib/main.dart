import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:flutter_exam/core/services/service_locator.dart';
import 'package:flutter_exam/core/services/local_storage.dart';
import 'package:flutter_exam/core/services/hive_service.dart';
import 'package:flutter_exam/features/journal/presentation/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// 🔹 FIX 1 : initialize sqlite สำหรับ desktop
  if (!kIsWeb) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  /// 🔹 Load .env
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    print("Warning: .env not found");
  }

  /// 🔹 FIX 2 : initialize Hive
  await Hive.initFlutter();

  final hiveService = HiveServiceImpl();
  await hiveService.init();

  /// 🔹 SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final localStorage = LocalStorageImpl(prefs);

  /// 🔹 LLM API config
  final llmApiKey = dotenv.env['LLM_API_KEY'] ?? '';
  final llmBaseUrl = dotenv.env['LLM_BASE_URL'] ?? '';

  /// 🔹 Setup ServiceLocator
  await ServiceLocator().setup(
    llmApiKey: llmApiKey,
    llmBaseUrl: llmBaseUrl,
    localStorage: localStorage,
    hiveService: hiveService,
    isWeb: kIsWeb,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ServiceLocator().noteBloc,
      child: MaterialApp(
        title: 'AI Note Taking App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
          appBarTheme: AppBarTheme(
            elevation: 0,
            centerTitle: true,
            backgroundColor: Colors.blue[700],
            foregroundColor: Colors.white,
          ),
        ),
        home: const HomePage(),
      ),
    );
  }
}