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
import '../../../auth/domain/bloc/auth_bloc.dart';
import '../../../balise/domain/bloc/balise_bloc.dart';
import '../../../goods/domain/bloc/goods_bloc.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../../pickup/domain/bloc/pickup_bloc.dart';
import '../../../zone/domain/bloc/zone_bloc.dart';
import '../widgets/scanner_viewfinder.dart';
import 'scan_result_page.dart';

/// Écran Caméra / Viseur QR Code — 100 % connecté aux endpoints réels :
/// - Zone (`entry` / `exit`) -> `POST /v1/agents/zones/entry` & `/exit`
/// - Balises (`balise`) -> `POST /v1/agents/beacons`
/// - Enlèvement (`pickup`) -> `POST /v1/agents/pickup`
class ScanCameraPage extends StatefulWidget {
  final ScanKind kind;
  final RdvModel? targetRdv;
  final String? targetPlaque;
  final String? targetGoodsNumber;

  const ScanCameraPage({
    super.key,
    required this.kind,
    this.targetRdv,
    this.targetPlaque,
    this.targetGoodsNumber,
  });

  @override
  State<ScanCameraPage> createState() => _ScanCameraPageState();
}

class _ScanCameraPageState extends State<ScanCameraPage> {
  final TextEditingController _baliseController = TextEditingController();

  bool get _isZoneScan =>
      widget.kind == ScanKind.entry || widget.kind == ScanKind.exit;
  bool get _isBaliseScan => widget.kind == ScanKind.balise;
  bool get _isPickupScan => widget.kind == ScanKind.pickup;

  @override
  void dispose() {
    _baliseController.dispose();
    super.dispose();
  }

  void _onQrCodeDetected(String rawCode) {
    final lang = context.locale.languageCode;
    switch (widget.kind) {
      case ScanKind.entry:
        context.read<ZoneBloc>().add(
              ZoneEntrySubmitted(qr: rawCode, languageCode: lang),
            );
        break;
      case ScanKind.exit:
        context.read<ZoneBloc>().add(
              ZoneExitSubmitted(qr: rawCode, languageCode: lang),
            );
        break;
      case ScanKind.balise:
        context.read<BaliseBloc>().add(
              BalisePoseSubmitted(
                qr: rawCode,
                plaque: widget.targetPlaque ?? widget.targetRdv?.truckPlate,
                numero: _baliseController.text,
                languageCode: lang,
              ),
            );
        break;
      case ScanKind.pickup:
        context.read<PickupBloc>().add(
              PickupScanSubmitted(
                qr: rawCode,
                plaque: widget.targetPlaque ?? widget.targetRdv?.truckPlate,
                marchandise: widget.targetGoodsNumber,
                languageCode: lang,
              ),
            );
        break;
    }
  }

  void _openResult(ScanResultModel result) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ScanResultPage(overrideResult: result),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final authState = context.watch<AuthBloc>().state;
    final zoneState = context.watch<ZoneBloc>().state;
    final baliseState = context.watch<BaliseBloc>().state;
    final pickupState = context.watch<PickupBloc>().state;
    final agentName = authState is AuthAuthenticated ? authState.user.name : '';

    final isSubmitting = (_isZoneScan && zoneState.isScanning) ||
        (_isBaliseScan && baliseState.isSubmitting) ||
        (_isPickupScan && pickupState.isSubmitting);

    return MultiBlocListener(
      listeners: [
        BlocListener<ZoneBloc, ZoneState>(
          listenWhen: (prev, curr) =>
              _isZoneScan &&
              prev.scanSequence != curr.scanSequence &&
              curr.lastScanResult != null,
          listener: (context, state) {
            final result = state.lastScanResult;
            if (result != null) _openResult(result);
          },
        ),
        BlocListener<BaliseBloc, BaliseState>(
          listenWhen: (prev, curr) =>
              _isBaliseScan &&
              prev.scanSequence != curr.scanSequence &&
              curr.lastScanResult != null,
          listener: (context, state) {
            final result = state.lastScanResult;
            if (result != null) _openResult(result);
          },
        ),
        BlocListener<PickupBloc, PickupState>(
          listenWhen: (prev, curr) =>
              _isPickupScan &&
              prev.scanSequence != curr.scanSequence &&
              curr.lastScanResult != null,
          listener: (context, state) {
            final result = state.lastScanResult;
            if (result == null) return;
            if (result.ok) {
              context.read<GoodsBloc>().add(const GoodsLoaded());
            }
            _openResult(result);
          },
        ),
      ],
      child: Scaffold(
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
                      ScannerViewfinder(onCodeDetected: _onQrCodeDetected),
                      if (isSubmitting) ...[
                        const SizedBox(height: AppConstants.spacingLg),
                        GroupedCard(
                          margin: EdgeInsets.zero,
                          children: [
                            CellRow(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  const SizedBox(width: AppConstants.spacingMd),
                                  Text(
                                    'zone.scanning_in_progress'.tr(),
                                    style: AppTextStyles.cellTitle,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_isBaliseScan) ...[
                        GroupTitle('scanner.balise_number_label'.tr()),
                        MobileInput(
                          controller: _baliseController,
                          placeholder: 'TT-40xxx',
                          textCapitalization: TextCapitalization.characters,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
