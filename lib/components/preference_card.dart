import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

class PreferenceCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final ValueChanged<bool> onChanged;

  const PreferenceCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 0,
        ),
        dense: true,
        secondary: Icon(icon, color: AppColors.primary, size: 24),
        title: Text(
          title,
          style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(description, style: AppTypography.caption),
        value: selected,
        onChanged: onChanged,
        activeThumbColor: AppColors.background,
        activeTrackColor: AppColors.primary,
        inactiveThumbColor: AppColors.textSecondary,
        inactiveTrackColor: AppColors.border,
      ),
    );
  }
}
