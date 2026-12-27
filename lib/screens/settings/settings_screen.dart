import 'package:material_ui/material_ui.dart';

import '../../app_info.dart';
import '../../components/app_choice_chip.dart';
import '../../components/screen_header.dart';
import '../../components/settings_tile.dart';
import '../../services/auth_service.dart';
import '../../services/auth_session.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/theme_controller.dart';
import '../../theme/typography.dart';
import 'about_screen.dart';
import '../auth/login_screen.dart';
import 'feedback_screen.dart';

class SettingsScreen extends StatelessWidget {
  /// Optional, mainly for tests. By default the controller of the app is used.
  final ThemeController? themeController;

  const SettingsScreen({super.key, this.themeController});

  /// Opens the settings on top of the current screen.
  static Future<void> open(BuildContext context) {
    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  Future<void> _signOut(AuthUser user) async {
    await AuthSession.clear();
    try {
      await AuthService().logout(user.token);
    } on AuthException {
      // Already signed out on this device; the token expires on the server.
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = themeController ?? ThemeScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ScreenHeader(
                    title: 'Settings',
                    icon: Icons.close,
                    tooltip: 'Close',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ACCOUNT', style: AppTypography.caption),
                          const SizedBox(height: AppSpacing.sm),
                          ValueListenableBuilder(
                            valueListenable: AuthSession.user,
                            builder: (context, user, _) => user == null
                                ? SettingsTile(
                                    icon: Icons.person_outline,
                                    title: 'Sign in',
                                    subtitle: 'Log in to your TrentoAModo account',
                                    onTap: () => LoginScreen.open(context),
                                  )
                                : SettingsTile(
                                    icon: Icons.logout,
                                    title: 'Sign out',
                                    subtitle: user.email,
                                    onTap: () => _signOut(user),
                                  ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text('APPEARANCE', style: AppTypography.caption),
                          const SizedBox(height: AppSpacing.sm),
                          ListenableBuilder(
                            listenable: controller,
                            builder: (context, _) =>
                                _ThemeCard(controller: controller),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text('SUPPORT', style: AppTypography.caption),
                          const SizedBox(height: AppSpacing.sm),
                          SettingsTile(
                            icon: Icons.feedback_outlined,
                            title: 'Reports and feedback',
                            subtitle:
                                'Report a problem or suggest an improvement',
                            onTap: () => Navigator.push<void>(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const FeedbackScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text('ABOUT', style: AppTypography.caption),
                          const SizedBox(height: AppSpacing.sm),
                          SettingsTile(
                            icon: Icons.info_outline,
                            title: 'About us',
                            subtitle: 'The project and the team behind it',
                            onTap: () => Navigator.push<void>(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const AboutScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Center(
                            child: Text(
                              'TrentoAModo · version $appVersion',
                              style: AppTypography.caption,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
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
    );
  }
}

class _ThemeCard extends StatelessWidget {
  final ThemeController controller;

  const _ThemeCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    const modes = AppThemeMode.values;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.palette_outlined, color: AppColors.accent, size: 24),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme',
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Choose how TrentoAModo looks',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (final mode in modes)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: mode == modes.last ? 0 : AppSpacing.sm,
                    ),
                    child: AppChoiceChip(
                      label: mode.label,
                      selected: controller.mode == mode,
                      onSelected: () => controller.setMode(mode),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
