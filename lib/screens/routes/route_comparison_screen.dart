import 'package:material_ui/material_ui.dart';

import '../../models/route_configuration.dart';
import '../../theme/colors.dart';

class RouteComparisonScreen extends StatelessWidget {
  final RouteConfiguration configuration;

  const RouteComparisonScreen({super.key, required this.configuration});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Compare routes')),
    );
  }
}
