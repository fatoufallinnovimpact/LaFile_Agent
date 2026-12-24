import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/big_button.dart';
import '../../../../core/widgets/cell_row.dart';
import '../../../../core/widgets/grouped_card.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../core/widgets/language_modal.dart';
import '../../../auth/data/models/agent_user_model.dart';
import '../../../auth/domain/bloc/auth_bloc.dart';

/// Feuille modale inférieure « Mon compte » / « Fin de service » + changement de langue.
Future<void> showAgentAccountSheet(
  BuildContext context, {
  required AgentUserModel user,
  required int loggedSinceMinutes,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.background,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppConstants.radiusSheet),
      ),
    ),
    builder: (_) => _AgentAccountSheetContent(
      user: user,
      loggedSinceMinutes: loggedSinceMinutes,
    ),
  );
}

class _AgentAccountSheetContent extends StatefulWidget {
  final AgentUserModel user;
  final int loggedSinceMinutes;

  const _AgentAccountSheetContent({
    required this.user,
    required this.loggedSinceMinutes,
  });

  @override
  State<_AgentAccountSheetContent> createState() =>
      _AgentAccountSheetContentState();
}

class _AgentAccountSheetContentState extends State<_AgentAccountSheetContent> {
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    // Rafraîchit automatiquement le profil réel (site, rôle, postes) via GET /v1/auth/me
    context.read<AuthBloc>().add(const AuthProfileRefreshed());
  }

  Future<void> _handleEndOfShift() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);

    final authBloc = context.read<AuthBloc>();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final toastMsg = 'account.logged_out_toast'.tr();

    final logoutDone = authBloc.stream
        .firstWhere((s) => s is AuthUnauthenticated)
        .timeout(const Duration(seconds: 5), onTimeout: () => const AuthUnauthenticated());

    authBloc.add(const AuthLogoutRequested());
    await logoutDone;
    if (!mounted) return;

    rootNavigator.popUntil((route) => route.isFirst);

    messenger?.showSnackBar(
      SnackBar(content: Text(toastMsg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final activeUser =
        authState is AuthAuthenticated ? authState.user : widget.user;
    final postes = activeUser.allowedModes.map((m) => m.label).join(', ');
    final since = Formatters.formatHhMm(widget.loggedSinceMinutes);
    final isEn = context.locale.languageCode == 'en';
    final flagPath = isEn ? AppConstants.flagEnPng : AppConstants.flagFrPng;
    final langLabel = isEn
        ? 'common.language_english'.tr()
        : 'common.language_french'.tr();

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacingLg,
          22,
          AppConstants.spacingLg,
          AppConstants.spacingXl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                InitialsAvatar(
                  initials: activeUser.initials,
                  size: AppConstants.avatarSizeLg,
                ),
                const SizedBox(width: AppConstants.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activeUser.name,
                        style: AppTextStyles.sheetUserName,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'account.role_matricule'.tr(namedArgs: {
                          'role': activeUser.role,
                          'matricule': activeUser.matricule,
                        }),
                        style: AppTextStyles.smallMuted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingLg),
            GroupedCard(
              margin: EdgeInsets.zero,
              children: [
                CellRow(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'account.site'.tr(),
                          style: AppTextStyles.cellTitle,
                        ),
                      ),
                      Text(activeUser.site, style: AppTextStyles.cellSubtitle),
                    ],
                  ),
                ),
                CellRow(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'account.posts'.tr(),
                          style: AppTextStyles.cellTitle,
                        ),
                      ),
                      Text(postes, style: AppTextStyles.cellSubtitle),
                    ],
                  ),
                ),
                CellRow(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'account.logged_since'.tr(),
                          style: AppTextStyles.cellTitle,
                        ),
                      ),
                      Text(since, style: AppTextStyles.cellSubtitle),
                    ],
                  ),
                ),
                CellRow(
                  onTap: () => LanguageModal.show(context),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'common.language'.tr(),
                          style: AppTextStyles.cellTitle,
                        ),
                      ),
                      Image.asset(flagPath, width: 22, height: 22),
                      const SizedBox(width: 8),
                      Text(langLabel, style: AppTextStyles.cellSubtitle),
                      const SizedBox(width: 6),
                      const AppSvgIcon(
                        AppConstants.icChev,
                        size: 14,
                        color: AppColors.text3,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingLg),
            BigButton(
              label: _isLoggingOut
                  ? 'account.logging_out'.tr()
                  : 'account.end_of_shift'.tr(),
              variant: BigButtonVariant.danger,
              onPressed: _isLoggingOut ? null : _handleEndOfShift,
            ),
            const SizedBox(height: 10),
            BigButton(
              label: 'common.close'.tr(),
              variant: BigButtonVariant.secondary,
              onPressed: _isLoggingOut ? null : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
