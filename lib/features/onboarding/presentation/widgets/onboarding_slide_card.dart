import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../data/models/onboarding_slide_model.dart';
import 'onboarding_hero_visual.dart';

/// Contenu épuré et aéré d'un écran d'onboarding.
class OnboardingSlideCard extends StatelessWidget {
  final OnboardingSlideModel slide;

  const OnboardingSlideCard({super.key, required this.slide});

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(flex: 1),
          OnboardingHeroVisual(slide: slide),
          const SizedBox(height: 36),
          Text(
            slide.badge.tr(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: slide.accentColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            slide.title.tr(),
            style: AppTextStyles.onboardingTitle,
          ),
          const SizedBox(height: 12),
          Text(
            slide.description.tr(),
            style: AppTextStyles.onboardingDesc,
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}
