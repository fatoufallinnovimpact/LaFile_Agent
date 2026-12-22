import 'package:flutter/material.dart';
import '../../features/goods/data/models/goods_model.dart';
import '../../features/operations/data/models/rdv_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

enum ChipTone { navy, blue, green, amber, red, orange, grey }

/// Puce de statut arrondie avec pastille colorée (`.chip`).
class StatusChip extends StatelessWidget {
  final String label;
  final ChipTone tone;
  final bool showDot;

  const StatusChip({
    super.key,
    required this.label,
    required this.tone,
    this.showDot = true,
  });

  factory StatusChip.fromRdvStatus(RdvStatus status) {
    switch (status) {
      case RdvStatus.demande:
      case RdvStatus.aAffecter:
      case RdvStatus.entreeZone:
      case RdvStatus.balise:
        return StatusChip(label: status.label, tone: ChipTone.amber);
      case RdvStatus.valide:
      case RdvStatus.enZone:
        return StatusChip(label: status.label, tone: ChipTone.navy);
      case RdvStatus.enRoute:
        return StatusChip(label: status.label, tone: ChipTone.blue);
      case RdvStatus.appele:
        return StatusChip(label: status.label, tone: ChipTone.orange);
      case RdvStatus.entre:
      case RdvStatus.chargement:
      case RdvStatus.enleve:
        return StatusChip(label: status.label, tone: ChipTone.green);
      case RdvStatus.absent:
      case RdvStatus.refuse:
        return StatusChip(label: status.label, tone: ChipTone.red);
      case RdvStatus.sorti:
      case RdvStatus.annule:
        return StatusChip(label: status.label, tone: ChipTone.grey);
    }
  }

  factory StatusChip.fromGoodsStatus(GoodsStatus status, {bool detail = false}) {
    final text = detail ? status.detailLabel : status.shortLabel;
    switch (status) {
      case GoodsStatus.prete:
        return StatusChip(label: text, tone: ChipTone.green);
      case GoodsStatus.attente:
        return StatusChip(label: text, tone: ChipTone.amber);
      case GoodsStatus.enlevee:
      case GoodsStatus.livree:
        return StatusChip(label: text, tone: ChipTone.grey);
    }
  }

  (Color bg, Color fg) get _colors {
    switch (tone) {
      case ChipTone.navy:
        return (AppColors.navy3, AppColors.navy);
      case ChipTone.blue:
        return (AppColors.blueBg, AppColors.blue);
      case ChipTone.green:
        return (AppColors.greenBg, AppColors.green);
      case ChipTone.amber:
        return (AppColors.amberBg, AppColors.amber);
      case ChipTone.red:
        return (AppColors.redBg, AppColors.red);
      case ChipTone.orange:
        return (AppColors.orangeBg, AppColors.orangeText);
      case ChipTone.grey:
        return (AppColors.greyBg, AppColors.grey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors;
    return Container(
      height: AppConstants.chipHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingSm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppConstants.radiusChip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: fg.withValues(alpha: 0.9),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: fg,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
