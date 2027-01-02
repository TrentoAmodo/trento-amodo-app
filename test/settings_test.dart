import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trento_amodo/main.dart';
import 'package:trento_amodo/screens/settings/feedback_screen.dart';
import 'package:trento_amodo/screens/settings/settings_screen.dart';
import 'package:trento_amodo/services/feedback_service.dart';
import 'package:trento_amodo/theme/colors.dart';
import 'package:trento_amodo/theme/theme_controller.dart';

Future<void> openSettingsFromApp(WidgetTester tester) async {
  await tester.pumpWidget(const TrentoAModo(showTiles: false));
  await tester.tap(find.text('Explore routes'));
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.settings_outlined));
  await tester.pumpAndSettle();
}

Widget feedbackApp(FeedbackService service) =>
    MaterialApp(home: FeedbackScreen(feedbackService: service));

void main() {
  tearDown(() => AppColors.use(AppPalette.dark));

  group('Settings screen', () {
    testWidgets('the gear icon opens the settings', (tester) async {
      await openSettingsFromApp(tester);

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('Reports and feedback'), findsOneWidget);
      expect(find.text('About us'), findsOneWidget);
    });

    testWidgets('changing the theme updates the whole app', (tester) async {
      await openSettingsFromApp(tester);

      final settingsScaffold = find.descendant(
        of: find.byType(SettingsScreen),
        matching: find.byType(Scaffold),
      );
      expect(
        tester.widget<Scaffold>(settingsScaffold).backgroundColor,
        AppPalette.dark.background,
      );

      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();

      expect(AppColors.isDark, isFalse);
      expect(
        tester.widget<Scaffold>(settingsScaffold).backgroundColor,
        AppPalette.light.background,
      );

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(AppColors.isDark, isTrue);
      expect(
        tester.widget<Scaffold>(settingsScaffold).backgroundColor,
        AppPalette.dark.background,
      );
    });

    testWidgets('the theme selector reflects the controller', (tester) async {
      final controller = ThemeController();
      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(themeController: controller)),
      );

      ChoiceChip chip(String label) =>
          tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));

      expect(chip('Dark').selected, isTrue);
      expect(chip('Light').selected, isFalse);

      await tester.tap(find.text('Light'));
      await tester.pump();

      expect(controller.mode, AppThemeMode.light);
      expect(chip('Light').selected, isTrue);
      expect(chip('Dark').selected, isFalse);
    });

    testWidgets('About us shows the project and the team', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SettingsScreen(themeController: ThemeController()),
        ),
      );

      await tester.tap(find.text('About us'));
      await tester.pumpAndSettle();

      expect(find.text('Our mission'), findsOneWidget);
      expect(find.textContaining('Team T55'), findsOneWidget);
    });
  });

  group('Reports and feedback', () {
    testWidgets('an empty description is rejected', (tester) async {
      var requests = 0;
      final service = FeedbackService(
        client: MockClient((request) async {
          requests++;
          return http.Response('', 200);
        }),
      );

      await tester.pumpWidget(feedbackApp(service));
      await tester.tap(find.text('Send feedback'));
      await tester.pump();

      expect(
        find.text('Please describe the problem or suggestion.'),
        findsOneWidget,
      );
      expect(requests, 0);
    });

    testWidgets('sends the selected type and description', (tester) async {
      late http.Request sent;
      final service = FeedbackService(
        baseUrl: 'https://api.test',
        client: MockClient((request) async {
          sent = request;
          return http.Response('', 201);
        }),
      );

      await tester.pumpWidget(feedbackApp(service));
      await tester.tap(find.text('Suggestion'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '  Add a dark map  ');
      await tester.tap(find.text('Send feedback'));
      await tester.pumpAndSettle();

      expect(sent.method, 'POST');
      expect(sent.url.toString(), 'https://api.test/Feedback');
      expect(jsonDecode(sent.body), {
        'type': 'Suggestion',
        'description': 'Add a dark map',
      });
      expect(
        find.text('Thank you! Your feedback has been sent.'),
        findsOneWidget,
      );
    });

    testWidgets('a failed submission can be retried', (tester) async {
      final service = FeedbackService(
        client: MockClient((request) async => http.Response('', 500)),
      );

      await tester.pumpWidget(feedbackApp(service));
      await tester.enterText(find.byType(TextField), 'The map does not load');
      await tester.tap(find.text('Send feedback'));
      await tester.pumpAndSettle();

      expect(
        find.text('Feedback could not be sent. Please try again.'),
        findsOneWidget,
      );
      expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton))
          .onPressed, isNotNull);
      expect(find.text('The map does not load'), findsOneWidget);
    });
  });
}
