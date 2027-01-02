import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trento_amodo/components/map_view.dart';
import 'package:trento_amodo/components/primary_button.dart';
import 'package:trento_amodo/screens/navigation/location_permission_screen.dart';
import 'package:trento_amodo/screens/routes/route_search_screen.dart';
import 'package:trento_amodo/screens/filters/route_filters_screen.dart';
import 'package:trento_amodo/services/address_service.dart';
import 'package:trento_amodo/services/location_service.dart';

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
  testWidgets('Route search screen displays the map and search controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: RouteSearchScreen(showTiles: false)),
    );

    expect(find.byType(MapView), findsOneWidget);
    expect(find.text('Where do you want to go?'), findsOneWidget);
    expect(find.text('Destination'), findsOneWidget);
    expect(find.text('Starting point'), findsOneWidget);
    expect(find.text('Choose route preferences'), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    expect(find.byTooltip('Use current location'), findsOneWidget);
  });

  testWidgets('Search panel is at the bottom on mobile', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: RouteSearchScreen(showTiles: false)),
    );
    final title = tester.getCenter(find.text('Where do you want to go?'));
    expect(title.dy, greaterThan(422));
  });

  testWidgets('Search panel is at the top left on desktop', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: RouteSearchScreen(showTiles: false)),
    );
    final title = tester.getCenter(find.text('Where do you want to go?'));
    expect(title.dx, lessThan(640));
    expect(title.dy, lessThan(400));
  });

  testWidgets('Route action stays disabled until both addresses are selected', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RouteSearchScreen(
          showTiles: false,
          addressService: fakeAddressService(),
        ),
      ),
    );

    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNull,
    );
    await enterAndSelect(tester, find.byType(TextField).first, 'Piazza Duomo');
    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNull,
    );
    await enterAndSelect(
      tester,
      find.byType(TextField).last,
      'Via Belenzani 12',
    );
    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets('Selected address labels and coordinates are passed to filters', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RouteSearchScreen(
          showTiles: false,
          addressService: fakeAddressService(),
        ),
      ),
    );

    await enterAndSelect(tester, find.byType(TextField).first, 'Piazza Duomo');
    await enterAndSelect(
      tester,
      find.byType(TextField).last,
      'Via Belenzani 12',
    );

    await tester.tap(find.text('Choose route preferences'));
    await tester.pumpAndSettle();

    expect(find.byType(RouteFiltersScreen), findsOneWidget);
    final screen = tester.widget<RouteFiltersScreen>(
      find.byType(RouteFiltersScreen),
    );
    expect(screen.destination, 'Piazza Duomo, Trento');
    expect(screen.startingPoint, 'Via Belenzani 12, Trento');
    expect(screen.destinationAddress?.latitude, 46.067);
    expect(screen.origin?.longitude, 11.121);
  });

  testWidgets('Current location opens the permission screen when not granted', (
    tester,
  ) async {
    final service = LocationService(
      permissionChecker: () async => LocationPermission.denied,
      permissionRequester: () async => LocationPermission.denied,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: RouteSearchScreen(
          showTiles: false,
          locationService: service,
          addressService: fakeAddressService(),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Use current location'));
    await tester.pumpAndSettle();
    expect(find.byType(LocationPermissionScreen), findsOneWidget);

    await tester.tap(find.text('Not now · View route only'));
    await tester.pumpAndSettle();
    expect(find.byType(LocationPermissionScreen), findsNothing);
    expect(find.byType(RouteSearchScreen), findsOneWidget);
    expect(find.textContaining('Location access is off'), findsOneWidget);
  });

  testWidgets('Current location skips the permission screen when granted', (
    tester,
  ) async {
    final service = LocationService(
      permissionChecker: () async => LocationPermission.whileInUse,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: RouteSearchScreen(
          showTiles: false,
          locationService: service,
          addressService: fakeAddressService(),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Use current location'));
    await tester.pump();

    expect(find.byType(LocationPermissionScreen), findsNothing);
  });
}
