import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';
import '../theme/typography.dart';

/// Header used by secondary screens: round button on the left and a centred
/// title (same look as the route filters screen).
class ScreenHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final String tooltip;

  const ScreenHeader({
    super.key,
    required this.title,
    this.icon = Icons.arrow_back,
    this.tooltip = 'Back',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          style: IconButton.styleFrom(backgroundColor: AppColors.surface),
          icon: Icon(icon),
          tooltip: tooltip,
          onPressed: () {
            if (Navigator.canPop(context)) Navigator.pop(context);
          },
        ),
        Expanded(
          child: Text(
            title,
            style: AppTypography.subheading,
            textAlign: TextAlign.center,
          ),
        ),
        // Keeps the title centred.
        const SizedBox(width: 48),
      ],
    );
  }
}
