import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';

/// Tag gris compact pour l'ordre dans la file (`.tag`, ex. `1e`, `2e`).
class PositionTag extends StatelessWidget {
  final String text;

  const PositionTag(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.greyBg,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.grey,
        ),
      ),
    );
  }
}
