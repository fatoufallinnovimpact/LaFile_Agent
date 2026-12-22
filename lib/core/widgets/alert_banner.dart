import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import 'app_svg_icon.dart';

enum BannerTone { info, warn, alert, ok }

/// Bannière d'information ou d'alerte (`.banner`) avec icône SVG.
class AlertBanner extends StatelessWidget {
  final BannerTone tone;
  final String svgIconPath;
  final String text;

  const AlertBanner({
    super.key,
    required this.tone,
    required this.svgIconPath,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    late Color bg;
    late Color fg;
    switch (tone) {
      case BannerTone.info:
        bg = AppColors.navy3;
        fg = AppColors.navy;
        break;
      case BannerTone.warn:
        bg = AppColors.amberBg;
        fg = AppColors.amber;
        break;
      case BannerTone.alert:
        bg = AppColors.redBg;
        fg = AppColors.red;
        break;
      case BannerTone.ok:
        bg = AppColors.greenBg;
        fg = AppColors.green;
        break;
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppConstants.spacingSm),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppConstants.radiusGroup),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: AppSvgIcon(svgIconPath, size: 18, color: fg),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: fg, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
