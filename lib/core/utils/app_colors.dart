import 'package:flutter/material.dart';

/// Palette centralisée de l'application La File Agent.
/// Aucune couleur ne doit être codée en dur dans les pages ou widgets.
class AppColors {
  AppColors._();

  // Surfaces & fonds
  static const Color bg = Color(0xFFF5F5F7);
  static const Color card = Color(0xFFFFFFFF);
  static const Color grouped = Color(0xFFF2F2F7);
  static const Color tabBarBg = Color(0xF0F9F9FB);
  static const Color cellHighlight = Color(0xFFF2F2F5);
  static const Color photoBg = Color(0xFFE8ECF0);
  static const Color viewfinderBg = Color(0xFF111111);
  static const Color viewfinderFrame = Color(0xE6FFFFFF);
  static const Color viewfinderLabel = Color(0xD9FFFFFF);

  // Textes
  static const Color text = Color(0xFF1D1D1F);
  static const Color text2 = Color(0xFF6E6E73);
  static const Color text3 = Color(0xFF8A8A8E);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);

  // Séparateurs & contrôles
  static const Color sep = Color(0xFFE5E5EA);
  static const Color sep2 = Color(0xFFD2D2D7);
  static const Color segBg = Color(0xFFE9E9EE);
  static const Color shadowLight = Color(0x1F000000);

  // Couleurs de marque (Port autonome de Dakar / La File)
  static const Color navy = Color(0xFF0B2A4A);
  static const Color navy2 = Color(0xFF163E66);
  static const Color navy3 = Color(0xFFE8EEF5);
  static const Color splashSubtle = Color(0xFFC3D0DE);
  static const Color splashPeach = Color(0xFFF7B58A);
  static const Color splashRingOuter = Color(0x2EFFFFFF);
  static const Color splashRingInner = Color(0x2EFFFFFF);
  static const Color splashBadgeBg = Color(0x2EF26B1D);
  static const Color onboardingDotInactive = Color(0xFFD5DAE1);
  static const Color onboardingSkipBg = Color(0x1AFFFFFF);
  static const Color onboardingSkipText = Color(0xD9FFFFFF);
  static const Color onboardingCardGlass = Color(0x1FFFFFFF);
  static const Color onboardingCardGlassBorder = Color(0x33FFFFFF);
  static const Color onboardingGlowOrange = Color(0x29F26B1D);
  static const Color onboardingGlowNavy = Color(0x140B2A4A);
  static const Color onboardingShadow = Color(0x140B2A4A);

  static const Color orange = Color(0xFFF26B1D);
  static const Color orangeText = Color(0xFFB8410E);
  static const Color orangeBg = Color(0xFFFDEDE3);

  // Couleurs sémantiques / statuts
  static const Color green = Color(0xFF1E7B45);
  static const Color greenBg = Color(0xFFE4F3EA);

  static const Color amber = Color(0xFF9A5B00);
  static const Color amberBg = Color(0xFFFCF1DC);

  static const Color red = Color(0xFFB42318);
  static const Color redBg = Color(0xFFFBE7E5);

  static const Color blue = Color(0xFF1D5FB8);
  static const Color blueBg = Color(0xFFE5EEFA);

  static const Color grey = Color(0xFF5B6470);
  static const Color greyBg = Color(0xFFEEF0F3);

  // Alias sémantiques
  static const Color primary = navy;
  static const Color accent = orange;
  static const Color background = grouped;
  static const Color danger = red;
  static const Color warning = amber;
  static const Color success = green;
}
