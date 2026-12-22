import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/agent_header.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/cell_row.dart';
import '../../../../core/widgets/grouped_card.dart';
import '../../../../core/widgets/mobile_input.dart';
import '../../../agent_shell/domain/bloc/agent_shell_bloc.dart';
import '../../../auth/domain/bloc/auth_bloc.dart';
import '../../../goods/domain/bloc/goods_bloc.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../../operations/data/repositories/operations_repository.dart';
import '../../../operations/domain/bloc/operations_bloc.dart';
import '../widgets/scanner_viewfinder.dart';
import 'scan_result_page.dart';

class _SimScanOption {
  final String title;
  final String subtitle;
  final VoidCallback onSelect;

  const _SimScanOption({
    required this.title,
    required this.subtitle,
    required this.onSelect,
  });
}

/// Écran Caméra / Viseur QR Code.
class ScanCameraPage extends StatefulWidget {
  final ScanKind kind;
  final RdvModel? targetRdv;

  const ScanCameraPage({
    super.key,
    required this.kind,
    this.targetRdv,
  });

  @override
  State<ScanCameraPage> createState() => _ScanCameraPageState();
}

class _ScanCameraPageState extends State<ScanCameraPage> {
  final TextEditingController _baliseController = TextEditingController();

  @override
  void dispose() {
    _baliseController.dispose();
    super.dispose();
  }

