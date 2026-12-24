import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/agent_header.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../auth/data/models/agent_user_model.dart';
import '../../../auth/domain/bloc/auth_bloc.dart';
import '../../../balise/domain/bloc/balise_bloc.dart';
import '../../../balise/presentation/pages/balise_page.dart';
import '../../../goods/data/models/goods_model.dart';
import '../../../goods/domain/bloc/goods_bloc.dart';
import '../../../goods/presentation/pages/goods_list_page.dart';
import '../../../pickup/presentation/pages/pickup_page.dart';
import '../../../zone/domain/bloc/zone_bloc.dart';
import '../../../zone/presentation/pages/zone_page.dart';
import '../../domain/bloc/agent_shell_bloc.dart';
import '../widgets/account_sheet.dart';
import '../widgets/agent_bottom_nav.dart';

/// Coque principale de l'application Agent (en-tête, mode hors réseau, postes selon rôle).
class AgentShellPage extends StatelessWidget {
  const AgentShellPage({super.key});

  Widget _buildBody(AgentMode mode) {
    switch (mode) {
      case AgentMode.goods:
        return const GoodsListPage();
      case AgentMode.zone:
        return const ZonePage();
      case AgentMode.pickup:
        return const PickupPage();
      case AgentMode.balise:
        return const BalisePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final authState = context.watch<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }

    final user = authState.user;
    final shellState = context.watch<AgentShellBloc>().state;
    final goodsState = context.watch<GoodsBloc>().state;
    final zoneState = context.watch<ZoneBloc>().state;
    final baliseState = context.watch<BaliseBloc>().state;

    final allowed = user.allowedModes;
    final activeMode = allowed.contains(shellState.activeMode)
        ? shellState.activeMode
        : allowed.first;

    final readyGoodsCount =
        goodsState.items.where((g) => g.status == GoodsStatus.prete).length;

    final badgeCounts = <AgentMode, int>{
      AgentMode.goods: goodsState.pendingCount,
      AgentMode.zone: zoneState.badgeCount,
      AgentMode.pickup: readyGoodsCount,
      AgentMode.balise: baliseState.badgeCount,
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: allowed.length <= 1,
        child: Column(
          children: [
            AgentHeader(
              title: activeMode.pageTitle,
              subtitle: user.site.isNotEmpty
                  ? '${user.name}, ${user.site}'
                  : user.name,
              leading: const _LiveClockText(),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => context
                        .read<AgentShellBloc>()
                        .add(const AgentShellOfflineToggled()),
                    child: StatusChip(
                      label: shellState.offline
                          ? 'common.offline_queue'.tr(namedArgs: {
                              'count': '${shellState.offlineQueueCount}',
                            })
                          : 'common.online'.tr(),
                      tone:
                          shellState.offline ? ChipTone.grey : ChipTone.green,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingSm),
                  InitialsAvatar(
                    initials: user.initials,
                    onTap: () => showAgentAccountSheet(
                      context,
                      user: user,
                      loggedSinceMinutes: authState.loggedSinceMinutes,
                    ),
                  ),
                ],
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
                    if (shellState.offline)
                      AlertBanner(
                        tone: BannerTone.warn,
                        svgIconPath: AppConstants.icWifiOff,
                        text: 'common.offline_banner'.tr(),
                      ),
                    _buildBody(activeMode),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: allowed.length > 1
          ? AgentBottomNav(
              allowedModes: allowed,
              activeMode: activeMode,
              badgeCounts: badgeCounts,
              onSelected: (mode) => context
                  .read<AgentShellBloc>()
                  .add(AgentShellModeChanged(mode)),
            )
          : null,
    );
  }
}

/// Horloge temps réel (HH:mm) basée sur l'heure système du téléphone.
class _LiveClockText extends StatefulWidget {
  const _LiveClockText();

  @override
  State<_LiveClockText> createState() => _LiveClockTextState();
}

class _LiveClockTextState extends State<_LiveClockText> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      final current = DateTime.now();
      if (current.minute != _now.minute || current.hour != _now.hour) {
        if (mounted) setState(() => _now = current);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _now.hour * 60 + _now.minute;
    return Text(
      Formatters.formatHhMm(minutes),
      style: AppTextStyles.smallMuted,
    );
  }
}
