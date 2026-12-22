import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/widgets/app_svg_icon.dart';

/// Zone aperçu photo (`.photo`) affichant la vraie photo prise ou un aperçu par défaut.
class PhotoPreviewBox extends StatelessWidget {
  final String label;
  final String? photoPath;
  final VoidCallback? onRetake;

  const PhotoPreviewBox({
    super.key,
    required this.label,
    this.photoPath,
    this.onRetake,
  });

  @override
  Widget build(BuildContext context) {
    final hasFile = photoPath != null && File(photoPath!).existsSync();

    if (hasFile) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppConstants.radiusGroup),
        child: Container(
          height: 190,
          decoration: BoxDecoration(
            color: AppColors.photoBg,
            borderRadius: BorderRadius.circular(AppConstants.radiusGroup),
            border: Border.all(color: AppColors.sep),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(
                File(photoPath!),
                fit: BoxFit.cover,
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingMd,
                    vertical: AppConstants.spacingSm,
                  ),
                  color: AppColors.viewfinderBg.withValues(alpha: 0.72),
                  child: Row(
                    children: [
                      const AppSvgIcon(
                        AppConstants.icCamera,
                        size: 16,
                        color: AppColors.white,
                      ),
                      const SizedBox(width: AppConstants.spacingSm),
                      Expanded(
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      if (onRetake != null)
                        GestureDetector(
                          onTap: onRetake,
                          child: Text(
                            'goods.retake_photo'.tr(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.orange,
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
      );
    }

    return Container(
      height: AppConstants.photoPreviewHeight,
      decoration: BoxDecoration(
        color: AppColors.photoBg,
        borderRadius: BorderRadius.circular(AppConstants.radiusGroup),
        border: Border.all(color: AppColors.sep),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppSvgIcon(
              AppConstants.icCamera,
              size: 18,
              color: AppColors.text2,
            ),
            const SizedBox(width: AppConstants.spacingSm),
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppColors.text2),
            ),
          ],
        ),
      ),
    );
  }
}
