import 'package:material_ui/material_ui.dart';

import '../../theme/spacing.dart';
import '../../components/primary_button.dart';
import '../../components/secondary_button.dart';
import '../../components/input_field.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'TrentoAModo',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text('Your city, your way.'),
                const SizedBox(height: AppSpacing.xl),
                const InputField(
                  hint: 'Starting point',
                  icon: Icons.my_location,
                ),
                const SizedBox(height: AppSpacing.md),
                const InputField(
                  hint: 'Destination',
                  icon: Icons.location_on_outlined,
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(text: 'Find a route', onPressed: () {}),
                const SizedBox(height: AppSpacing.md),
                SecondaryButton(text: 'Learn more', onPressed: () {}),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
