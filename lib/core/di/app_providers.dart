import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/agent_shell/domain/bloc/agent_shell_bloc.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/domain/bloc/auth_bloc.dart';
import '../../features/goods/data/repositories/goods_repository.dart';
import '../../features/goods/domain/bloc/goods_bloc.dart';
import '../../features/operations/data/repositories/operations_repository.dart';
import '../../features/operations/domain/bloc/operations_bloc.dart';

/// Point d'injection unique de l'application (identique au pattern Crone-particulier).
class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (_) => AuthRepository(),
        ),
        RepositoryProvider<GoodsRepository>(
          create: (_) => GoodsRepository(),
        ),
        RepositoryProvider<OperationsRepository>(
          create: (context) => OperationsRepository(
            goodsRepository: context.read<GoodsRepository>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              repository: context.read<AuthRepository>(),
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
