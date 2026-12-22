import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../agent_shell/domain/bloc/agent_shell_bloc.dart';
import '../../../agent_shell/presentation/pages/agent_shell_page.dart';
import '../../domain/bloc/auth_bloc.dart';
import 'login_matricule_page.dart';

/// Porte d'entrée authentification : bascule entre Login et AgentShellPage via AuthBloc.
class AuthGatePage extends StatelessWidget {
  const AuthGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.read<AgentShellBloc>().add(
                AgentShellResetForUser(state.user.allowedModes.first),
              );
        }
      },
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          return const AgentShellPage();
        }
        return const LoginMatriculePage();
      },
    );
  }
}
