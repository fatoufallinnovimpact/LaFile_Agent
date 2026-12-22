import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import 'app_svg_icon.dart';

enum BigButtonVariant { primary, orange, secondary, danger }

/// Bouton pleine largeur hauteur 50px (`.bigbtn`) avec support d'icône SVG.
class BigButton extends StatelessWidget {
  final String label;
  final String? svgIconPath;
  final BigButtonVariant variant;
  final VoidCallback? onPressed;

  const BigButton({
    super.key,
    required this.label,
    this.svgIconPath,
    this.variant = BigButtonVariant.primary,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    late Color bg;
    late Color fg;
    BorderSide side = BorderSide.none;

    switch (variant) {
      case BigButtonVariant.primary:
        bg = AppColors.navy;
        fg = AppColors.white;
        break;
      case BigButtonVariant.orange:
        bg = AppColors.orange;
        fg = AppColors.white;
        break;
      case BigButtonVariant.secondary:
        bg = AppColors.card;
        fg = AppColors.navy;
        side = const BorderSide(color: AppColors.sep2);
        break;
      case BigButtonVariant.danger:
        bg = AppColors.card;
        fg = AppColors.red;
        side = const BorderSide(color: AppColors.sep2);
        break;
    }

    return SizedBox(
      width: double.infinity,
      height: AppConstants.bigButtonHeight,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: AppColors.transparent,
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg.withValues(alpha: 0.45),
          disabledForegroundColor: fg.withValues(alpha: 0.7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusButton),
            side: side,
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (svgIconPath != null) ...[
              AppSvgIcon(svgIconPath!, size: 18, color: fg),
              const SizedBox(width: AppConstants.spacingSm),
            ],
            Text(label),
          ],
        ),
      ),
    );
  }
}