  void _dispatchAndShowResult(
    OperationsEvent event, {
    bool refreshGoods = false,
    bool queueOffline = true,
  }) {
    context.read<OperationsBloc>().add(event);
    if (refreshGoods) {
      context.read<GoodsBloc>().add(const GoodsLoaded());
    }
    if (queueOffline) {
      context.read<AgentShellBloc>().add(const AgentShellOfflineActionQueued());
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ScanResultPage()),
    );
  }

  RdvModel? _findMatchingRdv(String rawCode, List<RdvModel> rdvs) {
    final normalized = rawCode.trim().toUpperCase();
    for (final r in rdvs) {
      if (normalized == r.id.toUpperCase() ||
          normalized == r.truckPlate.toUpperCase() ||
          (r.goodsId != null && normalized == r.goodsId!.toUpperCase()) ||
          normalized.contains(r.id.toUpperCase()) ||
          normalized.contains(r.truckPlate.toUpperCase())) {
        return r;
      }
    }
    return null;
  }

  void _onQrCodeDetected(
    String rawCode,
    OperationsState opsState,
    String agentName,
  ) {
    final normalized = rawCode.trim().toUpperCase();
    final matched = _findMatchingRdv(normalized, opsState.rdvs);

    switch (widget.kind) {
      case ScanKind.entry:
        if (matched != null) {
          _dispatchAndShowResult(OperationsZoneEntryScanned(matched));
        } else {
          _dispatchAndShowResult(
            OperationsCustomResultEmitted(
              ScanResultModel(
                ok: false,
                tone: ScanResultTone.ko,
                title: 'scanner.refused'.tr(),
                why: 'scanner.qr_no_entry_match'
                    .tr(namedArgs: {'code': rawCode}),
                kind: ScanKind.entry,
              ),
            ),
            queueOffline: false,
          );
        }
        break;

      case ScanKind.exit:
        if (matched != null) {
          _dispatchAndShowResult(OperationsZoneExitScanned(matched));
        } else {
          _dispatchAndShowResult(
            OperationsCustomResultEmitted(
              ScanResultModel(
                ok: false,
                tone: ScanResultTone.ko,
                title: 'scanner.refused'.tr(),
                why: 'scanner.qr_no_exit_match'
                    .tr(namedArgs: {'code': rawCode}),
                kind: ScanKind.exit,
              ),
            ),
            queueOffline: false,
          );
        }
        break;

      case ScanKind.pickup:
        final target = widget.targetRdv ?? matched;
        if (target != null) {
          final isWrongGoods = matched != null &&
              widget.targetRdv != null &&
              matched.id != widget.targetRdv!.id;
          _dispatchAndShowResult(
            OperationsPickupScanned(
              rdv: target,
              agentName: agentName,
              wrongGoods: isWrongGoods,
            ),
            refreshGoods: !isWrongGoods,
          );
        } else {
          _dispatchAndShowResult(
            OperationsCustomResultEmitted(
              ScanResultModel(
                ok: false,
                tone: ScanResultTone.ko,
                title: 'scanner.qr_unknown'.tr(),
                why: 'scanner.qr_no_pickup_match'
                    .tr(namedArgs: {'code': rawCode}),
                kind: ScanKind.pickup,
              ),
            ),
            queueOffline: false,
          );
        }
        break;

      case ScanKind.balise:
        final target = widget.targetRdv ?? matched;
        if (target != null) {
          final enteredBalise = _baliseController.text.trim();
          final resolvedBalise = enteredBalise.isNotEmpty
              ? enteredBalise
              : (matched == null ? rawCode.trim() : '');
          _dispatchAndShowResult(
            OperationsBalisePoseScanned(
              rdv: target,
              baliseNumber: resolvedBalise,
            ),
          );
        } else {
          _dispatchAndShowResult(
            OperationsCustomResultEmitted(
              ScanResultModel(
                ok: false,
                tone: ScanResultTone.ko,
                title: 'scanner.qr_unknown'.tr(),
                why: 'scanner.qr_no_balise_match'
                    .tr(namedArgs: {'code': rawCode}),
                kind: ScanKind.balise,
              ),
            ),
            queueOffline: false,
          );
        }
        break;
    }
  }

  List<_SimScanOption> _buildSimulatedOptions(
    OperationsState opsState,
    OperationsRepository opsRepo,
    String agentName,
  ) {
    final opts = <_SimScanOption>[];

    switch (widget.kind) {
      case ScanKind.entry:
        for (final r
            in opsState.rdvs.where((x) => x.status == RdvStatus.entreeZone)) {
          opts.add(_SimScanOption(
            title: '${r.truckPlate}, ${r.id}',
            subtitle: 'scanner.sim_driver_qr'.tr(),
            onSelect: () =>
                _dispatchAndShowResult(OperationsZoneEntryScanned(r)),
          ));
        }
        for (final r in opsState.rdvs
            .where((x) => x.status == RdvStatus.enRoute)
            .take(2)) {
          opts.add(_SimScanOption(
            title: '${r.truckPlate}, ${r.id}',
            subtitle: 'scanner.sim_arrived_early'.tr(),
            onSelect: () =>
                _dispatchAndShowResult(OperationsZoneEntryScanned(r)),
          ));
        }
        for (final r in opsState.rdvs
            .where((x) =>
                x.status == RdvStatus.valide &&
                x.slotMinutes - opsState.nowMinutes >
                    opsState.approachZone.avanceMaxMinutes)
            .take(1)) {
          opts.add(_SimScanOption(
            title: '${r.truckPlate}, ${r.id}',
            subtitle: 'scanner.sim_very_early'.tr(namedArgs: {
              'time': Formatters.formatHhMm(r.slotMinutes),
            }),
            onSelect: () =>
                _dispatchAndShowResult(OperationsZoneEntryScanned(r)),
          ));
        }
        opts.add(_SimScanOption(
          title: 'DK-5530-AB',
          subtitle: 'scanner.sim_no_rdv'.tr(),
          onSelect: () => _dispatchAndShowResult(
            OperationsCustomResultEmitted(
              ScanResultModel(
                ok: false,
                tone: ScanResultTone.ko,
                title: 'scanner.refused'.tr(),
                why: 'scanner.sim_no_rdv_why'.tr(),
                kind: ScanKind.entry,
              ),
            ),
            queueOffline: false,
          ),
        ));
        opts.add(_SimScanOption(
          title: 'scanner.sim_plate_mismatch_title'.tr(),
          subtitle: 'scanner.sim_plate_mismatch_sub'.tr(),
          onSelect: () => _dispatchAndShowResult(
            OperationsCustomResultEmitted(
              ScanResultModel(
                ok: false,
                tone: ScanResultTone.ko,
                title: 'scanner.refused'.tr(),
                why: 'scanner.sim_plate_mismatch_why'.tr(),
                kind: ScanKind.entry,
              ),
            ),
            queueOffline: false,
          ),
        ));
        break;

      case ScanKind.exit:
        for (final r in opsState.rdvs.where(
            (x) => x.status == RdvStatus.appele && x.zoneExitAtMinutes == null)) {
          opts.add(_SimScanOption(
            title: '${r.truckPlate}, ${r.id}',
            subtitle:
                'scanner.sim_called_to'.tr(namedArgs: {'gate': r.gateName}),
            onSelect: () =>
                _dispatchAndShowResult(OperationsZoneExitScanned(r)),
          ));
        }
        break;

      case ScanKind.pickup:
        final r = widget.targetRdv;
        if (r != null) {
          opts.add(_SimScanOption(
            title: '${opsRepo.goodsLabelFor(r)}, ${r.id}',
            subtitle: 'scanner.sim_pickup_qr'.tr(),
            onSelect: () => _dispatchAndShowResult(
              OperationsPickupScanned(rdv: r, agentName: agentName),
              refreshGoods: true,
            ),
          ));
          if (r.goodsId != null) {
            opts.add(_SimScanOption(
              title: 'scanner.sim_other_goods_title'.tr(),
              subtitle: 'scanner.sim_other_goods_sub'.tr(),
              onSelect: () => _dispatchAndShowResult(
                OperationsPickupScanned(
                  rdv: r,
                  agentName: agentName,
                  wrongGoods: true,
                ),
              ),
            ));
          }
        }
        break;

      case ScanKind.balise:
        final r = widget.targetRdv;
        if (r != null) {
          opts.add(_SimScanOption(
            title: '${r.truckPlate}, ${r.id}',
            subtitle: 'scanner.sim_record_pose'.tr(),
            onSelect: () => _dispatchAndShowResult(
              OperationsBalisePoseScanned(
                rdv: r,
                baliseNumber: _baliseController.text,
              ),
            ),
          ));
        }
        break;
    }

    return opts;
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final opsState = context.watch<OperationsBloc>().state;
    final opsRepo = context.read<OperationsRepository>();
    final authState = context.watch<AuthBloc>().state;
    final agentName = authState is AuthAuthenticated ? authState.user.name : '';
    final opts = _buildSimulatedOptions(opsState, opsRepo, agentName);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AgentHeader(
              title: widget.kind.title,
              subtitle: agentName,
              leading: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(AppConstants.spacingSm),
                child: const SizedBox(
                  width: 32,
                  height: 32,
                  child: Center(
                    child: AppSvgIcon(
                      AppConstants.icClose,
                      size: 22,
                      color: AppColors.text,
                    ),
                  ),
                ),
              ),
              trailing: Text(
                Formatters.formatHhMm(
                  DateTime.now().hour * 60 + DateTime.now().minute,
                ),
                style: AppTextStyles.smallMuted,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spacingLg,
                  AppConstants.spacingXs,
                  AppConstants.spacingLg,
                  AppConstants.spacingXl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ScannerViewfinder(
                      onCodeDetected: (code) =>
                          _onQrCodeDetected(code, opsState, agentName),
                    ),
                    if (widget.kind == ScanKind.balise) ...[
                      GroupTitle('scanner.balise_number_label'.tr()),
                      MobileInput(
                        controller: _baliseController,
                        placeholder: 'TT-40xxx',
                        textCapitalization: TextCapitalization.characters,
                      ),
                    ],
                    GroupTitle('scanner.sim_section_title'.tr()),
                    GroupedCard(
                      children: opts.isEmpty
                          ? [
                              CellRow(
                                child: Text(
                                  'scanner.no_qr_available'.tr(),
                                  style: AppTextStyles.cellSubtitle,
                                ),
                              ),
                            ]
                          : opts.map((o) {
                              return CellRow(
                                onTap: o.onSelect,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(o.title,
                                              style: AppTextStyles.cellTitle),
                                          const SizedBox(height: 2),
                                          Text(o.subtitle,
                                              style: AppTextStyles.cellSubtitle),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const AppSvgIcon(
                                      AppConstants.icChev,
                                      size: 16,
                                      color: AppColors.text3,
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
