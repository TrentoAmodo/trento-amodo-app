import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trento_amodo/services/auth_service.dart';
import 'package:trento_amodo/services/auth_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trento_amodo/main.dart';
import 'package:trento_amodo/screens/auth/login_screen.dart';
import 'package:trento_amodo/theme/colors.dart';

void main() {
  tearDown(() => AppColors.use(AppPalette.dark));

  Future<void> pumpLogin(
    WidgetTester tester, {
    MockClientHandler? handler,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final service = AuthService(
      client: MockClient(handler ?? (_) async => http.Response('', 401)),
    );
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(home: LoginScreen(service: service)));
  }

  testWidgets('the login screen opens from the settings', (tester) async {
    await tester.pumpWidget(const TrentoAModo(showTiles: false));
    await tester.tap(find.text('Explore routes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('empty fields show validation errors', (tester) async {
    var calls = 0;
    await pumpLogin(tester, handler: (_) async {
      calls++;
      return http.Response('', 401);
    });

    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pump();

    expect(find.text('Please enter your e-mail address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
    expect(calls, 0);
  });

  testWidgets('an invalid e-mail is rejected', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextField).first, 'not-an-email');
    await tester.enterText(find.byType(TextField).last, 'secret');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pump();

    expect(find.text('Please enter a valid e-mail address.'), findsOneWidget);
  });

  testWidgets('the password can be shown and hidden', (tester) async {
    await pumpLogin(tester);

    bool obscured() =>
        tester.widget<TextField>(find.byType(TextField).last).obscureText;

    expect(obscured(), isTrue);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(obscured(), isFalse);
  });

  testWidgets('a valid login stores the session', (tester) async {
    Object? sent;
    await pumpLogin(tester, handler: (request) async {
      sent = jsonDecode(request.body);
      return http.Response(
        '{"email":"a@b.it","token":"t","expiresAt":"2099-01-01T00:00:00Z"}',
        200,
      );
    });
    addTearDown(() => AuthSession.user.value = null);

    await tester.enterText(find.byType(TextField).first, '  a@b.it ');
    await tester.enterText(find.byType(TextField).last, 'secret');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(sent, {'email': 'a@b.it', 'password': 'secret'});
    expect(AuthSession.user.value?.token, 't');
  });

  testWidgets('wrong credentials show an error', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextField).first, 'a@b.it');
    await tester.enterText(find.byType(TextField).last, 'secret');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Wrong e-mail or password.'), findsOneWidget);
  });
}
