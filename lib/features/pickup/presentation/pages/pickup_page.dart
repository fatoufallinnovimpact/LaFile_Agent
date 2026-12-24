import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/big_button.dart';
import '../../../../core/widgets/cell_row.dart';
import '../../../../core/widgets/grouped_card.dart';
import '../../../../core/widgets/small_button.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../goods/data/models/goods_model.dart';
import '../../../goods/data/repositories/goods_repository.dart';
import '../../../goods/domain/bloc/goods_bloc.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../../scanner/presentation/pages/scan_camera_page.dart';
import '../../domain/bloc/pickup_bloc.dart';

/// Poste Enlèvement — connecté à `POST /v1/agents/pickup` et `GET /v1/agents/goods`.
class PickupPage extends StatelessWidget {
  const PickupPage({super.key});

  void _openPickupScanner(BuildContext context, {String? goodsNumber}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScanCameraPage(
          kind: ScanKind.pickup,
          targetGoodsNumber: goodsNumber,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final goodsRepo = context.read<GoodsRepository>();
    final goodsState = context.watch<GoodsBloc>().state;
    final pickupState = context.watch<PickupBloc>().state;

    final readyGoods = goodsState.items
        .where((g) => g.status == GoodsStatus.prete)
        .toList();
    final recentPickups = pickupState.recentPickups;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AlertBanner(
          tone: BannerTone.info,
          svgIconPath: AppConstants.icInfo,
          text: 'pickup.banner'.tr(),
        ),
        BigButton(
          label: 'scanner.kind_pickup'.tr(),
          svgIconPath: AppConstants.icScan,
          variant: BigButtonVariant.primary,
          onPressed: () => _openPickupScanner(context),
        ),
        GroupTitle(
          'pickup.trucks_loading'
              .tr(namedArgs: {'count': '${readyGoods.length}'}),
        ),
        GroupedCard(
          children: readyGoods.isEmpty
              ? [
                  CellRow(
                    child: Text(
                      'pickup.no_trucks_loading'.tr(),
                      style: AppTextStyles.cellSubtitle,
                    ),
                  ),
                ]
              : readyGoods.map((g) {
                  final place = goodsRepo.describePlace(g);
                  return CellRow(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                g.number,
                                style: AppTextStyles.cellTitle,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${g.bl.isNotEmpty ? '${g.bl}, ' : ''}$place',
                                style: AppTextStyles.cellSubtitle,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacingSm),
                        SmallButton(
                          label: 'common.scan'.tr(),
                          variant: SmallButtonVariant.primary,
                          onPressed: () => _openPickupScanner(
                            context,
                            goodsNumber: g.number,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
        ),
        GroupTitle('pickup.recent_pickups'.tr()),
        GroupedCard(
          children: recentPickups.isEmpty
              ? [
                  CellRow(
                    child: Text(
                      'common.none'.tr(),
                      style: AppTextStyles.cellSubtitle,
                    ),
                  ),
                ]
              : recentPickups.map((item) {
                  return CellRow(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.label,
                                style: AppTextStyles.cellTitle,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${Formatters.formatHhMm(item.timeMinutes)}${item.detail.isNotEmpty ? ' · ${item.detail}' : ''}',
                                style: AppTextStyles.cellSubtitle,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacingSm),
                        StatusChip(
                          label: item.ok
                              ? 'goods.status_picked'.tr()
                              : 'scanner.refused'.tr(),
                          tone: item.ok ? ChipTone.green : ChipTone.red,
                        ),
                      ],
                    ),
                  );
                }).toList(),
        ),
      ],
    );
  }
}
