import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/hero_card.dart';
import '../../../operations/data/models/rdv_model.dart';
import 'capacity_meter.dart';

/// Carte héro d'occupation en temps réel de la zone d'approche.
class ZoneOccupancyCard extends StatelessWidget {
  final ApproachZone zone;
  final int occupancy;

  const ZoneOccupancyCard({
    super.key,
    required this.zone,
    required this.occupancy,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    final ratio = zone.capacite > 0 ? occupancy / zone.capacite : 0.0;

    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(zone.name.toUpperCase(), style: AppTextStyles.heroLabel),
              Text(zone.horaires, style: AppTextStyles.smallMuted),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$occupancy', style: AppTextStyles.bigNum),
              Text(
                ' / ${zone.capacite}',
                style: AppTextStyles.bigNumSuffix,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),
          CapacityMeter(
            ratio: ratio,
            warn: ratio > AppConstants.occupancyWarnThreshold,
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Text(
            'zone.occupancy_hint'.tr(namedArgs: {
              'duration': Formatters.formatDuration(zone.avanceMaxMinutes),
            }),
            style: AppTextStyles.smallMuted,
          ),
        ],
      ),
    );
  }
}
