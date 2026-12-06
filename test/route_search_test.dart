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
}