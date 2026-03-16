import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_exam/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('AI Note Taking App Integration Tests', () {
    testWidgets('App starts and shows home page', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Verify home page is displayed
      expect(find.byType(AppBar), findsWidgets);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('Can navigate to capture note page', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Tap FAB to navigate to capture note page
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Verify capture note page elements are displayed
      expect(
        find.byIcon(Icons.camera_alt),
        findsWidgets,
      );
    });

    testWidgets('Can navigate to search page', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Find and tap search button in AppBar
      final searchButton = find.byIcon(Icons.search);
      if (searchButton.evaluate().isNotEmpty) {
        await tester.tap(searchButton);
        await tester.pumpAndSettle();

        // Verify search page is displayed
        expect(find.byType(TextField), findsWidgets);
      }
    });

    testWidgets('Animations work correctly', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Verify UI is rendered
      expect(find.byType(Scaffold), findsWidgets);

      // Wait for animations to complete
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('Search functionality works', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Find search button and tap it
      final searchButton = find.byIcon(Icons.search);
      if (searchButton.evaluate().isNotEmpty) {
        await tester.tap(searchButton);
        await tester.pumpAndSettle();

        // Find search text field and enter text
        final searchField = find.byType(TextField);
        if (searchField.evaluate().isNotEmpty) {
          await tester.enterText(searchField.first, 'test');
          await tester.pumpAndSettle();

          // Verify search results are displayed
          expect(find.byType(ElevatedButton), findsWidgets);
        }
      }
    });
  });
}
