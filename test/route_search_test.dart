import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trento_amodo/components/map_view.dart';
import 'package:trento_amodo/screens/routes/route_search_screen.dart';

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
}