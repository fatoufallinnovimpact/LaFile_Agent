import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/cell_row.dart';
import '../../../../core/widgets/grouped_card.dart';
import '../../../../core/widgets/hero_card.dart';
import '../../../../core/widgets/small_button.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../../operations/domain/bloc/operations_bloc.dart';
import '../../../scanner/presentation/pages/scan_camera_page.dart';

/// Poste Balises — Pose des balises GPS sur les camions en transit.
class BalisePage extends StatelessWidget {
  const BalisePage({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale;
    return BlocBuilder<OperationsBloc, OperationsState>(
      builder: (context, state) {
        final post = state.balisePost;
        final zoneM = post.poseEnZone;

        final atPost = state.rdvs
            .where((r) =>
                (r.status == RdvStatus.balise && r.balisedAtMinutes == null) ||
                state.isBaliseDueInZone(r))
            .toList()
          ..sort((a, b) {
            final ta = a.status == RdvStatus.balise
                ? (a.baliseSlotMinutes ?? a.slotMinutes)
                : a.slotMinutes;
            final tb = b.status == RdvStatus.balise
                ? (b.baliseSlotMinutes ?? b.slotMinutes)
                : b.slotMinutes;
            return ta.compareTo(tb);
          });

        final upcoming = state.rdvs
            .where((r) =>
                r.type == 'transit' &&
                r.balisedAtMinutes == null &&
                !state.isBaliseDueInZone(r) &&
                const {
                  RdvStatus.valide,
                  RdvStatus.enRoute,
                  RdvStatus.entreeZone,
                  RdvStatus.enZone,
                  RdvStatus.appele,
                  RdvStatus.entre,
                  RdvStatus.chargement,
                }.contains(r.status))
            .toList()
          ..sort((a, b) => a.slotMinutes.compareTo(b.slotMinutes));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (zoneM ? 'balise.pose_in_zone_title'.tr() : post.name)
                        .toUpperCase(),
                    style: AppTextStyles.heroLabel,
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              zoneM
                                  ? 'balise.location'.tr()
                                  : 'balise.slot_capacity'.tr(),
                              style: AppTextStyles.smallMuted,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              zoneM
                                  ? state.approachZone.name
                                  : 'balise.poses_count'.tr(namedArgs: {
                                      'count': '${post.capaciteParCreneau}',
                                    }),
                              style: AppTextStyles.kvValue,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'balise.hours'.tr(),
                              style: AppTextStyles.smallMuted,
                            ),
                            const SizedBox(height: 2),
                            Text(post.horaires, style: AppTextStyles.kvValue),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            GroupTitle(
              '${zoneM ? 'balise.in_zone_due'.tr() : 'balise.at_post'.tr()} (${atPost.length})',
            ),
            GroupedCard(
              children: atPost.isEmpty
                  ? [
                      CellRow(
                        child: Text(
                          zoneM
                              ? 'balise.no_transit_zone'.tr()
                              : 'balise.no_truck_post'.tr(),
                          style: AppTextStyles.cellSubtitle,
                        ),
                      ),
                    ]
                  : atPost.map((r) {
                      final timeTxt = r.status == RdvStatus.balise &&
                              r.baliseSlotMinutes != null
                          ? 'balise.slot_prefix'.tr(namedArgs: {
                              'time':
                                  Formatters.formatHhMm(r.baliseSlotMinutes!),
                            })
                          : 'balise.passage_prefix'.tr(namedArgs: {
                              'time': Formatters.formatHhMm(r.slotMinutes),
                            });
                      return CellRow(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.truckPlate,
                                      style: AppTextStyles.cellTitle),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${r.id}, $timeTxt, ${r.regime}',
                                    style: AppTextStyles.cellSubtitle,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacingSm),
                            SmallButton(
                              label: 'common.scan'.tr(),
                              variant: SmallButtonVariant.primary,
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ScanCameraPage(
                                      kind: ScanKind.balise,
                                      targetRdv: r,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    }).toList(),
            ),
            GroupTitle(
              zoneM
                  ? 'balise.upcoming_transits'.tr()
                  : 'balise.upcoming_slots'.tr(),
            ),
            GroupedCard(
              children: upcoming.isEmpty
                  ? [
                      CellRow(
                        child: Text(
                          'common.none'.tr(),
                          style: AppTextStyles.cellSubtitle,
                        ),
                      ),
                    ]
                  : upcoming.map((r) {
                      final title = zoneM
                          ? '${'balise.passage_cap'.tr(namedArgs: {'time': Formatters.formatHhMm(r.slotMinutes)})}, ${r.truckPlate}'
                          : '${Formatters.formatHhMm(r.baliseSlotMinutes ?? r.slotMinutes)}, ${r.truckPlate}';
                      return CellRow(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title, style: AppTextStyles.cellTitle),
                                  const SizedBox(height: 2),
                                  Text(r.id, style: AppTextStyles.cellSubtitle),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacingSm),
                            StatusChip.fromRdvStatus(r.status),
                          ],
                        ),
                      );
                    }).toList(),
            ),
          ],
        );
      },
    );
  }
}
