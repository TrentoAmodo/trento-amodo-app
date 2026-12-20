import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trento_amodo/screens/filters/route_filters_screen.dart';
import 'package:trento_amodo/screens/routes/route_comparison_screen.dart';
import 'package:trento_amodo/screens/routes/route_search_screen.dart';
import 'package:trento_amodo/services/address_service.dart';

AddressService fakeAddressService() {
  return AddressService(
    client: MockClient((request) async {
      final query = request.url.queryParameters['q'] ?? 'Trento';
      return http.Response(
        jsonEncode([
          {
            'label': '$query, Trento',
            'latitude': 46.067,
            'longitude': 11.121,
            'matchType': 'Exact',
            'score': 1.0,
          },
        ]),
        200,
        headers: {'content-type': 'application/json'},
      );
    }),
  );
}

Future<void> enterAndSelect(
  WidgetTester tester,
  Finder field,
  String query,
) async {
  await tester.enterText(field, query);
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pumpAndSettle();
  await tester.tap(find.text('$query, Trento').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Route filters screen displays the main controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    expect(find.text('Route filters'), findsOneWidget);
    expect(find.text('Fastest'), findsOneWidget);
    expect(find.text('Balanced'), findsOneWidget);
    expect(find.text('Comfort'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);
    expect(find.text('Compare routes'), findsOneWidget);
  });

  testWidgets('Balanced is selected by default', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    final balanced = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Balanced'),
    );

    expect(balanced.selected, isTrue);
  });

  testWidgets('User can change route priority', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    await tester.tap(find.text('Comfort'));
    await tester.pumpAndSettle();

    final comfort = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Comfort'),
    );

    final balanced = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Balanced'),
    );

    expect(comfort.selected, isTrue);
    expect(balanced.selected, isFalse);
  });

  testWidgets('Route preferences are displayed', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    expect(find.text('Brighter'), findsOneWidget);
    expect(find.text('Quieter'), findsOneWidget);
    expect(find.text('More shade'), findsOneWidget);
    expect(find.text('Safer'), findsOneWidget);
    expect(find.text('Avoid steep slopes'), findsOneWidget);
    expect(find.text('Step-free routes'), findsOneWidget);
  });

  testWidgets('User can select multiple preferences', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    await tester.tap(find.text('Brighter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quieter'));
    await tester.pumpAndSettle();

    final brighter = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Brighter'),
    );

    final quieter = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Quieter'),
    );

    expect(brighter.value, isTrue);
    expect(quieter.value, isTrue);
  });

  testWidgets('User can deselect a preference independently', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    await tester.tap(find.text('Brighter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quieter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Brighter'));
    await tester.pumpAndSettle();

    final brighter = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Brighter'),
    );

    final quieter = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Quieter'),
    );

    expect(brighter.value, isFalse);
    expect(quieter.value, isTrue);
  });

  testWidgets('Reset restores default route filters', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    await tester.tap(find.text('Comfort'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Brighter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quieter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    final balanced = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Balanced'),
    );

    expect(balanced.selected, isTrue);

    expect(find.byType(SwitchListTile), findsNWidgets(6));
    final preferences = tester.widgetList<SwitchListTile>(
      find.byType(SwitchListTile),
    );

    for (final preference in preferences) {
      expect(preference.value, isFalse);
    }
  });

  testWidgets('Closing route filters preserves route search input', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RouteSearchScreen(
          showTiles: false,
          addressService: fakeAddressService(),
        ),
      ),
    );

    await enterAndSelect(tester, find.byType(TextField).at(0), 'Piazza Duomo');
    await enterAndSelect(
      tester,
      find.byType(TextField).at(1),
      'Trento Station',
    );

    await tester.tap(find.text('Choose route preferences'));
    await tester.pumpAndSettle();

    expect(find.byType(RouteFiltersScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.byType(RouteSearchScreen), findsOneWidget);
    expect(find.text('Piazza Duomo, Trento'), findsOneWidget);
    expect(find.text('Trento Station, Trento'), findsOneWidget);
  });

  testWidgets('Compare routes passes selected route configuration', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    await tester.tap(find.text('Comfort'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Brighter'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('More shade'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('More shade'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Compare routes'));
    await tester.pumpAndSettle();

    expect(find.byType(RouteComparisonScreen), findsOneWidget);

    final screen = tester.widget<RouteComparisonScreen>(
      find.byType(RouteComparisonScreen),
    );

    expect(screen.configuration.startingPoint, 'Trento Station');
    expect(screen.configuration.destination, 'Piazza Duomo');
    expect(screen.configuration.priority, 'Comfort');
    expect(
      screen.configuration.preferences,
      unorderedEquals(['Brighter', 'Shadier']),
    );
  });

  testWidgets('Compare routes supports default filters', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    await tester.tap(find.text('Compare routes'));
    await tester.pumpAndSettle();

    final screen = tester.widget<RouteComparisonScreen>(
      find.byType(RouteComparisonScreen),
    );

    expect(screen.configuration.priority, 'Balanced');
    expect(screen.configuration.preferences, isEmpty);
  });

  testWidgets('Route preferences have switches and descriptions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    expect(find.byType(SwitchListTile), findsNWidgets(6));

    expect(
      find.text('Prefer streets with mapped street lights'),
      findsOneWidget,
    );

    expect(find.text('Prefer routes with less traffic noise'), findsOneWidget);

    final preferences = tester.widgetList<SwitchListTile>(
      find.byType(SwitchListTile),
    );

    for (final preference in preferences) {
      expect(preference.value, isFalse);
    }
  });

  testWidgets('Balanced priority shows its description', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    expect(
      find.text('Balances walking time and your selected preferences.'),
      findsOneWidget,
    );
  });

  testWidgets('Priority description updates when selection changes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    await tester.tap(find.text('Fastest'));
    await tester.pumpAndSettle();

    expect(find.text('Prioritizes a shorter walking time.'), findsOneWidget);

    await tester.tap(find.text('Comfort'));
    await tester.pumpAndSettle();

    expect(
      find.text('Gives more weight to your selected preferences.'),
      findsOneWidget,
    );
  });

  testWidgets('Desktop displays preferences in two columns', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));

    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    final brighter = tester.getTopLeft(
      find.widgetWithText(SwitchListTile, 'Brighter'),
    );

    final quieter = tester.getTopLeft(
      find.widgetWithText(SwitchListTile, 'Quieter'),
    );

    expect(brighter.dy, equals(quieter.dy));
    expect(quieter.dx, greaterThan(brighter.dx));
  });

  testWidgets('Mobile displays preferences in one column', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));

    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        home: RouteFiltersScreen(
          destination: 'Piazza Duomo',
          startingPoint: 'Trento Station',
        ),
      ),
    );

    final brighter = tester.getTopLeft(
      find.widgetWithText(SwitchListTile, 'Brighter'),
    );

    final quieter = tester.getTopLeft(
      find.widgetWithText(SwitchListTile, 'Quieter'),
    );

    expect(brighter.dx, equals(quieter.dx));
    expect(quieter.dy, greaterThan(brighter.dy));
    expect(tester.takeException(), isNull);
  });
}
