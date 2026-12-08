import 'package:material_ui/material_ui.dart';

import '../../components/primary_button.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';

class RouteFiltersScreen extends StatefulWidget {
  final String destination;
  final String startingPoint;

  const RouteFiltersScreen({
    super.key,
    required this.destination,
    required this.startingPoint,
  });

  @override
  State<RouteFiltersScreen> createState() =>
      _RouteFiltersScreenState();
}

class _RouteFiltersScreenState extends State<RouteFiltersScreen> {
  String selectedPriority = 'Balanced';

  void selectPriority(String priority) {
    setState(() {
      selectedPriority = priority;
    });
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
                        onPressed: () {},
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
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
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      text: 'Compare routes',
                      onPressed: null,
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