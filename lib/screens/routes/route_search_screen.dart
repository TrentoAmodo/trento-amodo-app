import 'package:material_ui/material_ui.dart';

import '../../components/map_view.dart';
import '../../components/input_field.dart';
import '../../components/primary_button.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../filters/route_filters_screen.dart';

class RouteSearchScreen extends StatefulWidget {
  final bool showTiles;

  const RouteSearchScreen({super.key, this.showTiles = true});

  @override
  State<RouteSearchScreen> createState() => _RouteSearchScreenState();
}

class _RouteSearchScreenState extends State<RouteSearchScreen> {
  final destinationController = TextEditingController();
  final startingPointController = TextEditingController();

  bool get isInputValid =>
      destinationController.text.trim().isNotEmpty &&
      startingPointController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    destinationController.addListener(updateInput);
    startingPointController.addListener(updateInput);
  }

  void updateInput() {
    setState(() {});
  }

  void openRoutePreferences() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RouteFiltersScreen(
          destination: destinationController.text.trim(),
          startingPoint: startingPointController.text.trim(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    destinationController.dispose();
    startingPointController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 768;

          return Stack(
            fit: StackFit.expand,
            children: [
              MapView(showTiles: widget.showTiles),

              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.settings_outlined),
                        tooltip: 'Settings',
                        onPressed: () {},
                      ),
                    ),
                  ),
                ),
              ),

              SafeArea(
                child: Align(
                  alignment: isDesktop
                      ? Alignment.topLeft
                      : Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      32,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Where do you want to go?',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              const Text(
                                'Plan a walk that fits your preferences',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              InputField(
                                label: 'Destination',
                                hint: 'e.g. Piazza Duomo',
                                icon: Icons.location_on_outlined,
                                controller: destinationController,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              InputField(
                                label: 'Starting point',
                                hint: 'e.g. Trento Station',
                                icon: Icons.my_location,
                                controller: startingPointController,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              SizedBox(
                                width: double.infinity,
                                child: PrimaryButton(
                                  text: 'Choose route preferences',
                                  icon: Icons.arrow_forward,
                                  onPressed: isInputValid
                                      ? openRoutePreferences
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
