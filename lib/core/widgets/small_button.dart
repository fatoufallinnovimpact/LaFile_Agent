import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

enum SmallButtonVariant { primary, orange, secondary }

/// Petit bouton d'action utilisé dans les cellules (`.btn.sm`).
class SmallButton extends StatelessWidget {
  final String label;
  final SmallButtonVariant variant;
  final VoidCallback? onPressed;
  final double height;

  const SmallButton({
    super.key,
    required this.label,
    this.variant = SmallButtonVariant.primary,
    this.onPressed,
    this.height = AppConstants.smallButtonHeight,
  });

  @override
  Widget build(BuildContext context) {
    final bg = variant == SmallButtonVariant.primary
        ? AppColors.navy
        : variant == SmallButtonVariant.orange
            ? AppColors.orange
            : AppColors.card;
    final fg =
        variant == SmallButtonVariant.secondary ? AppColors.text : AppColors.white;
    final side = variant == SmallButtonVariant.secondary
        ? const BorderSide(color: AppColors.sep2)
        : BorderSide.none;

    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: AppColors.transparent,
          backgroundColor: bg,
          foregroundColor: fg,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              height > 32 ? AppConstants.radiusMedium : AppConstants.radiusSmall,
            ),
            side: side,
          ),
          textStyle: TextStyle(
            fontSize: height > 32 ? 13 : 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}
