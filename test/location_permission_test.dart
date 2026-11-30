import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trento_amodo/screens/navigation/location_permission_screen.dart';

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
}