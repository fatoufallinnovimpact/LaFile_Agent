import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

/// Avatar circulaire affichant les initiales de l'agent (`.avatar`).
class InitialsAvatar extends StatelessWidget {
  final String initials;
  final double size;
  final VoidCallback? onTap;

  const InitialsAvatar({
    super.key,
    required this.initials,
    this.size = AppConstants.avatarSizeSm,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final child = Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.navy,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.white,
          fontSize: size >= 44 ? 17 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    if (onTap == null) return child;
    return GestureDetector(onTap: onTap, child: child);
  }
}
