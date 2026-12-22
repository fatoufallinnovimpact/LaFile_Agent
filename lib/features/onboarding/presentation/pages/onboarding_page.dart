import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/widgets/language_modal.dart';
import '../../../auth/presentation/pages/auth_gate_page.dart';
import '../../data/models/onboarding_slide_model.dart';
import '../widgets/onboarding_hero_visual.dart';
import '../widgets/onboarding_page_indicator.dart';

/// Page d'onboarding fidèle à la maquette La File Agent :
/// zone bleu marine en haut avec dessin en traits fins + feuille blanche arrondie en bas.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  List<OnboardingSlideModel> get _slides => OnboardingSlideModel.slides;
  bool get _isLast => _currentIndex == _slides.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AuthGatePage()),
    );
  }

  void _onNextPressed() {
    if (_isLast) {
      _finishOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: AppConstants.onboardingPageDuration,
      curve: const Cubic(0.3, 0.8, 0.2, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final activeSlide = _slides[_currentIndex];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.card,
        body: Column(
          children: [
            // Zone héro bleu marine (55% supérieur) avec les 3 illustrations en traits fins
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.navy2, AppColors.navy],
                  ),
                ),
                child: Stack(
                  children: [
                    PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (index) =>
                          setState(() => _currentIndex = index),
                      itemBuilder: (_, index) =>
                          OnboardingHeroVisual(slide: _slides[index]),
                    ),
                    // Barre supérieure : drapeau de langue à gauche, Passer à droite
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const LanguageFlagButton(),
                            AnimatedOpacity(
                              opacity: _isLast ? 0.0 : 1.0,
                              duration: const Duration(milliseconds: 250),
                              child: IgnorePointer(
                                ignoring: _isLast,
                                child: Material(
                                  color: AppColors.onboardingSkipBg,
                                  borderRadius: BorderRadius.circular(999),
                                  child: InkWell(
                                    onTap: _finishOnboarding,
                                    borderRadius: BorderRadius.circular(999),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 7,
                                      ),
                                      child: Text(
                                        'onboarding.skip'.tr(),
                                        style: const TextStyle(
                                          color: AppColors.onboardingSkipText,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Feuille blanche arrondie chevauchant le bas du bloc bleu marine (-26px)
            Transform.translate(
              offset: const Offset(0, -26),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 112),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            transitionBuilder: (child, animation) {
                              final slideAnim = Tween<Offset>(
                                begin: const Offset(0, 0.08),
                                end: Offset.zero,
                              ).animate(
                                CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutCubic,
                                ),
                              );
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: slideAnim,
                                  child: child,
                                ),
                              );
                            },
                            child: Align(
                              key: ValueKey(
                                '${_currentIndex}_${context.locale.languageCode}',
                              ),
                              alignment: Alignment.topLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    activeSlide.title.tr(),
                                    style: const TextStyle(
                                      fontSize: 28,
                                      height: 1.12,
                                      letterSpacing: -0.7,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    activeSlide.description.tr(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      height: 1.5,
                                      color: AppColors.text2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        OnboardingPageIndicator(
                          count: _slides.length,
                          currentIndex: _currentIndex,
                        ),
                        const SizedBox(height: 20),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 52,
                          decoration: BoxDecoration(
                            color: _isLast ? AppColors.orange : AppColors.navy,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusButton,
                            ),
                          ),
                          child: Material(
                            color: AppColors.transparent,
                            child: InkWell(
                              onTap: _onNextPressed,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusButton,
                              ),
                              child: Center(
                                child: Text(
                                  _isLast
                                      ? 'onboarding.start'.tr()
                                      : 'onboarding.next'.tr(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
