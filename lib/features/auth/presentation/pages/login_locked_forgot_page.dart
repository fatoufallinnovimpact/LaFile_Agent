import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/big_button.dart';
import '../../data/models/agent_user_model.dart';
import '../../domain/bloc/auth_bloc.dart';
import 'login_temp_code_page.dart';

/// Page 5 — Connexion Agent : code oublié ou compte bloqué.
class LoginLockedForgotPage extends StatelessWidget {
  final AgentUserModel user;
  final bool isLocked;

  const LoginLockedForgotPage({
    super.key,
    required this.user,
    required this.isLocked,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spacingLg,
            60,
            AppConstants.spacingLg,
            AppConstants.spacingXl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: AppConstants.logoSizePin,
                height: AppConstants.logoSizePin,
                decoration: BoxDecoration(
                  color: AppColors.navy3,
                  borderRadius: BorderRadius.circular(AppConstants.radiusHero),
                ),
                child: const Center(
                  child: AppSvgIcon(
                    AppConstants.icLock,
                    size: 28,
                    color: AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isLocked ? 'auth.account_locked'.tr() : 'auth.forgot_title'.tr(),
                style: AppTextStyles.mTitle,
              ),
              const SizedBox(height: AppConstants.spacingXs),
              Text(
                isLocked
                    ? 'auth.too_many_tries'.tr()
                    : 'auth.matricule_value'
                        .tr(namedArgs: {'matricule': user.matricule}),
                style: AppTextStyles.mSub,
              ),
              const SizedBox(height: AppConstants.spacingLg),
              Text(
                'auth.locked_help'.tr(),
                style: AppTextStyles.bodyParagraph,
              ),
              const SizedBox(height: AppConstants.spacingXl),
              BigButton(
                label: 'auth.have_temp_code'.tr(),
                variant: BigButtonVariant.primary,
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => LoginTempCodePage(user: user),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              BigButton(
                label: 'common.back'.tr(),
                variant: BigButtonVariant.secondary,
                onPressed: () {
                  context.read<AuthBloc>().add(const AuthLogoutRequested());
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
