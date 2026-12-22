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

/// Page 4 — Connexion Agent : choix et confirmation du nouveau code à 6 chiffres.
class LoginCreatePinPage extends StatefulWidget {
  final AgentUserModel user;

  const LoginCreatePinPage({super.key, required this.user});

  @override
  State<LoginCreatePinPage> createState() => _LoginCreatePinPageState();
}

class _LoginCreatePinPageState extends State<LoginCreatePinPage> {
  String _pinBuf = '';
  String? _firstPin;
  String? _error;

  bool get _isConfirming => _firstPin != null;

  void _onDigit(String digit) {
    if (_pinBuf.length >= AppConstants.agentPinLength) return;
    setState(() {
      _pinBuf += digit;
      if (_pinBuf.length == 1) _error = null;
    });
    if (_pinBuf.length == AppConstants.agentPinLength) {
      _handleComplete(_pinBuf);
    }
  }

  void _onDelete() {
    if (_pinBuf.isEmpty) return;
    setState(() => _pinBuf = _pinBuf.substring(0, _pinBuf.length - 1));
  }

  void _handleComplete(String value) {
    setState(() => _pinBuf = '');
    if (!_isConfirming) {
      if (RegExp(r'^(\d)\1+$').hasMatch(value)) {
        setState(() => _error = 'auth.pin_same_digits_error'.tr());
        return;
      }
      setState(() {
        _firstPin = value;
        _error = null;
      });
      return;
    }

    if (value != _firstPin) {
      setState(() {
        _firstPin = null;
        _error = 'auth.pin_mismatch_error'.tr();
      });
      return;
    }

    context.read<AuthBloc>().add(
          AuthNewPinCreated(user: widget.user, newPin: value),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          Navigator.of(context).popUntil((route) => route.isFirst);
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
            child: Column(
              children: [
                const AppAgentLogo(size: AppConstants.logoSizePin),
                const SizedBox(height: 14),
                Text(
                  _isConfirming
                      ? 'auth.confirm_pin_title'.tr()
                      : 'auth.create_pin_title'.tr(),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.mTitle,
                ),
                const SizedBox(height: AppConstants.spacingXs),
                Text(
                  _isConfirming
                      ? 'auth.confirm_pin_subtitle'.tr()
                      : 'auth.create_pin_subtitle'.tr(),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.mSub,
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppConstants.spacingMd),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.authError,
                  ),
                ],
                PinIndicator(filledCount: _pinBuf.length),
                PinKeyboard(onDigit: _onDigit, onDelete: _onDelete),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
