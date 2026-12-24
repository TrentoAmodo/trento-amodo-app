import 'package:material_ui/material_ui.dart';

import '../../components/app_snack_bar.dart';
import '../../components/input_field.dart';
import '../../components/primary_button.dart';
import '../../components/screen_header.dart';
import '../../components/secondary_button.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../services/auth_service.dart';
import '../../services/auth_session.dart';
import 'auth_form.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  /// Optional, mainly for tests.
  final AuthService? service;

  const LoginScreen({super.key, this.service});

  /// Opens the login screen on top of the current screen.
  static Future<void> open(BuildContext context) {
    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final _service = widget.service ?? AuthService();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _emailError;
  String? _passwordError;
  bool _obscurePassword = true;
  bool _submitting = false;

  Future<void> _submit() async {
    if (_submitting) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final emailError = email.isEmpty
        ? 'Please enter your e-mail address.'
        : (emailPattern.hasMatch(email)
              ? null
              : 'Please enter a valid e-mail address.');
    final passwordError = password.isEmpty ? 'Please enter your password.' : null;

    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });
    if (emailError != null || passwordError != null) return;

    setState(() => _submitting = true);
    try {
      await AuthSession.save(await _service.login(email, password));
      if (!mounted) return;
      showAppMessage(context, 'Signed in.');
      if (Navigator.canPop(context)) Navigator.pop(context);
    } on AuthException catch (e) {
      if (mounted) showAppMessage(context, e.message, type: AppMessageType.error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _forgotPassword() => Navigator.push<void>(
    context,
    MaterialPageRoute<void>(builder: (_) => ForgotPasswordScreen(service: _service)),
  );

  Future<void> _createAccount() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => RegisterScreen(service: _service)),
    );
    if (created != true || !mounted) return;
    showAppMessage(context, 'Account created. You are signed in.');
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.background,
              AppColors.backgroundMid,
              AppColors.backgroundGlow,
              AppColors.backgroundMid,
              AppColors.background,
            ],
            stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ScreenHeader(title: 'Sign in'),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: Image.asset(
                                'assets/images/trentoamodo_logo.png',
                                width: 110,
                                height: 110,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Welcome back',
                              style: Theme.of(context).textTheme.headlineLarge,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Sign in to continue your way through Trento.',
                              style: AppTypography.caption.copyWith(
                                fontSize: 13,
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            InputField(
                              label: 'E-mail',
                              hint: 'name@example.com',
                              icon: Icons.mail_outline,
                              controller: _emailController,
                              enabled: !_submitting,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              errorText: _emailError,
                              onChanged: (_) {
                                if (_emailError != null) {
                                  setState(() => _emailError = null);
                                }
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            InputField(
                              label: 'Password',
                              hint: 'Your password',
                              icon: Icons.lock_outline,
                              controller: _passwordController,
                              enabled: !_submitting,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              errorText: _passwordError,
                              onChanged: (_) {
                                if (_passwordError != null) {
                                  setState(() => _passwordError = null);
                                }
                              },
                              onSubmitted: (_) => _submit(),
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.accent,
                                ),
                                onPressed: _submitting ? null : _forgotPassword,
                                child: const Text('Forgot password?'),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            if (_submitting)
                              const Padding(
                                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                                child: LinearProgressIndicator(minHeight: 2),
                              ),
                            PrimaryButton(
                              text: 'Sign in',
                              icon: Icons.login,
                              onPressed: _submitting ? null : _submit,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(color: AppColors.border),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                  ),
                                  child: Text(
                                    'OR',
                                    style: AppTypography.caption,
                                  ),
                                ),
                                Expanded(
                                  child: Divider(color: AppColors.border),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            SecondaryButton(
                              text: 'Continue without an account',
                              onPressed: () {
                                if (Navigator.canPop(context)) {
                                  Navigator.pop(context);
                                }
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'New to TrentoAModo?',
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 13,
                                  ),
                                ),
                                TextButton(
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.accent,
                                  ),
                                  onPressed: _submitting ? null : _createAccount,
                                  child: const Text('Create an account'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
