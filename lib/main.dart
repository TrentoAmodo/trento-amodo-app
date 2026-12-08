import 'package:material_ui/material_ui.dart';

import 'theme/theme.dart';
import 'screens/onboarding/welcome_screen.dart';

void main() {
  runApp(const TrentoAModo());
}

class TrentoAModo extends StatelessWidget {
  final bool showTiles;

  const TrentoAModo({super.key, this.showTiles = true});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TrentoAModo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: WelcomeScreen(showTiles: showTiles),
    );
  }
}