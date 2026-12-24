import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../agent_shell/domain/bloc/agent_shell_bloc.dart';
import '../../../agent_shell/presentation/pages/agent_shell_page.dart';
import '../../../balise/domain/bloc/balise_bloc.dart';
import '../../../goods/domain/bloc/goods_bloc.dart';
import '../../../operations/domain/bloc/operations_bloc.dart';
import '../../../pickup/domain/bloc/pickup_bloc.dart';
import '../../../realtime/domain/bloc/realtime_bloc.dart';
import '../../../zone/domain/bloc/zone_bloc.dart';
import '../../data/models/agent_user_model.dart';
import '../../domain/bloc/auth_bloc.dart';
import 'login_matricule_page.dart';

/// Porte d'entrée authentification : bascule entre Login et AgentShellPage via AuthBloc,
/// et pilote le cycle de vie WebSocket Socket.IO (`/realtime`), les notifications agent
/// ainsi que la reconnexion en cas d'erreur de jeton.
class AuthGatePage extends StatelessWidget {
  const AuthGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              context.read<AgentShellBloc>().add(
                    AgentShellResetForUser(state.user.allowedModes.first),
                  );
              if (state.user.allowedModes.contains(AgentMode.zone)) {
                context.read<ZoneBloc>().add(
                      ZoneInitializedForAgent(agentSite: state.user.site),
                    );
              }
              if (state.user.allowedModes.contains(AgentMode.balise)) {
                context.read<BaliseBloc>().add(
                      BaliseInitializedForAgent(agentSite: state.user.site),
                    );
              }
              if (state.user.allowedModes.contains(AgentMode.goods) ||
                  state.user.allowedModes.contains(AgentMode.pickup)) {
                context.read<GoodsBloc>().add(const GoodsLoaded());
              }
              final token = state.token;
              if (token != null && token.isNotEmpty) {
                context
                    .read<RealtimeBloc>()
                    .add(RealtimeConnectRequested(token));
              }
            } else if (state is AuthUnauthenticated && !state.isLoading) {
              context
                  .read<RealtimeBloc>()
                  .add(const RealtimeDisconnectRequested());
              context.read<ZoneBloc>().add(const ZoneReset());
              context.read<BaliseBloc>().add(const BaliseReset());
              context.read<GoodsBloc>().add(const GoodsReset());
              context.read<PickupBloc>().add(const PickupReset());
            }
          },
        ),
        BlocListener<RealtimeBloc, RealtimeState>(
          listenWhen: (prev, curr) =>
              prev.pendingNotification != curr.pendingNotification ||
              prev.requiresReauth != curr.requiresReauth ||
              prev.rdvEventCounter != curr.rdvEventCounter,
          listener: (context, state) {
            // 1. Affichage des notifications temps réel destinées à l'agent
            final notif = state.pendingNotification;
            if (notif != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.navy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusGroup),
                  ),
                  content: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        color: AppColors.orange,
                        size: 20,
                      ),
                      const SizedBox(width: AppConstants.spacingMd),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notif.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                              ),
                            ),
                            if (notif.body.isNotEmpty)
                              Text(
                                notif.body,
                                style: const TextStyle(
                                  color: AppColors.splashSubtle,
                                  fontSize: 13,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
              context
                  .read<RealtimeBloc>()
                  .add(const RealtimeNotificationConsumed());
            }

            // 2. Rafraîchissement temps réel (Zone + Balises + Marchandises) lors d'un événement `rdv`
            if (state.rdvEventCounter > 0 && state.lastRdvPayload != null) {
              context.read<OperationsBloc>().add(const OperationsRefreshed());
              context.read<ZoneBloc>().add(const ZoneRefreshed());
              context.read<BaliseBloc>().add(const BaliseRefreshed());
              context.read<GoodsBloc>().add(const GoodsLoaded());
            }

            // 3. Erreur serveur `erreur` (ex. jeton invalide / expiré) -> reconnexion requise
            if (state.requiresReauth) {
              context.read<RealtimeBloc>().add(const RealtimeReauthHandled());
              context.read<AuthBloc>().add(const AuthLogoutRequested());
              Navigator.of(context, rootNavigator: true)
                  .popUntil((route) => route.isFirst);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('auth.session_expired'.tr())),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthAuthenticated) {
            return const AgentShellPage();
          }
          return const LoginMatriculePage();
        },
      ),
    );
  }
}
