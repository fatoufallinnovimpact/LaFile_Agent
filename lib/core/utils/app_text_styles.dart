import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Styles typographiques centralisés fidèles à la maquette La File Agent.
class AppTextStyles {
  AppTextStyles._();

  static const TextStyle mTitle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.64,
    height: 1.1,
    color: AppColors.text,
  );

  static const TextStyle mSub = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.text2,
    height: 1.4,
  );

  static const TextStyle bigNum = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    height: 1.05,
    color: AppColors.text,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle bigNumSuffix = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.text2,
  );

  static const TextStyle heroLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.48,
    color: AppColors.text2,
  );

  static const TextStyle heroTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
  );

  static const TextStyle groupTitle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.48,
    color: AppColors.text2,
  );

  static const TextStyle groupFoot = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.text2,
    height: 1.4,
  );

  static const TextStyle cellTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.text,
  );

  static const TextStyle cellSubtitle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.text2,
    height: 1.35,
  );

  static const TextStyle cellKey = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.text2,
  );

  static const TextStyle cellValue = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.text,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle kvValue = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle smallMuted = TextStyle(
    fontSize: 12,
    color: AppColors.text2,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle authError = TextStyle(
    fontSize: 14,
    color: AppColors.red,
  );

  static const TextStyle authLink = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.navy,
  );

  static const TextStyle bodyParagraph = TextStyle(
    fontSize: 15,
    height: 1.5,
    color: AppColors.text,
  );

  static const TextStyle sheetUserName = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
  );

  static const TextStyle resultTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );

  static const TextStyle resultBody = TextStyle(
    fontSize: 14,
    height: 1.45,
    color: AppColors.white,
  );

  static const TextStyle tabLabel = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle badgeText = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
    height: 1,
  );

  static const TextStyle pinKeyDigit = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w400,
    color: AppColors.text,
  );

  static const TextStyle splashSubtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
    color: AppColors.splashSubtle,
  );

  static const TextStyle splashBadge = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    color: AppColors.white,
  );

  static const TextStyle onboardingTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.15,
    color: AppColors.text,
  );

  static const TextStyle onboardingDesc = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.text2,
  );

  static const TextStyle onboardingSkip = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.text2,
  );
}
