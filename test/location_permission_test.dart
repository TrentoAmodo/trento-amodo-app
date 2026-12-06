import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trento_amodo/screens/navigation/location_permission_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:trento_amodo/services/location_service.dart';

void main() {
  testWidgets('Location permission screen displays both options',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LocationPermissionScreen(),
      ),
    );

    expect(find.text('Use your location?'), findsOneWidget);
    expect(find.text('Allow location for navigation'), findsOneWidget);
    expect(find.text('Not now · View route only'), findsOneWidget);
  });
    testWidgets('Does not request permission when screen opens',
      (WidgetTester tester) async {
    int requestCount = 0;

    final service = LocationService(
      permissionRequester: () async {
        requestCount++;
        return LocationPermission.whileInUse;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: LocationPermissionScreen(locationService: service),
      ),
    );

    expect(requestCount, 0);
  });

  testWidgets('Allow button requests location permission',
      (WidgetTester tester) async {
    int requestCount = 0;

    final service = LocationService(
      permissionRequester: () async {
        requestCount++;
        return LocationPermission.whileInUse;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: LocationPermissionScreen(locationService: service),
      ),
    );

    await tester.tap(find.text('Allow location for navigation'));
    await tester.pumpAndSettle();

    expect(requestCount, 1);
  });

  testWidgets('Not now button does not request location permission',
      (WidgetTester tester) async {
    int requestCount = 0;

    final service = LocationService(
      permissionRequester: () async {
        requestCount++;
        return LocationPermission.denied;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: LocationPermissionScreen(locationService: service),
      ),
    );

    await tester.tap(find.text('Not now · View route only'));
    await tester.pumpAndSettle();

    expect(requestCount, 0);
  });
    testWidgets('Returns true when location permission is granted',
      (WidgetTester tester) async {
    bool? result;

    final service = LocationService(
      permissionRequester: () async =>
          LocationPermission.whileInUse,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LocationPermissionScreen(
                      locationService: service,
                    ),
                  ),
                );
              },
              child: const Text('Open permission screen'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open permission screen'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Allow location for navigation'));
    await tester.pumpAndSettle();

      expect(result, isTrue);
  });

  testWidgets('Returns false when location permission is denied',
      (WidgetTester tester) async {
    bool? result;

    final service = LocationService(
      permissionRequester: () async =>
          LocationPermission.denied,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LocationPermissionScreen(
                      locationService: service,
                    ),
                  ),
                );
              },
              child: const Text('Open permission screen'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open permission screen'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Allow location for navigation'));
    await tester.pumpAndSettle();

    expect(result, isFalse);
  });
    testWidgets('Returns false when location permission is skipped',
      (WidgetTester tester) async {
    bool? result;
    int requestCount = 0;

    final service = LocationService(
      permissionRequester: () async {
        requestCount++;
        return LocationPermission.whileInUse;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LocationPermissionScreen(
                      locationService: service,
                    ),
                  ),
                );
              },
              child: const Text('Open permission screen'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open permission screen'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Not now · View route only'));
    await tester.pumpAndSettle();

    expect(result, isFalse);
    expect(requestCount, 0);
  });
}