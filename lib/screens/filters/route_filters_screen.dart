import 'package:material_ui/material_ui.dart';

import '../../components/primary_button.dart';
import '../../models/route_configuration.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../routes/route_comparison_screen.dart';

class RouteFiltersScreen extends StatefulWidget {
  final String destination;
  final String startingPoint;

  const RouteFiltersScreen({
    super.key,
    required this.destination,
    required this.startingPoint,
  });

  @override
  State<RouteFiltersScreen> createState() => _RouteFiltersScreenState();
}

class _RouteFiltersScreenState extends State<RouteFiltersScreen> {
  String selectedPriority = 'Balanced';

  final Set<String> selectedPreferences = {};

  final Map<String, String> preferences = {
    'Brighter': 'Brighter',
    'Quieter': 'Quieter',
    'More shade': 'Shadier',
    'Safer': 'Safer',
    'Avoid steep slopes': 'Flatter',
    'Step-free routes': 'StepFree',
  };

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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        'Route filters',
                        style: AppTypography.subheading,
                      ),
                      TextButton(
                        onPressed: resetFilters,
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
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
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              for (final priority in [
                                'Fastest',
                                'Balanced',
                                'Comfort',
                              ])
                                ChoiceChip(
                                  label: Text(priority),
                                  selected: selectedPriority == priority,
                                  onSelected: (_) => selectPriority(priority),
                                  selectedColor: AppColors.primary,
                                  backgroundColor: AppColors.surface,
                                  showCheckmark: false,
                                  labelStyle: TextStyle(
                                    color: selectedPriority == priority
                                        ? AppColors.background
                                        : AppColors.textPrimary,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),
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
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              for (final preference in preferences.entries)
                                FilterChip(
                                  label: Text(preference.key),
                                  selected: selectedPreferences.contains(
                                    preference.value,
                                  ),
                                  onSelected: (_) =>
                                      togglePreference(preference.value),
                                  selectedColor: AppColors.primary,
                                  backgroundColor: AppColors.surface,
                                  checkmarkColor: AppColors.background,
                                  labelStyle: TextStyle(
                                    color:
                                        selectedPreferences.contains(
                                          preference.value,
                                        )
                                        ? AppColors.background
                                        : AppColors.textPrimary,
                                  ),
                                ),
                            ],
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
