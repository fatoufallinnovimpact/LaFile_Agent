import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';

/// Indicateur à points pour la saisie du code PIN (`.pindots`).
class PinIndicator extends StatelessWidget {
  final int length;
  final int filledCount;

  const PinIndicator({
    super.key,
    this.length = AppConstants.agentPinLength,
    required this.filledCount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: AppConstants.spacingSm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(length, (i) {
          final isFilled = i < filledCount;
          return Container(
            width: AppConstants.pinDotSize,
            height: AppConstants.pinDotSize,
            margin: const EdgeInsets.symmetric(horizontal: AppConstants.spacingSm),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isFilled ? AppColors.navy : AppColors.transparent,
              border: Border.all(color: AppColors.navy, width: 1.5),
            ),
          );
        }),
      ),
    );
  }
}
