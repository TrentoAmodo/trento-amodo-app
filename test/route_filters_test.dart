import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trento_amodo/screens/filters/route_filters_screen.dart';

void main() {
  testWidgets('Route filters screen displays the main controls',
      (WidgetTester tester) async {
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
    testWidgets('Balanced is selected by default',
      (WidgetTester tester) async {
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

  testWidgets('User can change route priority',
      (WidgetTester tester) async {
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
}