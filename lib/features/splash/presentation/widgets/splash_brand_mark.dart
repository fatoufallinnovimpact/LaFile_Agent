import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';

/// Bloc central animé du Splash Screen :
/// - Lettres blanches "La File" en fondu
/// - Camion orange qui arrive depuis la gauche et se pose sur le "i"
/// - Sous-titre "Application agent / Port autonome"
/// - Barre de progression orange façon route animée
class SplashBrandMark extends StatelessWidget {
  final Animation<double> inkOpacity;
  final Animation<double> truckOpacity;
  final Animation<double> truckSlideX;
  final Animation<double> tagOpacity;
  final Animation<double> roadOpacity;
  final Animation<double> roadProgress;

  const SplashBrandMark({
    super.key,
    required this.inkOpacity,
    required this.truckOpacity,
    required this.truckSlideX,
    required this.tagOpacity,
    required this.roadOpacity,
    required this.roadProgress,
  });

  static const String _laFileLettersSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="80.0 -756.4 2898.9 768.4">
  <path fill="#FFFFFF" d="M80 0H547V-115H211V-710H80Z M571.0 -369 703.0 -361C716.0 -419 752.0 -449 808.0 -449C877.0 -449 911.0 -410 912.0 -330L763.0 -300C639.0 -275 563.0 -242 563.0 -139C563.0 -45 647.0 12 753.0 12C845.0 12 905.0 -28 929.0 -80C939.0 2 1024.0 1 1065.0 1L1095.0 0V-94H1075.0C1055.0 -94 1042.0 -102 1042.0 -133V-314C1042.0 -463 961.0 -542 808.0 -542C678.0 -542 592.0 -478 571.0 -369Z M696.0 -143C696.0 -204 747.0 -211 814.0 -224L914.0 -242V-236C914.0 -131 860.0 -79 788.0 -79C726.0 -79 696.0 -107 696.0 -143Z M1315.92 -710V0H1446.92V-291H1773.92V-403H1446.92V-595H1791.92V-710Z M1935.92 -530V0H2065.92V-530Z M2220.92 -710V-133C2220.92 -49 2274.92 0 2353.92 0H2428.92V-101H2387.92C2363.92 -101 2350.92 -114 2350.92 -139V-710Z M2466.92 -265C2466.92 -97 2570.92 12 2728.92 12C2843.92 12 2939.92 -51 2970.92 -153L2838.92 -163C2819.92 -117 2776.92 -90 2728.92 -90C2653.92 -90 2607.92 -142 2601.92 -230H2978.92L2977.92 -262C2975.92 -450 2864.92 -542 2728.92 -542C2570.92 -542 2466.92 -433 2466.92 -265Z M2603.92 -316C2613.92 -393 2658.92 -440 2728.92 -440C2784.92 -440 2834.92 -406 2844.92 -316Z"/>
</svg>
''';

  static const String _laFileTruckSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="80.0 -756.4 2898.9 768.4">
  <path fill="#F26B1D" fill-rule="evenodd" d="M1863.8 -756.4H2027.6A14.72 14.72 0 0 1 2042.3 -741.7V-669.9A14.72 14.72 0 0 1 2027.6 -655.2H1863.8A14.72 14.72 0 0 1 1849.1 -669.9V-741.7A14.72 14.72 0 0 1 1863.8 -756.4ZM2069.9 -727.0H2136.2A16.56 16.56 0 0 1 2152.7 -710.4V-671.8A16.56 16.56 0 0 1 2136.2 -655.2H2069.9A16.56 16.56 0 0 1 2053.4 -671.8V-710.4A16.56 16.56 0 0 1 2069.9 -727.0ZM2096.6 -714.1H2131.6A6.44 6.44 0 0 1 2138.0 -707.6V-692.9A6.44 6.44 0 0 1 2131.6 -686.5H2096.6A6.44 6.44 0 0 1 2090.2 -692.9V-707.6A6.44 6.44 0 0 1 2096.6 -714.1ZM1871.2 -622.1A22.08 22.08 0 1 0 1915.4 -622.1A22.08 22.08 0 1 0 1871.2 -622.1ZM1976.1 -622.1A22.08 22.08 0 1 0 2020.2 -622.1A22.08 22.08 0 1 0 1976.1 -622.1ZM2090.2 -622.1A22.08 22.08 0 1 0 2134.3 -622.1A22.08 22.08 0 1 0 2090.2 -622.1Z"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    const logoWidth = AppConstants.splashLogoWidth;
    const logoHeight = logoWidth * (768.4 / 2898.9);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: logoWidth,
          height: logoHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              FadeTransition(
                opacity: inkOpacity,
                child: SvgPicture.string(
                  _laFileLettersSvg,
                  width: logoWidth,
                  height: logoHeight,
                ),
              ),
              AnimatedBuilder(
                animation: Listenable.merge([truckOpacity, truckSlideX]),
                builder: (_, child) => Transform.translate(
                  offset: Offset(truckSlideX.value, 0),
                  child: Opacity(
                    opacity: truckOpacity.value,
                    child: child,
                  ),
                ),
                child: SvgPicture.string(
                  _laFileTruckSvg,
                  width: logoWidth,
                  height: logoHeight,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FadeTransition(
          opacity: tagOpacity,
          child: Column(
            children: [
              Text(
                'common.splash_tag_title'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.15,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'common.splash_tag_sub'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.splashPeach,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FadeTransition(
          opacity: roadOpacity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Container(
              width: 120,
              height: 3,
              color: AppColors.splashRingInner,
              child: AnimatedBuilder(
                animation: roadProgress,
                builder: (_, _) {
                  // Barre orange (40% = 48px) qui glisse de -48px à +120px
                  final dx = -48.0 + (168.0 * roadProgress.value);
                  return Stack(
                    children: [
                      Transform.translate(
                        offset: Offset(dx, 0),
                        child: Container(
                          width: 48,
                          height: 3,
                          color: AppColors.orange,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
