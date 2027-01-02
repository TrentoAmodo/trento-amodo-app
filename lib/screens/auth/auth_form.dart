import 'package:material_ui/material_ui.dart';

import '../../components/app_snack_bar.dart';
import '../../components/input_field.dart';
import '../../components/primary_button.dart';
import '../../components/screen_header.dart';
import '../../services/auth_service.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';

final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

enum AuthField {
  email('E-mail', Icons.mail_outline),
  code('Code', Icons.pin_outlined),
  newPassword('New password', Icons.lock_outline),
  confirm('Confirm password', Icons.lock_outline);

  final String label;
  final IconData icon;
  const AuthField(this.label, this.icon);
}

/// Shared layout and validation of the registration and reset screens.
class AuthForm extends StatefulWidget {
  final String title;
  final String button;
  final List<AuthField> fields;
  final Future<void> Function(Map<AuthField, String> values) onSubmit;

  const AuthForm({
    super.key,
    required this.title,
    required this.button,
    required this.fields,
    required this.onSubmit,
  });

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  late final _controllers = {
    for (final field in widget.fields) field: TextEditingController(),
  };
  Map<AuthField, String?> _errors = {};
  bool _submitting = false;

  String? _validate(AuthField field, Map<AuthField, String> values) {
    final value = values[field]!;
    if (value.isEmpty) return 'This field is required.';
    return switch (field) {
      AuthField.email when !emailPattern.hasMatch(value) =>
        'Please enter a valid e-mail address.',
      AuthField.newPassword when value.length < 8 || value.length > 128 =>
        'Use at least 8 characters.',
      AuthField.confirm when value != values[AuthField.newPassword] =>
        'Passwords do not match.',
      _ => null,
    };
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final values = {
      for (final MapEntry(:key, :value) in _controllers.entries)
        key: key == AuthField.email || key == AuthField.code
            ? value.text.trim()
            : value.text,
    };
    setState(
      () => _errors = {for (final f in widget.fields) f: _validate(f, values)},
    );
    if (_errors.values.any((e) => e != null)) return;

    setState(() => _submitting = true);
    try {
      await widget.onSubmit(values);
    } on AuthException catch (e) {
      if (mounted) {
        showAppMessage(context, e.message, type: AppMessageType.error);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ScreenHeader(title: widget.title),
                  for (final field in widget.fields) ...[
                    const SizedBox(height: AppSpacing.md),
                    InputField(
                      label: field.label,
                      hint: field.label,
                      icon: field.icon,
                      controller: _controllers[field],
                      enabled: !_submitting,
                      obscureText:
                          field == AuthField.newPassword ||
                          field == AuthField.confirm,
                      keyboardType: switch (field) {
                        AuthField.email => TextInputType.emailAddress,
                        AuthField.code => TextInputType.number,
                        _ => null,
                      },
                      errorText: _errors[field],
                      onSubmitted: (_) => _submit(),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  if (_submitting) const LinearProgressIndicator(minHeight: 2),
                  PrimaryButton(
                    text: widget.button,
                    onPressed: _submitting ? null : _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
