import 'package:flutter/material.dart';
// import 'package:auto_route/auto_route.dart';
import 'package:flutter_exam/features/journal/presentation/pages/home_page.dart';
import 'package:flutter_exam/features/journal/presentation/pages/capture_note_page.dart';
import 'package:flutter_exam/features/journal/presentation/pages/note_detail_page_enhanced.dart';
import 'package:flutter_exam/features/journal/presentation/pages/search_notes_page.dart';
import 'package:flutter_exam/features/journal/domain/entities/note.dart';

// part 'app_router.gr.dart'; // TODO: Uncomment after running: flutter pub run build_runner build

// @AutoRouterConfig()
// class AppRouter extends _$AppRouter {
//   @override
//   List<AutoRoute> get routes => [
//         AutoRoute(
//           page: HomeRoute.page,
//           initial: true,
//         ),
//         AutoRoute(
//           page: CaptureNoteRoute.page,
//         ),
//         AutoRoute(
//           page: SearchNotesRoute.page,
//         ),
//         AutoRoute(
//           page: NoteDetailRoute.page,
//         ),
//       ];
// }

// Simple router implementation (will be replaced by auto_route after code generation)
class AppRouter {
  static const String home = '/';
  static const String captureNote = '/capture';
  static const String searchNotes = '/search';
  static const String noteDetail = '/detail';
  
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case captureNote:
        return MaterialPageRoute(builder: (_) => const CaptureNotePage());
      case searchNotes:
        return MaterialPageRoute(builder: (_) => const SearchNotesPage());
      case noteDetail:
        final note = settings.arguments as Note?;
        return MaterialPageRoute(
          builder: (_) => NoteDetailPageEnhanced(note: note),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
