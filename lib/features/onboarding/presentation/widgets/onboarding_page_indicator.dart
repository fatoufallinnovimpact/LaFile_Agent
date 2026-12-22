import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';

/// Tirets de progression animés (actifs en bleu marine, inactifs gris clair).
class OnboardingPageIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;

  const OnboardingPageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.only(right: index == count - 1 ? 0 : 6),
          height: AppConstants.onboardingDotHeight,
          width: isActive
              ? AppConstants.onboardingDotActiveWidth
              : AppConstants.onboardingDotInactiveWidth,
          decoration: BoxDecoration(
            color:
                isActive ? AppColors.navy : AppColors.onboardingDotInactive,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
