import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

enum AppMessageType { info, error }

/// Shows a floating message styled with the app theme.
///
/// Use [AppMessageType.error] for failures and [AppMessageType.info] for
/// neutral feedback.
void showAppMessage(
  BuildContext context,
  String message, {
  AppMessageType type = AppMessageType.info,
}) {
  final isError = type == AppMessageType.error;
  final accent = isError ? AppColors.error : AppColors.primary;
  final width = MediaQuery.sizeOf(context).width;
  final horizontalMargin = width > 560 ? (width - 480) / 2 : AppSpacing.md;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surface,
        elevation: 0,
        duration: const Duration(seconds: 4),
        margin: EdgeInsets.fromLTRB(
          horizontalMargin,
          0,
          horizontalMargin,
          AppSpacing.md,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: isError ? AppColors.error : AppColors.border),
        ),
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.info_outline,
              color: accent,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: AppTypography.body.copyWith(fontSize: 14, height: 1.3),
              ),
            ),
          ],
        ),
      ),
    );
}
