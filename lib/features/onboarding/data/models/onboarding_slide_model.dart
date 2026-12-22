import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';

/// Type d'illustration en traits fins affichée pour chaque écran d'onboarding.
enum OnboardingSlideKind { scan, queue, offline }

class OnboardingSlideModel {
  final OnboardingSlideKind kind;
  final String badge;
  final String title;
  final String description;
  final String svgIconPath;
  final Color accentColor;
  final Color accentBgColor;
  final List<String> highlights;

  const OnboardingSlideModel({
    required this.kind,
    required this.badge,
    required this.title,
    required this.description,
    required this.svgIconPath,
    required this.accentColor,
    required this.accentBgColor,
    required this.highlights,
  });

  static const List<OnboardingSlideModel> slides = [
    OnboardingSlideModel(
      kind: OnboardingSlideKind.scan,
      badge: 'onboarding.slide1_badge',
      title: 'onboarding.slide1_title',
      description: 'onboarding.slide1_desc',
      svgIconPath: AppConstants.icScan,
      accentColor: AppColors.navy,
      accentBgColor: AppColors.navy3,
      highlights: [],
    ),
    OnboardingSlideModel(
      kind: OnboardingSlideKind.queue,
      badge: 'onboarding.slide2_badge',
      title: 'onboarding.slide2_title',
      description: 'onboarding.slide2_desc',
      svgIconPath: AppConstants.icTruck,
      accentColor: AppColors.orangeText,
      accentBgColor: AppColors.orangeBg,
      highlights: [],
    ),
    OnboardingSlideModel(
      kind: OnboardingSlideKind.offline,
      badge: 'onboarding.slide3_badge',
      title: 'onboarding.slide3_title',
      description: 'onboarding.slide3_desc',
      svgIconPath: AppConstants.icWifiOff,
      accentColor: AppColors.green,
      accentBgColor: AppColors.greenBg,
      highlights: [],
    ),
  ];
}
