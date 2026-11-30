import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_map/flutter_map.dart';

import 'package:trento_amodo/components/map_view.dart';
import 'package:latlong2/latlong.dart';

void main() {
  testWidgets('MapView displays an interactive map', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: MapView(showTiles: false))));

    expect(find.byType(FlutterMap), findsOneWidget);
  });
  testWidgets('MapView starts at Trento', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: MapView(showTiles: false))));

    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));

    expect(map.options.initialCenter, const LatLng(46.0748, 11.1217));

    expect(map.options.initialZoom, 14);
  });
}
