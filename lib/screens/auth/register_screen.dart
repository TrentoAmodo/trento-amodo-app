import 'package:material_ui/material_ui.dart';

import '../../services/auth_service.dart';
import '../../services/auth_session.dart';
import 'auth_form.dart';

/// Pops with true when the account has been created.
class RegisterScreen extends StatelessWidget {
  final AuthService service;

  const RegisterScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) => AuthForm(
    title: 'Create an account',
    button: 'Create account',
    fields: const [AuthField.email, AuthField.newPassword, AuthField.confirm],
    onSubmit: (values) async {
      await AuthSession.save(
        await service.register(values[AuthField.email]!, values[AuthField.newPassword]!),
      );
      if (context.mounted) Navigator.pop(context, true);
    },
  );
}
