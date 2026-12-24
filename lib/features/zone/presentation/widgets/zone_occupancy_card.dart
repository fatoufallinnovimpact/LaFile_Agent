import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/hero_card.dart';
import '../../data/models/zone_models.dart';
import 'capacity_meter.dart';

/// Carte héro d'occupation en temps réel de la zone d'approche (données API `/v1/agents/zones/{id}`).
class ZoneOccupancyCard extends StatelessWidget {
  final ZoneInfoModel zone;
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
              Expanded(
                child: Text(
                  zone.nom.toUpperCase(),
                  style: AppTextStyles.heroLabel,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (zone.horaires.isNotEmpty)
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
              'duration': Formatters.formatDuration(zone.avanceMaxMin),
            }),
            style: AppTextStyles.smallMuted,
          ),
        ],
      ),
    );
  }
}
