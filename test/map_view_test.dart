import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_map/flutter_map.dart';

import 'package:trento_amodo/components/map_view.dart';
import 'package:latlong2/latlong.dart';

void main() {
  testWidgets('MapView displays an interactive map', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MapView(showTiles: false))),
    );

    expect(find.byType(FlutterMap), findsOneWidget);
  });
  testWidgets('MapView starts at Trento', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MapView(showTiles: false))),
    );

    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));

    expect(map.options.initialCenter, const LatLng(46.0748, 11.1217));

    expect(map.options.initialZoom, 14);
  });
  testWidgets('MapView displays location markers', (tester) async {
    final marker = Marker(
      point: const LatLng(46.0748, 11.1217),
      child: const Icon(Icons.location_on),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: MapView(showTiles: false, markers: [marker])),
      ),
    );

    expect(find.byType(MarkerLayer), findsOneWidget);
    expect(find.byIcon(Icons.location_on), findsOneWidget);
  });

  testWidgets('MapView displays a walking route', (tester) async {
    final route = Polyline(
      points: const [LatLng(46.0748, 11.1217), LatLng(46.0685, 11.1210)],
      color: const Color(0xFFF4C542),
      strokeWidth: 5,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: MapView(showTiles: false, polylines: [route])),
      ),
    );

    expect(find.byType(PolylineLayer), findsOneWidget);
  });
}
