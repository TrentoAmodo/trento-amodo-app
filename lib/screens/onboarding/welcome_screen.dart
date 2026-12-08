import 'package:material_ui/material_ui.dart';

import '../../components/primary_button.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../routes/route_search_screen.dart';

class WelcomeScreen extends StatelessWidget {
  final bool showTiles;

  const WelcomeScreen({super.key, this.showTiles = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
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
            stops: [0.0, 0.25, 0.5, 0.75, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/trentoamodo_logo.png',
                      width: 190,
                      height: 190,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'TrentoAModo',
                      style: Theme.of(context).textTheme.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Trento, your way.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 48),
                    SizedBox(
                      width: double.infinity,
                      child: PrimaryButton(
                        text: 'Explore routes',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  RouteSearchScreen(showTiles: showTiles),
                            ),
                          );
                        },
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
