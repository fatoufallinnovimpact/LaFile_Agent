import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';

/// Barre de progression d'occupation de la zone (`.meter`).
class CapacityMeter extends StatelessWidget {
  final double ratio;
  final bool warn;

  const CapacityMeter({
    super.key,
    required this.ratio,
    this.warn = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 8,
        color: AppColors.grouped,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: ratio.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              color: warn ? AppColors.orange : AppColors.navy,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}
