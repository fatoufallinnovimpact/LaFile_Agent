import 'package:flutter/material.dart';
import '../utils/app_constants.dart';

/// Variante du wordmark officiel La File selon la couleur du fond.
enum AppBrandWordmarkVariant {
  /// Texte blanc + camion orange (pour fonds sombres / marine).
  onDark,

  /// Texte marine + camion orange (pour fonds clairs / blancs).
  onLight,
}

/// Wordmark officiel PNG transparent de La File (`La-File-logo-dark.png` / `La-File-logo-light.png`).
class AppBrandWordmark extends StatelessWidget {
  final AppBrandWordmarkVariant variant;
  final double? width;
  final double? height;

  const AppBrandWordmark({
    super.key,
    required this.variant,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final assetPath = variant == AppBrandWordmarkVariant.onDark
        ? AppConstants.logoDarkPng
        : AppConstants.logoLightPng;

    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}
