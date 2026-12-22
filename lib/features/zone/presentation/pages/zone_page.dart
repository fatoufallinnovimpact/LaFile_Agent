import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/big_button.dart';
import '../../../../core/widgets/cell_row.dart';
import '../../../../core/widgets/grouped_card.dart';
import '../../../../core/widgets/mobile_input.dart';
import '../../../../core/widgets/small_button.dart';
import '../../../agent_shell/domain/bloc/agent_shell_bloc.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../../operations/domain/bloc/operations_bloc.dart';
import '../../../scanner/presentation/pages/scan_camera_page.dart';
import '../../../scanner/presentation/pages/scan_result_page.dart';
import '../widgets/zone_occupancy_card.dart';

/// Poste Zone d'approche — Contrôle entrées / sorties et occupation.
class ZonePage extends StatefulWidget {
  const ZonePage({super.key});

  @override
  State<ZonePage> createState() => _ZonePageState();
}

class _ZonePageState extends State<ZonePage> {
  final TextEditingController _plateController = TextEditingController();

  @override
  void dispose() {
    _plateController.dispose();
    super.dispose();
  }

  void _openScanner(ScanKind kind) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ScanCameraPage(kind: kind)),
    );
  }

  void _dispatchAndOpenResult(OperationsEvent event) {
    final opsBloc = context.read<OperationsBloc>();
    opsBloc.add(event);
    context.read<AgentShellBloc>().add(const AgentShellOfflineActionQueued());
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ScanResultPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return BlocBuilder<OperationsBloc, OperationsState>(
      builder: (context, state) {
        final z = state.approachZone;
        final atEntrance =
            state.rdvs.where((r) => r.status == RdvStatus.entreeZone).toList();
        final calledExits = state.rdvs
            .where((r) =>
                r.status == RdvStatus.appele && r.zoneExitAtMinutes == null)
            .toList();
        final inside = state.rdvs
            .where((r) => r.status == RdvStatus.enZone && r.zoneId == z.id)
            .toList()
          ..sort((a, b) => a.slotMinutes.compareTo(b.slotMinutes));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ZoneOccupancyCard(zone: z, occupancy: state.zoneOccupancy),
            BigButton(
              label: 'zone.scan_entry'.tr(),
              svgIconPath: AppConstants.icScan,
              variant: BigButtonVariant.primary,
              onPressed: () => _openScanner(ScanKind.entry),
            ),
            const SizedBox(height: 10),
            BigButton(
              label: 'zone.scan_exit'.tr(),
              svgIconPath: AppConstants.icScan,
              variant: BigButtonVariant.secondary,
              onPressed: () => _openScanner(ScanKind.exit),
            ),
            GroupTitle('zone.enter_plate'.tr()),
            Row(
              children: [
                Expanded(
                  child: MobileInput(
                    controller: _plateController,
                    placeholder: 'DK-1234-AB',
                    textCapitalization: TextCapitalization.characters,
                    onSubmitted: (v) => _dispatchAndOpenResult(
                      OperationsPlateEntrySubmitted(v),
                    ),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingSm),
                SmallButton(
                  label: 'common.ok'.tr(),
                  height: AppConstants.inputHeight,
                  variant: SmallButtonVariant.primary,
                  onPressed: () => _dispatchAndOpenResult(
                    OperationsPlateEntrySubmitted(_plateController.text),
                  ),
                ),
              ],
            ),
            GroupFooter('zone.plate_footer'.tr()),
            GroupTitle(
              'zone.at_entrance'.tr(namedArgs: {'count': '${atEntrance.length}'}),
            ),
            GroupedCard(
              children: atEntrance.isEmpty
                  ? [
                      CellRow(
                        child: Text(
                          'zone.no_truck_entrance'.tr(),
                          style: AppTextStyles.cellSubtitle,
                        ),
                      ),
                    ]
                  : atEntrance.map((r) {
                      return CellRow(
                        onTap: () => _dispatchAndOpenResult(
                          OperationsZoneEntryScanned(r),
                        ),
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
                                    '${r.id}, ${'zone.slot_time'.tr(namedArgs: {'time': Formatters.formatHhMm(r.slotMinutes)})}'
                                    '${r.arrivedAtMinutes != null ? ', ${'zone.arrived_at'.tr(namedArgs: {'time': Formatters.formatHhMm(r.arrivedAtMinutes!)})}' : ''}',
                                    style: AppTextStyles.cellSubtitle,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacingSm),
                            SmallButton(
                              label: 'common.scan'.tr(),
                              variant: SmallButtonVariant.primary,
                              onPressed: () => _dispatchAndOpenResult(
                                OperationsZoneEntryScanned(r),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
            ),
            GroupTitle(
              'zone.called_exits'
                  .tr(namedArgs: {'count': '${calledExits.length}'}),
            ),
            GroupedCard(
              children: calledExits.isEmpty
                  ? [
                      CellRow(
                        child: Text(
                          'zone.no_called_exits'.tr(),
                          style: AppTextStyles.cellSubtitle,
                        ),
                      ),
                    ]
                  : calledExits.map((r) {
                      return CellRow(
                        onTap: () => _dispatchAndOpenResult(
                          OperationsZoneExitScanned(r),
                        ),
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
                                    '${r.id}, ${'zone.towards_gate'.tr(namedArgs: {'gate': r.gateName})}',
                                    style: AppTextStyles.cellSubtitle,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacingSm),
                            SmallButton(
                              label: 'zone.exit_btn'.tr(),
                              variant: SmallButtonVariant.orange,
                              onPressed: () => _dispatchAndOpenResult(
                                OperationsZoneExitScanned(r),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
            ),
            GroupTitle(
              'zone.inside_zone'.tr(namedArgs: {'count': '${inside.length}'}),
            ),
            GroupedCard(
              children: inside.isEmpty
                  ? [
                      CellRow(
                        child: Text(
                          'zone.empty_zone'.tr(),
                          style: AppTextStyles.cellSubtitle,
                        ),
                      ),
                    ]
                  : inside.map((r) {
                      return CellRow(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.truckPlate, style: AppTextStyles.cellTitle),
                            const SizedBox(height: 2),
                            Text(
                              '${r.id}, ${r.gateName}, ${'zone.slot_time'.tr(namedArgs: {'time': Formatters.formatHhMm(r.slotMinutes)})}',
                              style: AppTextStyles.cellSubtitle,
                            ),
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
