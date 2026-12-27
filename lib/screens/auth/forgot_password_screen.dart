import 'package:material_ui/material_ui.dart';

import '../../components/app_snack_bar.dart';
import '../../services/auth_service.dart';
import 'auth_form.dart';

/// Two steps: ask for a code by e-mail, then choose a new password.
class ForgotPasswordScreen extends StatefulWidget {
  final AuthService service;

  const ForgotPasswordScreen({super.key, required this.service});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  String? _email;

  @override
  Widget build(BuildContext context) {
    final email = _email;
    if (email == null) {
      return AuthForm(
        key: const ValueKey('request'),
        title: 'Reset password',
        button: 'Send code',
        fields: const [AuthField.email],
        onSubmit: (values) async {
          await widget.service.forgotPassword(values[AuthField.email]!);
          if (!context.mounted) return;
          showAppMessage(context, 'We sent a code to your account.');
          setState(() => _email = values[AuthField.email]);
        },
      );
    }
    return AuthForm(
      key: const ValueKey('reset'),
      title: 'Choose a new password',
      button: 'Change password',
      fields: const [AuthField.code, AuthField.newPassword, AuthField.confirm],
      onSubmit: (values) async {
        await widget.service.resetPassword(
          email,
          values[AuthField.code]!,
          values[AuthField.newPassword]!,
        );
        if (!context.mounted) return;
        showAppMessage(context, 'Password changed successfully');
        Navigator.pop(context);
      },
    );
  }
}
