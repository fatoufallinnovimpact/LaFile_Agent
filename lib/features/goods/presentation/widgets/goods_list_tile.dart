import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/cell_row.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../data/models/goods_model.dart';

/// Ligne d'une marchandise dans la liste groupée.
class GoodsListTile extends StatelessWidget {
  final GoodsModel goods;
  final String subtitle;
  final VoidCallback onTap;

  const GoodsListTile({
    super.key,
    required this.goods,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CellRow(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(goods.number, style: AppTextStyles.cellTitle),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.cellSubtitle),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spacingSm),
          StatusChip.fromGoodsStatus(goods.status),
          const SizedBox(width: 6),
          const AppSvgIcon(
            AppConstants.icChev,
            size: 16,
            color: AppColors.text3,
          ),
        ],
      ),
    );
  }
}
