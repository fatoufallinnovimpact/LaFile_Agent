import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_constants.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/agent_user_model.dart';
import '../../data/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.repository}) : super(const AuthUnauthenticated()) {
    on<AuthMatriculeSubmitted>(_onMatriculeSubmitted);
    on<AuthPinSubmitted>(_onPinSubmitted);
    on<AuthTempCodeSubmitted>(_onTempCodeSubmitted);
    on<AuthNewPinCreated>(_onNewPinCreated);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthErrorCleared>(_onErrorCleared);
  }

  final AuthRepository repository;

  void _onMatriculeSubmitted(
    AuthMatriculeSubmitted event,
    Emitter<AuthState> emit,
  ) {
    final raw = event.matricule.trim().toUpperCase();
    if (raw.isEmpty) {
      emit(AuthUnauthenticated(error: 'auth.err_empty_matricule'.tr()));
      return;
    }

    final user = repository.findByMatricule(raw);
    if (user == null) {
      emit(AuthUnauthenticated(error: 'auth.err_unknown_matricule'.tr()));
      return;
    }
    if (user.allowedModes.isEmpty) {
      emit(AuthUnauthenticated(error: 'auth.err_no_agent_access'.tr()));
      return;
    }

    switch (user.accessState) {
      case AccessState.actif:
        emit(AuthPinRequired(user: user));
        break;
      case AccessState.provisoire:
        emit(AuthTempCodeRequired(user: user));
        break;
      case AccessState.bloque:
        emit(AuthAccountLocked(user: user));
        break;
    }
  }

  void _onPinSubmitted(
    AuthPinSubmitted event,
    Emitter<AuthState> emit,
  ) {
    final user = event.user;
    if (user.accessState == AccessState.bloque) {
      emit(AuthAccountLocked(user: user));
      return;
    }
    if (event.pin == user.pin) {
      final logged = repository.updateUser(
        user.copyWith(
          failedTries: 0,
          lastLogin: Formatters.formatHhMm(AppConstants.defaultStartMinutes),
        ),
      );
      emit(AuthAuthenticated(
        user: logged,
        loggedSinceMinutes: AppConstants.defaultStartMinutes,
      ));
      return;
    }

    final tries = user.failedTries + 1;
    if (tries >= AppConstants.maxPinTries) {
      final locked = repository.updateUser(
        user.copyWith(failedTries: tries, accessState: AccessState.bloque),
      );
      emit(AuthAccountLocked(user: locked));
      return;
    }

    final updated = repository.updateUser(user.copyWith(failedTries: tries));
    final rem = AppConstants.maxPinTries - tries;
    emit(AuthPinRequired(
      user: updated,
      error: rem == 1
          ? 'auth.err_wrong_pin_one'.tr()
          : 'auth.err_wrong_pin_many'.tr(namedArgs: {'count': '$rem'}),
    ));
  }

  void _onTempCodeSubmitted(
    AuthTempCodeSubmitted event,
    Emitter<AuthState> emit,
  ) {
    final user = event.user;
    if (user.accessState == AccessState.provisoire &&
        event.code == user.tempCode) {
      emit(AuthCreatePinRequired(user: user));
      return;
    }
    emit(AuthTempCodeRequired(
      user: user,
      error: user.accessState == AccessState.provisoire
          ? 'auth.err_wrong_temp_code'.tr()
          : 'auth.err_no_temp_code'.tr(),
    ));
  }

  void _onNewPinCreated(
    AuthNewPinCreated event,
    Emitter<AuthState> emit,
  ) {
    final activated = repository.updateUser(
      event.user.copyWith(
        pin: event.newPin,
        clearTempCode: true,
        accessState: AccessState.actif,
        failedTries: 0,
        lastLogin: Formatters.formatHhMm(AppConstants.defaultStartMinutes),
      ),
    );
    emit(AuthAuthenticated(
      user: activated,
      loggedSinceMinutes: AppConstants.defaultStartMinutes,
    ));
  }

  void _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthUnauthenticated());
  }

  void _onErrorCleared(
    AuthErrorCleared event,
    Emitter<AuthState> emit,
  ) {
    final current = state;
    if (current is AuthUnauthenticated && current.error != null) {
      emit(const AuthUnauthenticated());
    } else if (current is AuthPinRequired && current.error != null) {
      emit(AuthPinRequired(user: current.user));
    } else if (current is AuthTempCodeRequired && current.error != null) {
      emit(AuthTempCodeRequired(user: current.user));
    }
  }
}
