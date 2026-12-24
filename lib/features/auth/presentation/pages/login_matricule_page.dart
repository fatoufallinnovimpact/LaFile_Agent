import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_agent_logo.dart';
import '../../../../core/widgets/big_button.dart';
import '../../../../core/widgets/grouped_card.dart';
import '../../../../core/widgets/language_modal.dart';
import '../../../../core/widgets/mobile_input.dart';
import '../../domain/bloc/auth_bloc.dart';
import 'login_locked_forgot_page.dart';
import 'login_pin_page.dart';
import 'login_temp_code_page.dart';

/// Page 1 — Connexion Agent : saisie du matricule.
class LoginMatriculePage extends StatefulWidget {
  const LoginMatriculePage({super.key});

  @override
  State<LoginMatriculePage> createState() => _LoginMatriculePageState();
}

class _LoginMatriculePageState extends State<LoginMatriculePage> {
  final TextEditingController _matController = TextEditingController();

  @override
  void dispose() {
    _matController.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AuthBloc>().add(AuthMatriculeSubmitted(_matController.text));
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state is AuthPinRequired && !state.isLoading && state.error == null) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => LoginPinPage(user: state.user)),
          );
        } else if (state is AuthTempCodeRequired &&
            !state.isLoading &&
            state.error == null) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LoginTempCodePage(user: state.user),
            ),
          );
        } else if (state is AuthAccountLocked) {
          Navigator.of(context).push(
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
              16,
              AppConstants.spacingLg,
              AppConstants.spacingXl,
            ),
            child: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                final error =
                    state is AuthUnauthenticated ? state.error : null;
                final isLoading =
                    state is AuthUnauthenticated && state.isLoading;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerRight,
                      child: LanguageFlagButton(),
                    ),
                    const SizedBox(height: 24),
                    const Center(
                      child: AppAgentLogo(size: AppConstants.logoSizeLogin),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'common.app_name'.tr(),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.mTitle,
                    ),
                    const SizedBox(height: AppConstants.spacingXs),
                    Text(
                      'common.organization'.tr(),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.mSub,
                    ),
                    const SizedBox(height: 34),
                    GroupTitle(
                      'auth.matricule_label'.tr(),
                      margin: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                    ),
                    MobileInput(
                      controller: _matController,
                      placeholder: 'PAD-0000',
                      textCapitalization: TextCapitalization.characters,
                      onChanged: (_) =>
                          context.read<AuthBloc>().add(const AuthErrorCleared()),
                      onSubmitted: (_) => FocusScope.of(context).unfocus(),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: AppConstants.spacingMd),
                      Text(
                        error,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.authError,
                      ),
                    ],
                    GroupFooter('auth.matricule_footer'.tr()),
                    const SizedBox(height: AppConstants.spacingXl),
                    BigButton(
                      label: isLoading ? '...' : 'common.continue'.tr(),
                      variant: BigButtonVariant.primary,
                      onPressed: isLoading ? null : _submit,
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
