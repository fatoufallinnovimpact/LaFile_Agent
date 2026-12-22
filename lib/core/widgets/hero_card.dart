import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

/// Carte héro blanche arrondie à 16px (`.hero-card`).
class HeroCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry margin;

  const HeroCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.symmetric(vertical: 10),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppConstants.radiusHero),
      ),
      child: child,
    );
  }
}
