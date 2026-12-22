import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/cell_row.dart';
import '../../../../core/widgets/grouped_card.dart';
import '../../../../core/widgets/small_button.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../goods/data/repositories/goods_repository.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../../operations/data/repositories/operations_repository.dart';
import '../../../operations/domain/bloc/operations_bloc.dart';
import '../../../scanner/presentation/pages/scan_camera_page.dart';

/// Poste Enlèvement — Camions au chargement et derniers enlèvements.
class PickupPage extends StatelessWidget {
  const PickupPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final goodsRepo = context.read<GoodsRepository>();
    final opsRepo = context.read<OperationsRepository>();

    return BlocBuilder<OperationsBloc, OperationsState>(
      builder: (context, state) {
        final loadingList = state.rdvs
            .where((r) =>
                r.status == RdvStatus.entre || r.status == RdvStatus.chargement)
            .toList();

        final recentDone = state.rdvs
            .where((r) => r.pickedAtMinutes != null)
            .toList()
          ..sort((a, b) =>
              (b.pickedAtMinutes ?? 0).compareTo(a.pickedAtMinutes ?? 0));
        final latest = recentDone.take(6).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AlertBanner(
              tone: BannerTone.info,
              svgIconPath: AppConstants.icInfo,
              text: 'pickup.banner'.tr(),
            ),
            GroupTitle(
              'pickup.trucks_loading'
                  .tr(namedArgs: {'count': '${loadingList.length}'}),
            ),
            GroupedCard(
              children: loadingList.isEmpty
                  ? [
                      CellRow(
                        child: Text(
                          'pickup.no_trucks_loading'.tr(),
                          style: AppTextStyles.cellSubtitle,
                        ),
                      ),
                    ]
                  : loadingList.map((r) {
                      final place = r.goodsId != null
                          ? goodsRepo
                              .describePlace(goodsRepo.getById(r.goodsId))
                          : r.type == 'vide_retour'
                              ? 'pickup.empty_area'.tr()
                              : 'pickup.no_position'.tr();
                      final since = r.loadStartMinutes != null
                          ? ', ${'pickup.since'.tr(namedArgs: {'duration': Formatters.formatDuration(state.nowMinutes - r.loadStartMinutes!)})}'
                          : '';
                      return CellRow(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${r.truckPlate}, ${opsRepo.goodsLabelFor(r)}',
                                    style: AppTextStyles.cellTitle,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${r.id}, ${Formatters.formatOpLabel(r.type)}, $place$since',
                                    style: AppTextStyles.cellSubtitle,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacingSm),
                            if (r.status == RdvStatus.chargement)
                              SmallButton(
                                label: 'common.scan'.tr(),
                                variant: SmallButtonVariant.primary,
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ScanCameraPage(
                                        kind: ScanKind.pickup,
                                        targetRdv: r,
                                      ),
                                    ),
                                  );
                                },
                              )
                            else
                              StatusChip.fromRdvStatus(r.status),
                          ],
                        ),
                      );
                    }).toList(),
            ),
            GroupTitle('pickup.recent_pickups'.tr()),
            GroupedCard(
              children: latest.isEmpty
                  ? [
                      CellRow(
                        child: Text(
                          'common.none'.tr(),
                          style: AppTextStyles.cellSubtitle,
                        ),
                      ),
                    ]
                  : latest.map((r) {
                      return CellRow(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    opsRepo.goodsLabelFor(r),
                                    style: AppTextStyles.cellTitle,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${r.id}, ${Formatters.formatHhMm(r.pickedAtMinutes!)}',
                                    style: AppTextStyles.cellSubtitle,
                                  ),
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
