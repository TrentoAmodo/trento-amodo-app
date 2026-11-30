import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_map/flutter_map.dart';

import '../lib/components/map_view.dart';

void main() {
  testWidgets('MapView displays an interactive map', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MapView(),
        ),
      ),
    );

    expect(find.byType(FlutterMap), findsOneWidget);
  });
}