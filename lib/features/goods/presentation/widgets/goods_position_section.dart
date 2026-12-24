import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/network/app_params_cubit.dart';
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

/// Section Position (Par zone ou Point GPS exact avec carte Google Maps native Android/iOS).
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
    final appParams = context.watch<AppParamsCubit>().state;
    final lat = goods.gps != null ? double.tryParse(goods.gps!.lat) : null;
    final lon = goods.gps != null ? double.tryParse(goods.gps!.lon) : null;
    final hasCoords = lat != null && lon != null;
    final showGoogleMap =
        hasCoords && appParams.isGoogleMapsActiveForCurrentPlatform;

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
          if (showGoogleMap) ...[
            const SizedBox(height: AppConstants.spacingMd),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppConstants.radiusGroup),
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.sep),
                  borderRadius: BorderRadius.circular(AppConstants.radiusGroup),
                ),
                child: GoogleMap(
                  key: ValueKey('gmap_${goods.gps!.lat}_${goods.gps!.lon}'),
                  initialCameraPosition: CameraPosition(
                    target: LatLng(lat, lon),
                    zoom: 17.0,
                  ),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: true,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                  markers: {
                    Marker(
                      markerId: MarkerId('goods_${goods.id}'),
                      position: LatLng(lat, lon),
                      infoWindow: InfoWindow(
                        title: goods.number,
                        snippet: '${goods.gps!.lat}, ${goods.gps!.lon}',
                      ),
                    ),
                  },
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
