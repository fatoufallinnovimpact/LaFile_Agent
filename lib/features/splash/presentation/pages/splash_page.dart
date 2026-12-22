import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../onboarding/presentation/pages/onboarding_page.dart';
import '../widgets/splash_brand_mark.dart';

/// Écran de démarrage animé La File Agent (fond dégradé radial marine,
/// logo animé avec arrivée du camion orange, tagline et barre route).
class SplashPage extends StatefulWidget {
  final Widget? nextPage;

  const SplashPage({super.key, this.nextPage});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _roadController;

  late final Animation<double> _inkOpacity;
  late final Animation<double> _truckOpacity;
  late final Animation<double> _truckSlideX;
  late final Animation<double> _tagOpacity;
  late final Animation<double> _roadOpacity;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: AppConstants.splashAnimDuration,
    );
    _roadController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();

    // Lettres blanches "La File" : 0.15s -> 0.95s (sur 2.2s)
    _inkOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.07, 0.43, curve: Curves.ease),
    );

    // Camion orange qui roule depuis la gauche : 0.55s -> 1.65s
    _truckSlideX = Tween<double>(begin: -180.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.25, 0.75, curve: Cubic(0.2, 0.8, 0.2, 1.0)),
      ),
    );
    _truckOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.25, 0.42, curve: Curves.easeOut),
    );

    // Tagline "Application agent / Port autonome" : 1.50s -> 2.15s
    _tagOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.68, 0.98, curve: Curves.ease),
    );

    // Barre route : 1.70s -> 2.05s
    _roadOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.77, 0.95, curve: Curves.ease),
    );

    _introController.forward();
    _navTimer = Timer(AppConstants.splashHoldDuration, _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => widget.nextPage ?? const OnboardingPage(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _introController.dispose();
    _roadController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.0, -1.0),
              radius: 1.15,
              colors: [AppColors.navy2, AppColors.navy],
              stops: [0.0, 0.62],
            ),
          ),
          child: Center(
            child: SplashBrandMark(
              inkOpacity: _inkOpacity,
              truckOpacity: _truckOpacity,
              truckSlideX: _truckSlideX,
              tagOpacity: _tagOpacity,
              roadOpacity: _roadOpacity,
              roadProgress: CurvedAnimation(
                parent: _roadController,
                curve: Curves.easeInOut,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
