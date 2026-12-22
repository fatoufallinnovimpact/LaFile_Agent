import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../data/models/onboarding_slide_model.dart';

/// Illustrations vectorielles en traits fins sur fond bleu marine
/// (fidèles à la maquette La File Agent : Scan QR, File de camions, Hors ligne).
class OnboardingHeroVisual extends StatelessWidget {
  final OnboardingSlideModel slide;

  const OnboardingHeroVisual({super.key, required this.slide});

  static const String _scanSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 240 200">
  <path stroke="#FFFFFF" fill="none" stroke-linecap="round" stroke-linejoin="round" stroke-opacity="0.5" stroke-width="3" d="M50 72V52a14 14 0 0 1 14-14h20M156 38h20a14 14 0 0 1 14 14v20M190 128v20a14 14 0 0 1-14 14h-20M84 162H64a14 14 0 0 1-14-14v-20"/>
  <g stroke="#FFFFFF" fill="none" stroke-linecap="round" stroke-linejoin="round" stroke-opacity="0.28" stroke-width="2">
    <rect x="86" y="72" width="24" height="24" rx="5"/>
    <rect x="130" y="72" width="24" height="24" rx="5"/>
    <rect x="86" y="106" width="24" height="24" rx="5"/>
    <path d="M130 110h8M146 110h8M130 124h24"/>
  </g>
  <path d="M66 100h108" stroke="#F26B1D" stroke-width="2" stroke-linecap="round" stroke-opacity="0.9"/>
</svg>
''';

  static const String _queueSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 240 200">
  <g stroke="#FFFFFF" fill="none" stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5">
    <g stroke-opacity="0.4"><rect x="36" y="42" width="168" height="36" rx="12" fill="#FFFFFF" fill-opacity="0.06"/></g>
    <g stroke-opacity="0.28" opacity="0.8"><rect x="36" y="86" width="168" height="36" rx="12" fill="#FFFFFF" fill-opacity="0.04"/></g>
    <g stroke-opacity="0.18" opacity="0.6"><rect x="36" y="130" width="168" height="36" rx="12" fill="#FFFFFF" fill-opacity="0.03"/></g>
  </g>
  <g fill="#FFFFFF">
    <rect x="54" y="57" width="70" height="6" rx="3" fill-opacity="0.45"/>
    <rect x="54" y="101" width="56" height="6" rx="3" fill-opacity="0.3"/>
    <rect x="54" y="145" width="62" height="6" rx="3" fill-opacity="0.2"/>
  </g>
  <rect x="158" y="53" width="30" height="14" rx="7" fill="#F26B1D" fill-opacity="0.9"/>
  <rect x="158" y="97" width="30" height="14" rx="7" fill="#FFFFFF" fill-opacity="0.18"/>
  <rect x="158" y="141" width="30" height="14" rx="7" fill="#FFFFFF" fill-opacity="0.12"/>
</svg>
''';

  static const String _offlineSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 240 200">
  <path stroke="#FFFFFF" fill="none" stroke-linecap="round" stroke-linejoin="round" stroke-opacity="0.5" stroke-width="3" d="M76 140a28 28 0 0 1-3-55.8A42 42 0 0 1 156 78a32 32 0 0 1-4 62z"/>
  <path d="m104 110 14 14 24-26" stroke="#F26B1D" stroke-width="3" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    final svgData = switch (slide.kind) {
      OnboardingSlideKind.scan => _scanSvg,
      OnboardingSlideKind.queue => _queueSvg,
      OnboardingSlideKind.offline => _offlineSvg,
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 56, 40, 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 230),
          child: AspectRatio(
            aspectRatio: 240 / 200,
            child: SvgPicture.string(svgData, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
