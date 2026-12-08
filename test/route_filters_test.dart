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
}