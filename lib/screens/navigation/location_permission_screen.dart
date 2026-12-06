import 'package:material_ui/material_ui.dart';

import '../../components/primary_button.dart';
import '../../components/secondary_button.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../services/location_service.dart';

class LocationPermissionScreen extends StatelessWidget {
  const LocationPermissionScreen({super.key, this.locationService});

  final LocationService? locationService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.my_location,
                    size: 36,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Use your location?',
                    style: Theme.of(context).textTheme.headlineLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    'Live navigation needs access to your current '
                    'location. You can refuse and still view a route '
                    'on the map.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 80),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      text: 'Allow location for navigation',
                      onPressed: () async {
                        final service = locationService ?? LocationService();
                        final granted = await service.requestPermission();

                        if (context.mounted && Navigator.canPop(context)) {
                          Navigator.pop(context, granted);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: SecondaryButton(
                      text: 'Not now · View route only',
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context, false);
                        }
                      },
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
