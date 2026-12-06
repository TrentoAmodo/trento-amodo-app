import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trento_amodo/components/map_view.dart';
import 'package:trento_amodo/screens/routes/route_search_screen.dart';
import 'package:trento_amodo/components/primary_button.dart';
import 'package:trento_amodo/screens/filters/route_filters_screen.dart';
void main() {
  testWidgets('Route search screen displays the map',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RouteSearchScreen(showTiles: false),
      ),
    );

    expect(find.byType(MapView), findsOneWidget);
  });
  testWidgets('Route search screen displays the search controls',
    (WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: RouteSearchScreen(showTiles: false),
    ),
  );

  expect(find.text('Where do you want to go?'), findsOneWidget);
  expect(find.text('Plan a walk that fits your preferences'), findsOneWidget);
  expect(find.text('Destination'), findsOneWidget);
  expect(find.text('Starting point'), findsOneWidget);
  expect(find.text('Choose route preferences'), findsOneWidget);
  expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
});
testWidgets('Search panel is at the bottom on mobile',
    (WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    const MaterialApp(
      home: RouteSearchScreen(showTiles: false),
    ),
  );

  final title = tester.getCenter(
    find.text('Where do you want to go?'),
  );

  expect(title.dy, greaterThan(422));
});

testWidgets('Search panel is at the top left on desktop',
    (WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    const MaterialApp(
      home: RouteSearchScreen(showTiles: false),
    ),
  );

  final title = tester.getCenter(
    find.text('Where do you want to go?'),
  );

  expect(title.dx, lessThan(640));
  expect(title.dy, lessThan(400));
});
testWidgets('Button is disabled when both fields are empty',
    (WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: RouteSearchScreen(showTiles: false),
    ),
  );

  final button = tester.widget<PrimaryButton>(
    find.byType(PrimaryButton),
  );

  expect(button.onPressed, isNull);
});

testWidgets('Button is disabled when only one field is filled',
    (WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: RouteSearchScreen(showTiles: false),
    ),
  );

  await tester.enterText(
    find.byType(TextField).first,
    'Piazza Duomo',
  );
  await tester.pump();

  final button = tester.widget<PrimaryButton>(
    find.byType(PrimaryButton),
  );

  expect(button.onPressed, isNull);
});

testWidgets('Button is enabled when both fields are filled',
    (WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: RouteSearchScreen(showTiles: false),
    ),
  );

  await tester.enterText(
    find.byType(TextField).first,
    'Piazza Duomo',
  );

  await tester.enterText(
    find.byType(TextField).last,
    'Trento Station',
  );

  await tester.pump();

  final button = tester.widget<PrimaryButton>(
    find.byType(PrimaryButton),
  );

  expect(button.onPressed, isNotNull);
});

testWidgets('Button is disabled when a field contains only spaces',
    (WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: RouteSearchScreen(showTiles: false),
    ),
  );

  await tester.enterText(
    find.byType(TextField).first,
    '   ',
  );

  await tester.enterText(
    find.byType(TextField).last,
    'Trento Station',
  );

  await tester.pump();

  final button = tester.widget<PrimaryButton>(
    find.byType(PrimaryButton),
  );

  expect(button.onPressed, isNull);
});

testWidgets('Button is disabled again when a field is cleared',
    (WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: RouteSearchScreen(showTiles: false),
    ),
  );

  await tester.enterText(
    find.byType(TextField).first,
    'Piazza Duomo',
  );

  await tester.enterText(
    find.byType(TextField).last,
    'Trento Station',
  );

  await tester.pump();

  await tester.enterText(
    find.byType(TextField).first,
    '',
  );

  await tester.pump();

  final button = tester.widget<PrimaryButton>(
    find.byType(PrimaryButton),
  );

  expect(button.onPressed, isNull);
});
testWidgets('Valid input opens route preferences',
    (WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: RouteSearchScreen(showTiles: false),
    ),
  );

  await tester.enterText(
    find.byType(TextField).first,
    'Piazza Duomo',
  );

  await tester.enterText(
    find.byType(TextField).last,
    'Trento Station',
  );

  await tester.pump();

  await tester.tap(find.text('Choose route preferences'));
  await tester.pumpAndSettle();

  expect(find.byType(RouteFiltersScreen), findsOneWidget);

  final screen = tester.widget<RouteFiltersScreen>(
    find.byType(RouteFiltersScreen),
  );

  expect(screen.destination, 'Piazza Duomo');
  expect(screen.startingPoint, 'Trento Station');
});
testWidgets('Input is preserved when returning from route preferences',
    (WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: RouteSearchScreen(showTiles: false),
    ),
  );

  await tester.enterText(
    find.byType(TextField).first,
    'Piazza Duomo',
  );

  await tester.enterText(
    find.byType(TextField).last,
    'Trento Station',
  );

  await tester.pump();

  await tester.tap(find.text('Choose route preferences'));
  await tester.pumpAndSettle();

  expect(find.byType(RouteFiltersScreen), findsOneWidget);

  Navigator.of(
    tester.element(find.byType(RouteFiltersScreen)),
  ).pop();

  await tester.pumpAndSettle();

  expect(find.byType(RouteSearchScreen), findsOneWidget);
  expect(find.text('Piazza Duomo'), findsOneWidget);
  expect(find.text('Trento Station'), findsOneWidget);
});
}