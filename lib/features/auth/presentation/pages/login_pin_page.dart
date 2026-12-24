import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_agent_logo.dart';
import '../../data/models/agent_user_model.dart';
import '../../domain/bloc/auth_bloc.dart';
import '../widgets/pin_indicator.dart';
import '../widgets/pin_keyboard.dart';
import 'login_locked_forgot_page.dart';

/// Page 2 — Connexion Agent : saisie du code à 6 chiffres.
class LoginPinPage extends StatefulWidget {
  final AgentUserModel user;

  const LoginPinPage({super.key, required this.user});

  @override
  State<LoginPinPage> createState() => _LoginPinPageState();
}

class _LoginPinPageState extends State<LoginPinPage> {
  String _pinBuf = '';

  void _onDigit(String digit, AgentUserModel activeUser) {
    if (_pinBuf.length >= AppConstants.agentPinLength) return;
    setState(() => _pinBuf += digit);
    if (_pinBuf.length == 1) {
      context.read<AuthBloc>().add(const AuthErrorCleared());
    }
    if (_pinBuf.length == AppConstants.agentPinLength) {
      final code = _pinBuf;
      setState(() => _pinBuf = '');
      context.read<AuthBloc>().add(
            AuthPinSubmitted(user: activeUser, pin: code),
          );
    }
  }

  void _onDelete() {
    if (_pinBuf.isEmpty) return;
    setState(() => _pinBuf = _pinBuf.substring(0, _pinBuf.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        } else if (state is AuthAccountLocked) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) =>
                  LoginLockedForgotPage(user: state.user, isLocked: true),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spacingLg,
              40,
              AppConstants.spacingLg,
              AppConstants.spacingXl,
            ),
            child: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                final activeUser =
                    state is AuthPinRequired ? state.user : widget.user;
                final error = state is AuthPinRequired ? state.error : null;
                final isLoading = state is AuthPinRequired && state.isLoading;

                return Column(
                  children: [
                    const AppAgentLogo(size: AppConstants.logoSizePin),
                    const SizedBox(height: 14),
                    Text(
                      'auth.hello'.tr(namedArgs: {'name': activeUser.firstName}),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.mTitle,
                    ),
                    const SizedBox(height: AppConstants.spacingXs),
                    Text(
                      'auth.pin_subtitle'
                          .tr(namedArgs: {'matricule': activeUser.matricule}),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.mSub,
                    ),
                    if (error != null) ...[
                      const SizedBox(height: AppConstants.spacingMd),
                      Text(
                        error,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.authError,
                      ),
                    ],
                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.navy,
                          ),
                        ),
                      )
                    else
                      PinIndicator(filledCount: _pinBuf.length),
                    IgnorePointer(
                      ignoring: isLoading,
                      child: Opacity(
                        opacity: isLoading ? 0.5 : 1.0,
                        child: PinKeyboard(
                          onDigit: (d) => _onDigit(d, activeUser),
                          onDelete: _onDelete,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingSm,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => LoginLockedForgotPage(
                                    user: activeUser,
                                    isLocked: false,
                                  ),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.navy,
                              textStyle: AppTextStyles.authLink,
                            ),
                            child: Text('auth.forgot_code'.tr()),
                          ),
                          TextButton(
                            onPressed: () {
                              context
                                  .read<AuthBloc>()
                                  .add(const AuthLogoutRequested());
                              Navigator.of(context).pop();
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.navy,
                              textStyle: AppTextStyles.authLink,
                            ),
                            child: Text('auth.change_matricule'.tr()),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
