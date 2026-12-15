import 'package:material_ui/material_ui.dart';

import '../../app_info.dart';
import '../../components/screen_header.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  const ScreenHeader(title: 'About us'),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: AppSpacing.md),
                          Center(
                            child: Image.asset(
                              'assets/images/trentoamodo_logo.png',
                              width: 96,
                              height: 96,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Center(
                            child: Text(
                              'TrentoAModo',
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Center(
                            child: Text(
                              'Trento, your way.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const _InfoCard(
                            icon: Icons.directions_walk,
                            title: 'Our mission',
                            body:
                                'A traditional navigator finds the fastest '
                                'route. TrentoAModo lets you walk around Trento '
                                'the way you prefer, even if it takes a few '
                                'minutes longer: a well-lit street at night, a '
                                'shady path in summer, a step-free route with a '
                                'stroller.',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const _InfoCard(
                            icon: Icons.tune,
                            title: 'Routes that fit you',
                            body:
                                'Choose one or more preferences, such as '
                                'well-lit, quiet, shady or step-free, and see '
                                'how each route compares with the fastest one in '
                                'time, distance and share of the route that '
                                'satisfies each preference.',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const _InfoCard(
                            icon: Icons.map_outlined,
                            title: 'Open data',
                            body:
                                'Routes are computed from official municipal '
                                'and provincial geographic datasets and from '
                                'OpenStreetMap. Indicators are estimates based '
                                'on the data available and may be incomplete.',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const _InfoCard(
                            icon: Icons.groups_outlined,
                            title: 'The team',
                            body:
                                'TrentoAModo is developed by Team T55 at the '
                                'Department of Information Engineering and '
                                'Computer Science, University of Trento.',
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Center(
                            child: Text(
                              'Version $appVersion',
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

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.accent, size: 24),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  body,
                  style: AppTypography.caption.copyWith(
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
