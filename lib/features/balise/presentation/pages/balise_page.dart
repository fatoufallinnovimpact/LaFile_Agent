import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/big_button.dart';
import '../../../../core/widgets/cell_row.dart';
import '../../../../core/widgets/grouped_card.dart';
import '../../../../core/widgets/hero_card.dart';
import '../../../../core/widgets/small_button.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../auth/domain/bloc/auth_bloc.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../../scanner/presentation/pages/scan_camera_page.dart';
import '../../data/models/balise_models.dart';
import '../../domain/bloc/balise_bloc.dart';

/// Poste Balises — connecté aux endpoints réels `/v1/agents/beacons/expected` et `/v1/agents/beacons`.
class BalisePage extends StatefulWidget {
  const BalisePage({super.key});

  @override
  State<BalisePage> createState() => _BalisePageState();
}

class _BalisePageState extends State<BalisePage> {
  @override
  void initState() {
    super.initState();
    final state = context.read<BaliseBloc>().state;
    if (state.expected == null && !state.isLoading) {
      final authState = context.read<AuthBloc>().state;
      final site = authState is AuthAuthenticated ? authState.user.site : null;
      context.read<BaliseBloc>().add(BaliseInitializedForAgent(agentSite: site));
    }
  }

  void _openBaliseScanner({String? targetPlaque}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScanCameraPage(
          kind: ScanKind.balise,
          targetPlaque: targetPlaque,
        ),
      ),
    );
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return '';
    return Formatters.formatHhMm(dt.hour * 60 + dt.minute);
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return BlocBuilder<BaliseBloc, BaliseState>(
      builder: (context, state) {
        if (state.isLoading && state.expected == null) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 64),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.navy),
            ),
          );
        }

        final post = state.postInfo;
        final expected = state.expected;
        final zoneM = expected?.poseEnZone ?? true;
        final atPost = expected?.atPost ?? const <BaliseTruckItem>[];
        final upcoming = expected?.upcoming ?? const <BaliseTruckItem>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (zoneM
                            ? 'balise.pose_in_zone_title'.tr()
                            : (post.name.isNotEmpty
                                ? post.name
                                : 'nav.balise'.tr()))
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
                                  ? (post.locationName.isNotEmpty
                                      ? post.locationName
                                      : 'nav.zone_title'.tr())
                                  : 'balise.poses_count'.tr(namedArgs: {
                                      'count': '${post.capaciteParCreneau}',
                                    }),
                              style: AppTextStyles.kvValue,
                            ),
                          ],
                        ),
                      ),
                      if (post.horaires.isNotEmpty)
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
            BigButton(
              label: 'scanner.kind_balise'.tr(),
              svgIconPath: AppConstants.icScan,
              variant: BigButtonVariant.primary,
              onPressed: () => _openBaliseScanner(),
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
                      final timeStr = r.baliseSlotTime != null
                          ? 'balise.slot_prefix'.tr(namedArgs: {
                              'time': _formatDateTime(r.baliseSlotTime),
                            })
                          : (r.slotTime != null
                              ? 'balise.passage_prefix'.tr(namedArgs: {
                                  'time': _formatDateTime(r.slotTime),
                                })
                              : '');
                      final subParts = <String>[
                        if (r.reference.isNotEmpty) r.reference,
                        if (timeStr.isNotEmpty) timeStr,
                        if (r.regime.isNotEmpty) r.regime,
                      ];

                      return CellRow(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.plaque,
                                    style: AppTextStyles.cellTitle,
                                  ),
                                  if (subParts.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      subParts.join(', '),
                                      style: AppTextStyles.cellSubtitle,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacingSm),
                            SmallButton(
                              label: 'common.scan'.tr(),
                              variant: SmallButtonVariant.primary,
                              onPressed: () => _openBaliseScanner(
                                targetPlaque: r.plaque,
                              ),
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
                      final t = _formatDateTime(r.baliseSlotTime ?? r.slotTime);
                      final title = t.isNotEmpty
                          ? (zoneM
                              ? '${'balise.passage_cap'.tr(namedArgs: {'time': t})}, ${r.plaque}'
                              : '$t, ${r.plaque}')
                          : r.plaque;
                      return CellRow(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title, style: AppTextStyles.cellTitle),
                                  if (r.reference.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      r.reference,
                                      style: AppTextStyles.cellSubtitle,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (r.status.isNotEmpty) ...[
                              const SizedBox(width: AppConstants.spacingSm),
                              StatusChip(label: r.status, tone: ChipTone.blue),
                            ],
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
