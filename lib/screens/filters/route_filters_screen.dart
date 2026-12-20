import 'package:material_ui/material_ui.dart';

import '../../components/preference_card.dart';
import '../../components/primary_button.dart';
import '../../models/route_configuration.dart';
import '../../models/address_candidate.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../routes/route_comparison_screen.dart';

class RouteFiltersScreen extends StatefulWidget {
  final String destination;
  final String startingPoint;
  final AddressCandidate? origin;
  final AddressCandidate? destinationAddress;

  const RouteFiltersScreen({
    super.key,
    required this.destination,
    required this.startingPoint,
    this.origin,
    this.destinationAddress,
  });

  @override
  State<RouteFiltersScreen> createState() => _RouteFiltersScreenState();
}

class _RouteFiltersScreenState extends State<RouteFiltersScreen> {
  String selectedPriority = 'Balanced';

  final Set<String> selectedPreferences = {};
  String get priorityDescription {
    switch (selectedPriority) {
      case 'Fastest':
        return 'Prioritizes a shorter walking time.';
      case 'Comfort':
        return 'Gives more weight to your selected preferences.';
      default:
        return 'Balances walking time and your selected preferences.';
    }
  }

  void selectPriority(String priority) {
    setState(() {
      selectedPriority = priority;
    });
  }

  void resetFilters() {
    setState(() {
      selectedPriority = 'Balanced';
      selectedPreferences.clear();
    });
  }

  void togglePreference(String preference) {
    setState(() {
      if (selectedPreferences.contains(preference)) {
        selectedPreferences.remove(preference);
      } else {
        selectedPreferences.add(preference);
      }
    });
  }

  void compareRoutes() {
    final configuration = RouteConfiguration(
      startingPoint: widget.startingPoint,
      destination: widget.destination,
      originLatitude: widget.origin?.latitude,
      originLongitude: widget.origin?.longitude,
      destinationLatitude: widget.destinationAddress?.latitude,
      destinationLongitude: widget.destinationAddress?.longitude,
      priority: selectedPriority,
      preferences: selectedPreferences.toList(),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            RouteComparisonScreen(configuration: configuration),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 768;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isDesktop ? 800 : 480),
            child: Padding(
              padding: EdgeInsets.all(
                isDesktop ? AppSpacing.lg : AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surface,
                        ),
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Text(
                          'Route filters',
                          style: AppTypography.subheading,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      TextButton(
                        onPressed: resetFilters,
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ROUTE PRIORITY',
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              for (final priority in [
                                'Fastest',
                                'Balanced',
                                'Comfort',
                              ])
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: priority == 'Comfort'
                                          ? 0
                                          : AppSpacing.sm,
                                    ),
                                    child: ChoiceChip(
                                      label: Center(
                                        child: Text(
                                          priority,
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                      labelPadding: EdgeInsets.zero,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.xs,
                                        vertical: AppSpacing.sm,
                                      ),
                                      selected: selectedPriority == priority,
                                      onSelected: (_) =>
                                          selectPriority(priority),
                                      selectedColor: AppColors.backgroundGlow,
                                      backgroundColor: AppColors.surface,
                                      showCheckmark: false,
                                      side: BorderSide(
                                        color: selectedPriority == priority
                                            ? AppColors.textSecondary
                                            : AppColors.border,
                                      ),
                                      labelStyle: const TextStyle(
                                        color: AppColors.textPrimary,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              priorityDescription,
                              style: AppTypography.caption,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const Text(
                            'ROUTE PREFERENCES',
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Text(
                            'Select the preferences that matter to you.',
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final useTwoColumns = constraints.maxWidth >= 700;

                              final cardWidth = useTwoColumns
                                  ? (constraints.maxWidth - AppSpacing.sm) / 2
                                  : constraints.maxWidth;

                              return Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                children: [
                                  SizedBox(
                                    width: cardWidth,
                                    child: PreferenceCard(
                                      title: 'Brighter',
                                      description: 'Prefer streets with mapped street lights',
                                      icon: Icons.lightbulb_outline,
                                      selected: selectedPreferences.contains(
                                        'Brighter',
                                      ),
                                      onChanged: (_) =>
                                          togglePreference('Brighter'),
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: PreferenceCard(
                                      title: 'Quieter',
                                      description: 'Prefer routes with less traffic noise',
                                      icon: Icons.volume_off_outlined,
                                      selected: selectedPreferences.contains(
                                        'Quieter',
                                      ),
                                      onChanged: (_) =>
                                          togglePreference('Quieter'),
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: PreferenceCard(
                                      title: 'More shade',
                                      description:
                                          'Prefer shaded and tree-lined routes',
                                      icon: Icons.park_outlined,
                                      selected: selectedPreferences.contains(
                                        'Shadier',
                                      ),
                                      onChanged: (_) =>
                                          togglePreference('Shadier'),
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: PreferenceCard(
                                      title: 'Safer',
                                      description: 'Prefer routes with lower recorded risk',
                                      icon: Icons.shield_outlined,
                                      selected: selectedPreferences.contains(
                                        'Safer',
                                      ),
                                      onChanged: (_) =>
                                          togglePreference('Safer'),
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: PreferenceCard(
                                      title: 'Avoid steep slopes',
                                      description:
                                          'Prefer flatter walking routes',
                                      icon: Icons.terrain,
                                      selected: selectedPreferences.contains(
                                        'Flatter',
                                      ),
                                      onChanged: (_) =>
                                          togglePreference('Flatter'),
                                    ),
                                  ),
                                  SizedBox(
                                    width: cardWidth,
                                    child: PreferenceCard(
                                      title: 'Step-free routes',
                                      description: 'Avoid mapped steps',
                                      icon: Icons.accessible,
                                      selected: selectedPreferences.contains(
                                        'StepFree',
                                      ),
                                      onChanged: (_) =>
                                          togglePreference('StepFree'),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      text: 'Compare routes',
                      icon: Icons.arrow_forward,
                      onPressed: compareRoutes,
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
