import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../auth/data/models/agent_user_model.dart';

/// Barre de navigation inférieure filtrée selon les rôles autorisés, avec icônes SVG et badges.
class AgentBottomNav extends StatelessWidget {
  final List<AgentMode> allowedModes;
  final AgentMode activeMode;
  final Map<AgentMode, int> badgeCounts;
  final ValueChanged<AgentMode> onSelected;

  const AgentBottomNav({
    super.key,
    required this.allowedModes,
    required this.activeMode,
    required this.badgeCounts,
    required this.onSelected,
  });

  String _svgForMode(AgentMode mode) {
    switch (mode) {
      case AgentMode.goods:
        return AppConstants.icBox;
      case AgentMode.zone:
        return AppConstants.icScan;
      case AgentMode.pickup:
        return AppConstants.icTruck;
      case AgentMode.balise:
        return AppConstants.icShield;
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.tabBarBg,
        border: Border(top: BorderSide(color: AppColors.sep)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: allowedModes.map((mode) {
              final isSelected = mode == activeMode;
              final count = badgeCounts[mode] ?? 0;
              final color = isSelected ? AppColors.navy : AppColors.text3;

              return Expanded(
                child: InkWell(
                  onTap: () => onSelected(mode),
                  borderRadius: BorderRadius.circular(AppConstants.spacingSm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppConstants.spacingXs,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            AppSvgIcon(
                              _svgForMode(mode),
                              size: 24,
                              color: color,
                            ),
                            if (count > 0)
                              Positioned(
                                top: -6,
                                right: -10,
                                child: Container(
                                  constraints:
                                      const BoxConstraints(minWidth: 16),
                                  height: 16,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppConstants.spacingXs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.orange,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$count',
                                    style: AppTextStyles.badgeText,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          mode.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.tabLabel.copyWith(color: color),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
