import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/big_button.dart';
import '../../../../core/widgets/cell_row.dart';
import '../../../../core/widgets/grouped_card.dart';
import '../../../../core/widgets/segmented_pill.dart';
import '../../data/models/goods_model.dart';

/// Section Position (Par zone ou Point GPS exact avec aperçu carte) sur la fiche marchandise.
class GoodsPositionSection extends StatelessWidget {
  final GoodsModel goods;
  final String posMode;
  final List<GoodsZone> zones;
  final bool isLocating;
  final ValueChanged<String> onModeChanged;
  final ValueChanged<String> onZoneSelected;
  final VoidCallback onRecordGps;

  const GoodsPositionSection({
    super.key,
    required this.goods,
    required this.posMode,
    required this.zones,
    this.isLocating = false,
    required this.onModeChanged,
    required this.onZoneSelected,
    required this.onRecordGps,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    final lat = goods.gps != null ? double.tryParse(goods.gps!.lat) : null;
    final lon = goods.gps != null ? double.tryParse(goods.gps!.lon) : null;
    final hasCoords = lat != null && lon != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupTitle('goods.position'.tr()),
        Center(
          child: SegmentedPill<String>(
            items: [
              ('zone', 'goods.by_zone'.tr()),
              ('gps', 'goods.exact_gps'.tr()),
            ],
            selected: posMode,
            onChanged: onModeChanged,
          ),
        ),
        if (posMode == 'zone') ...[
          GroupedCard(
            children: zones.map((z) {
              final selected = goods.zoneId == z.id;
              return CellRow(
                onTap: () => onZoneSelected(z.id),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(z.name, style: AppTextStyles.cellTitle),
                    ),
                    if (selected)
                      const AppSvgIcon(
                        AppConstants.icCheck,
                        size: 20,
                        color: AppColors.navy,
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
          GroupFooter('goods.zone_footer'.tr()),
        ] else ...[
          if (hasCoords) ...[
            const SizedBox(height: AppConstants.spacingMd),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppConstants.radiusGroup),
              child: Container(
                height: 170,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.sep),
                  borderRadius: BorderRadius.circular(AppConstants.radiusGroup),
                ),
                child: FlutterMap(
                  key: ValueKey('${goods.gps!.lat}_${goods.gps!.lon}'),
                  options: MapOptions(
                    initialCenter: LatLng(lat, lon),
                    initialZoom: 16.5,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'com.innovimpactafrica.lafileagent',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(lat, lon),
                          width: 40,
                          height: 40,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.orange,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.white,
                                width: 2.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.shadowLight,
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: AppSvgIcon(
                                AppConstants.icPin,
                                size: 18,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          GroupedCard(
            children: goods.gps != null
                ? [
                    CellKV(label: 'goods.latitude'.tr(), value: goods.gps!.lat),
                    CellKV(label: 'goods.longitude'.tr(), value: goods.gps!.lon),
                    CellKV(
                      label: 'goods.accuracy'.tr(),
                      value: '± ${goods.gps!.accuracyMeters} m',
                    ),
                    CellKV(
                      label: 'goods.recorded_at'.tr(),
                      value:
                          Formatters.formatHhMm(goods.gps!.recordedAtMinutes),
                    ),
                  ]
                : [
                    CellRow(
                      child: Text(
                        'goods.no_gps_point'.tr(),
                        style: AppTextStyles.cellSubtitle,
                      ),
                    ),
                  ],
          ),
          BigButton(
            label: isLocating
                ? 'goods.locating'.tr()
                : 'goods.record_position'.tr(),
            svgIconPath: AppConstants.icPin,
            variant: BigButtonVariant.secondary,
            onPressed: isLocating ? null : onRecordGps,
          ),
        ],
      ],
    );
  }
}
