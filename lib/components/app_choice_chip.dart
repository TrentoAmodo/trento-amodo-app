import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';

/// Selectable chip, styled like the route priority chips.
class AppChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Center(
        child: Text(label, style: const TextStyle(fontSize: 13)),
      ),
      labelPadding: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: AppColors.backgroundGlow,
      backgroundColor: AppColors.surface,
      showCheckmark: false,
      side: BorderSide(
        color: selected ? AppColors.textSecondary : AppColors.border,
      ),
      labelStyle: TextStyle(color: AppColors.textPrimary),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
