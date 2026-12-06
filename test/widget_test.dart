import 'package:flutter_test/flutter_test.dart';
import 'package:trento_amodo/main.dart';
import 'package:trento_amodo/screens/routes/route_search_screen.dart';

void main() {
  testWidgets('Welcome screen displays the app title and explore button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TrentoAModo());

    expect(find.text('TrentoAModo'), findsOneWidget);
    expect(find.text('Trento, your way.'), findsOneWidget);
    expect(find.text('Explore routes'), findsOneWidget);
  });

  testWidgets('Explore routes opens the route search screen',
    (WidgetTester tester) async {
  await tester.pumpWidget(const TrentoAModo(showTiles: false));

  await tester.tap(find.text('Explore routes'));
  await tester.pumpAndSettle();

  expect(find.byType(RouteSearchScreen), findsOneWidget);
});
}