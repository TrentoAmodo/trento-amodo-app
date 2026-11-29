import 'package:material_ui/material_ui.dart';
import '../../theme/spacing.dart';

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
                ElevatedButton(
                  onPressed: () {},
                  child: const Text('Find a route'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}