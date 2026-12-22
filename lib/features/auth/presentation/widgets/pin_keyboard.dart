import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_svg_icon.dart';

/// Pavé numérique circulaire pour la saisie du code à 6 chiffres (`.pinpad`).
class PinKeyboard extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;

  const PinKeyboard({
    super.key,
    required this.onDigit,
    required this.onDelete,
  });

  static const List<List<String>> _keys = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['', '0', 'del'],
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        children: _keys.map((row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row.map((key) {
                if (key.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 13),
                    child: SizedBox(
                      width: AppConstants.pinKeySize,
                      height: AppConstants.pinKeySize,
                    ),
                  );
                }
                final isDel = key == 'del';
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  child: Material(
                    color: isDel ? AppColors.transparent : AppColors.card,
                    shape: CircleBorder(
                      side: isDel
                          ? BorderSide.none
                          : const BorderSide(color: AppColors.sep),
                    ),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: isDel ? onDelete : () => onDigit(key),
                      child: SizedBox(
                        width: AppConstants.pinKeySize,
                        height: AppConstants.pinKeySize,
                        child: Center(
                          child: isDel
                              ? const AppSvgIcon(
                                  AppConstants.icBack,
                                  size: 22,
                                  color: AppColors.text2,
                                )
                              : Text(key, style: AppTextStyles.pinKeyDigit),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }
}
