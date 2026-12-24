import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/agent_shell/domain/bloc/agent_shell_bloc.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/domain/bloc/auth_bloc.dart';
import '../../features/balise/data/repositories/balise_repository.dart';
import '../../features/balise/domain/bloc/balise_bloc.dart';
import '../../features/goods/data/repositories/goods_repository.dart';
import '../../features/goods/domain/bloc/goods_bloc.dart';
import '../../features/operations/data/repositories/operations_repository.dart';
import '../../features/operations/domain/bloc/operations_bloc.dart';
import '../../features/pickup/data/repositories/pickup_repository.dart';
import '../../features/pickup/domain/bloc/pickup_bloc.dart';
import '../../features/realtime/domain/bloc/realtime_bloc.dart';
import '../../features/zone/data/repositories/zone_repository.dart';
import '../../features/zone/domain/bloc/zone_bloc.dart';
import '../network/api_client.dart';
import '../network/app_params_cubit.dart';
import '../network/realtime_service.dart';
import '../network/token_storage.dart';

/// Point d'injection unique de l'application (identique au pattern Crone-particulier).
class AppProviders extends StatelessWidget {
  final Widget child;
  final AuthRepository? authRepositoryOverride;
  final RealtimeService? realtimeServiceOverride;
  final AppParamsRepository? appParamsRepositoryOverride;
  final ZoneRepository? zoneRepositoryOverride;
  final BaliseRepository? baliseRepositoryOverride;
  final GoodsRepository? goodsRepositoryOverride;
  final PickupRepository? pickupRepositoryOverride;

  const AppProviders({
    super.key,
    required this.child,
    this.authRepositoryOverride,
    this.realtimeServiceOverride,
    this.appParamsRepositoryOverride,
    this.zoneRepositoryOverride,
    this.baliseRepositoryOverride,
    this.goodsRepositoryOverride,
    this.pickupRepositoryOverride,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TokenStorage>(
          create: (_) => TokenStorage(),
        ),
        RepositoryProvider<ApiClient>(
          create: (context) => ApiClient(
            tokenStorage: context.read<TokenStorage>(),
          ),
        ),
        RepositoryProvider<RealtimeService>(
          create: (_) => realtimeServiceOverride ?? RealtimeService(),
        ),
        RepositoryProvider<AppParamsRepository>(
          create: (context) =>
              appParamsRepositoryOverride ??
              AppParamsRepository(apiClient: context.read<ApiClient>()),
        ),
        RepositoryProvider<AuthRepository>(
          create: (context) =>
              authRepositoryOverride ??
              AuthRepository(
                apiClient: context.read<ApiClient>(),
                tokenStorage: context.read<TokenStorage>(),
              ),
        ),
        RepositoryProvider<GoodsRepository>(
          create: (context) =>
              goodsRepositoryOverride ??
              GoodsRepository(apiClient: context.read<ApiClient>()),
        ),
        RepositoryProvider<OperationsRepository>(
          create: (context) => OperationsRepository(
            goodsRepository: context.read<GoodsRepository>(),
          ),
        ),
        RepositoryProvider<ZoneRepository>(
          create: (context) =>
              zoneRepositoryOverride ??
              ZoneRepository(apiClient: context.read<ApiClient>()),
        ),
        RepositoryProvider<BaliseRepository>(
          create: (context) =>
              baliseRepositoryOverride ??
              BaliseRepository(apiClient: context.read<ApiClient>()),
        ),
        RepositoryProvider<PickupRepository>(
          create: (context) =>
              pickupRepositoryOverride ??
              PickupRepository(apiClient: context.read<ApiClient>()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              repository: context.read<AuthRepository>(),
            ),
          ),
          BlocProvider<RealtimeBloc>(
            create: (context) => RealtimeBloc(
              realtimeService: context.read<RealtimeService>(),
            ),
          ),
          BlocProvider<AppParamsCubit>(
            create: (context) => AppParamsCubit(
              repository: context.read<AppParamsRepository>(),
            )..load(),
          ),
          BlocProvider<ZoneBloc>(
            create: (context) => ZoneBloc(
              repository: context.read<ZoneRepository>(),
            ),
          ),
          BlocProvider<BaliseBloc>(
            create: (context) => BaliseBloc(
              repository: context.read<BaliseRepository>(),
            ),
          ),
          BlocProvider<PickupBloc>(
            create: (context) => PickupBloc(
              repository: context.read<PickupRepository>(),
            ),
          ),
          BlocProvider<AgentShellBloc>(
            create: (_) => AgentShellBloc(),
          ),
          BlocProvider<GoodsBloc>(
            create: (context) => GoodsBloc(
              repository: context.read<GoodsRepository>(),
            ),
          ),
          BlocProvider<OperationsBloc>(
            create: (context) => OperationsBloc(
              repository: context.read<OperationsRepository>(),
            ),
          ),
        ],
        child: child,
      ),
    );
  }
}
