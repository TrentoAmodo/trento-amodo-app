import 'package:flutter_test/flutter_test.dart';
import 'package:trento_amodo/main.dart';

void main() {
  testWidgets('Home screen displays the app title and route button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TrentoAModo());

    expect(find.text('TrentoAModo'), findsOneWidget);
    expect(find.text('Find a route'), findsOneWidget);
  });
}