import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/app_colors.dart';

/// Wrapper standardisé pour toutes les icônes SVG du dossier `assets/icons/`.
class AppSvgIcon extends StatelessWidget {
  final String assetPath;
  final double size;
  final Color? color;

  const AppSvgIcon(
    this.assetPath, {
    super.key,
    this.size = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppColors.text;
    return SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
    );
  }
}
