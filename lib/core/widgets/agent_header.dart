import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';

/// En-tête mobile commun (`.m-head`).
class AgentHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget leading;
  final Widget? trailing;

  const AgentHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.leading,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.grouped,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 32,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                leading,
                ?trailing,
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(title, style: AppTextStyles.mTitle),
          const SizedBox(height: 2),
          Text(subtitle, style: AppTextStyles.mSub),
        ],
      ),
    );
  }
}
