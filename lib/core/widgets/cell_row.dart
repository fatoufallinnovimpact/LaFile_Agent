import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/app_text_styles.dart';

/// Cellule standard (`.cell`) statique ou interactive.
class CellRow extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const CellRow({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
  });

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppConstants.cellMinHeight),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) {
      return ColoredBox(color: AppColors.card, child: content);
    }
    return Material(
      color: AppColors.card,
      child: InkWell(
        onTap: onTap,
        highlightColor: AppColors.cellHighlight,
        splashColor: AppColors.sep,
        child: content,
      ),
    );
  }
}

/// Cellule clé / valeur (`cellKV`).
class CellKV extends StatelessWidget {
  final String label;
  final String value;

  const CellKV({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return CellRow(
      child: Row(
        children: [
          Text(label, style: AppTextStyles.cellKey),
          const SizedBox(width: AppConstants.spacingMd),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.cellValue,
            ),
          ),
        ],
      ),
    );
  }
}
