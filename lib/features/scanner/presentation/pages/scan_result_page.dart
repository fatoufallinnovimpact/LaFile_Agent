import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/agent_header.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/big_button.dart';
import '../../../auth/domain/bloc/auth_bloc.dart';
import '../../../operations/data/models/rdv_model.dart';
import '../../../operations/domain/bloc/operations_bloc.dart';
import 'scan_camera_page.dart';

/// Écran Résultat de Scan (Vert = OK, Ambre = Réorienté, Rouge = Refusé).
class ScanResultPage extends StatefulWidget {
  final ScanResultModel? overrideResult;

  const ScanResultPage({super.key, this.overrideResult});

  @override
  State<ScanResultPage> createState() => _ScanResultPageState();
}

class _ScanResultPageState extends State<ScanResultPage> {
  bool _photoAttached = false;

  Color _colorForTone(ScanResultTone tone) {
    switch (tone) {
      case ScanResultTone.ok:
        return AppColors.green;
      case ScanResultTone.mid:
        return AppColors.amber;
      case ScanResultTone.ko:
        return AppColors.red;
    }
  }

  void _scanNext(ScanKind kind) {
    if (kind == ScanKind.pickup || kind == ScanKind.balise) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ScanCameraPage(kind: kind)),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final opsState = context.watch<OperationsBloc>().state;
    final result = widget.overrideResult ?? opsState.lastScanResult;
    final authState = context.watch<AuthBloc>().state;
    final agentName = authState is AuthAuthenticated ? authState.user.name : '';

    if (result == null) {
      return const Scaffold(backgroundColor: AppColors.background);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AgentHeader(
              title: result.kind.title,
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
                Formatters.formatHhMm(opsState.nowMinutes),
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
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: _colorForTone(result.tone),
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusHero,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(result.title, style: AppTextStyles.resultTitle),
                          const SizedBox(height: AppConstants.spacingXs),
                          Text(result.why, style: AppTextStyles.resultBody),
                        ],
                      ),
                    ),
                    if (result.kind == ScanKind.pickup && result.ok) ...[
                      BigButton(
                        label: _photoAttached
                            ? 'scanner.photo_attached'.tr()
                            : 'scanner.attach_photo_optional'.tr(),
                        svgIconPath: AppConstants.icCamera,
                        variant: BigButtonVariant.secondary,
                        onPressed: () => setState(() => _photoAttached = true),
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                    ] else
                      const SizedBox(height: 2),
                    BigButton(
                      label: 'scanner.scan_next'.tr(),
                      variant: BigButtonVariant.primary,
                      onPressed: () => _scanNext(result.kind),
                    ),
                    const SizedBox(height: 10),
                    BigButton(
                      label: 'common.done'.tr(),
                      variant: BigButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(),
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
