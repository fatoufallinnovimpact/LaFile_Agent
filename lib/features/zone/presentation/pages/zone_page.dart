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
import '../../../../core/widgets/mobile_input.dart';
import '../../../../core/widgets/small_button.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../auth/domain/bloc/auth_bloc.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../../scanner/presentation/pages/scan_camera_page.dart';
import '../../../scanner/presentation/pages/scan_result_page.dart';
import '../../data/models/zone_models.dart';
import '../../domain/bloc/zone_bloc.dart';
import '../widgets/zone_occupancy_card.dart';

/// Poste Zone d'approche — connecté aux endpoints réels `/v1/agents/zones/*` et WebSocket `/realtime`.
class ZonePage extends StatefulWidget {
  const ZonePage({super.key});

  @override
  State<ZonePage> createState() => _ZonePageState();
}

class _ZonePageState extends State<ZonePage> {
  final TextEditingController _plateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final zoneState = context.read<ZoneBloc>().state;
    if (zoneState.dashboard == null && !zoneState.isLoading) {
      final authState = context.read<AuthBloc>().state;
      final site = authState is AuthAuthenticated ? authState.user.site : null;
      context.read<ZoneBloc>().add(ZoneInitializedForAgent(agentSite: site));
    }
  }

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

  void _submitEntry({String? qr, String? plaque}) {
    final p = plaque?.trim() ?? '';
    final q = qr?.trim() ?? '';
    if (p.isEmpty && q.isEmpty) return;
    context.read<ZoneBloc>().add(
          ZoneEntrySubmitted(
            qr: q.isNotEmpty ? q : null,
            plaque: p.isNotEmpty ? p : null,
            languageCode: context.locale.languageCode,
          ),
        );
  }

  void _submitExit({String? qr, String? plaque}) {
    final p = plaque?.trim() ?? '';
    final q = qr?.trim() ?? '';
    if (p.isEmpty && q.isEmpty) return;
    context.read<ZoneBloc>().add(
          ZoneExitSubmitted(
            qr: q.isNotEmpty ? q : null,
            plaque: p.isNotEmpty ? p : null,
            languageCode: context.locale.languageCode,
          ),
        );
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return '';
    return Formatters.formatHhMm(dt.hour * 60 + dt.minute);
  }

  String _truckSubtitle(ZoneTruckItem r) {
    final parts = <String>[];
    if (r.reference.isNotEmpty) parts.add(r.reference);
    if (r.gateName.isNotEmpty) {
      parts.add('zone.towards_gate'.tr(namedArgs: {'gate': r.gateName}));
    }
    if (r.slotTime != null) {
      parts.add(
        'zone.slot_time'.tr(namedArgs: {'time': _formatDateTime(r.slotTime)}),
      );
    }
    if (r.arrivedAt != null) {
      parts.add(
        'zone.arrived_at'
            .tr(namedArgs: {'time': _formatDateTime(r.arrivedAt)}),
      );
    }
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return BlocConsumer<ZoneBloc, ZoneState>(
      listenWhen: (prev, curr) =>
          prev.scanSequence != curr.scanSequence && curr.lastScanResult != null,
      listener: (context, state) {
        // Ne pousse ScanResultPage depuis ZonePage que si ZonePage est l'écran actif
        // (sinon c'est ScanCameraPage qui gère la navigation vers ScanResultPage).
        if (ModalRoute.of(context)?.isCurrent != true) return;
        final result = state.lastScanResult;
        if (result == null) return;
        _plateController.clear();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ScanResultPage(overrideResult: result),
          ),
        );
      },
      builder: (context, state) {
        if (state.isLoading && state.dashboard == null) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 64),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.navy),
            ),
          );
        }

        final dashboard = state.dashboard;
        final zone = dashboard?.zone;
        final attendus = dashboard?.attendus ?? const <ZoneTruckItem>[];
        final calledExits = dashboard?.calledExits ?? const <ZoneTruckItem>[];
        final presents = dashboard?.presents ?? const <ZoneTruckItem>[];
        final passages = dashboard?.passages ?? const <ZonePassageItem>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (zone != null)
              ZoneOccupancyCard(
                zone: zone,
                occupancy: dashboard?.occupation ?? 0,
              ),
            BigButton(
              label: 'zone.scan_entry'.tr(),
              svgIconPath: AppConstants.icScan,
              variant: BigButtonVariant.primary,
              onPressed: state.isScanning
                  ? null
                  : () => _openScanner(ScanKind.entry),
            ),
            const SizedBox(height: 10),
            BigButton(
              label: 'zone.scan_exit'.tr(),
              svgIconPath: AppConstants.icScan,
              variant: BigButtonVariant.secondary,
              onPressed: state.isScanning
                  ? null
                  : () => _openScanner(ScanKind.exit),
            ),
            GroupTitle('zone.enter_plate'.tr()),
            Row(
              children: [
                Expanded(
                  child: MobileInput(
                    controller: _plateController,
                    placeholder: 'DK-1234-AB',
                    textCapitalization: TextCapitalization.characters,
                    onSubmitted: (v) => _submitEntry(plaque: v),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingSm),
                SmallButton(
                  label: state.isScanning ? '...' : 'common.ok'.tr(),
                  height: AppConstants.inputHeight,
                  variant: SmallButtonVariant.primary,
                  onPressed: state.isScanning
                      ? null
                      : () => _submitEntry(plaque: _plateController.text),
                ),
              ],
            ),
            GroupFooter('zone.plate_footer'.tr()),
            GroupTitle(
              'zone.at_entrance'.tr(namedArgs: {'count': '${attendus.length}'}),
            ),
            GroupedCard(
              children: attendus.isEmpty
                  ? [
                      CellRow(
                        child: Text(
                          'zone.no_truck_entrance'.tr(),
                          style: AppTextStyles.cellSubtitle,
                        ),
                      ),
                    ]
                  : attendus.map((r) {
                      return CellRow(
                        onTap: () => _submitEntry(qr: r.qr, plaque: r.plaque),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.plaque, style: AppTextStyles.cellTitle),
                                  const SizedBox(height: 2),
                                  Text(
                                    _truckSubtitle(r),
                                    style: AppTextStyles.cellSubtitle,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacingSm),
                            SmallButton(
                              label: 'common.scan'.tr(),
                              variant: SmallButtonVariant.primary,
                              onPressed: () =>
                                  _submitEntry(qr: r.qr, plaque: r.plaque),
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
                        onTap: () => _submitExit(qr: r.qr, plaque: r.plaque),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.plaque, style: AppTextStyles.cellTitle),
                                  const SizedBox(height: 2),
                                  Text(
                                    _truckSubtitle(r),
                                    style: AppTextStyles.cellSubtitle,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacingSm),
                            SmallButton(
                              label: 'zone.exit_btn'.tr(),
                              variant: SmallButtonVariant.orange,
                              onPressed: () =>
                                  _submitExit(qr: r.qr, plaque: r.plaque),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
            ),
            GroupTitle(
              'zone.inside_zone'.tr(namedArgs: {'count': '${presents.length}'}),
            ),
            GroupedCard(
              children: presents.isEmpty
                  ? [
                      CellRow(
                        child: Text(
                          'zone.empty_zone'.tr(),
                          style: AppTextStyles.cellSubtitle,
                        ),
                      ),
                    ]
                  : presents.map((r) {
                      return CellRow(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.plaque, style: AppTextStyles.cellTitle),
                            const SizedBox(height: 2),
                            Text(
                              _truckSubtitle(r),
                              style: AppTextStyles.cellSubtitle,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
            ),
            GroupTitle(
              'zone.recent_passages'
                  .tr(namedArgs: {'count': '${passages.length}'}),
            ),
            GroupedCard(
              children: passages.isEmpty
                  ? [
                      CellRow(
                        child: Text(
                          'zone.no_passages'.tr(),
                          style: AppTextStyles.cellSubtitle,
                        ),
                      ),
                    ]
                  : passages.map((p) {
                      final sensLabel = p.sens.toLowerCase() == 'sortie'
                          ? 'zone.exit_label'.tr()
                          : 'zone.entry_label'.tr();
                      final timeStr = _formatDateTime(p.le);
                      final subParts = <String>[
                        if (p.reference.isNotEmpty) p.reference,
                        sensLabel,
                        if (timeStr.isNotEmpty) timeStr,
                        if (p.detail != null) p.detail!,
                      ];
                      final chipTone = p.isAccepted
                          ? ChipTone.green
                          : (p.isRedirected ? ChipTone.amber : ChipTone.red);
                      final chipLabel = p.isAccepted
                          ? 'scanner.res_accepted_title'.tr()
                          : (p.isRedirected
                              ? 'scanner.res_sent_sandiara_title'.tr()
                              : 'scanner.refused'.tr());

                      return CellRow(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.plaque,
                                    style: AppTextStyles.cellTitle,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    subParts.join(' · '),
                                    style: AppTextStyles.cellSubtitle,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacingSm),
                            StatusChip(label: chipLabel, tone: chipTone),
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
