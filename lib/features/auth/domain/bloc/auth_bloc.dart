import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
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
    on<AuthProfileRefreshed>(_onProfileRefreshed);
    on<AuthLanguageChanged>(_onLanguageChanged);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthErrorCleared>(_onErrorCleared);
  }

  final AuthRepository repository;

  Future<void> _onMatriculeSubmitted(
    AuthMatriculeSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final raw = event.matricule.trim().toUpperCase();
    if (raw.isEmpty) {
      emit(AuthUnauthenticated(error: 'auth.err_empty_matricule'.tr()));
      return;
    }

    emit(const AuthUnauthenticated(isLoading: true));

    try {
      final response = await repository.identifyAgent(raw);
      final etape = response.etape.toLowerCase();

      final pendingUser = AgentUserModel(
        id: '',
        name: response.nom,
        role: '',
        site: '',
        matricule: raw,
        allowedModes: const [],
      );

      switch (etape) {
        case 'code':
          emit(AuthPinRequired(user: pendingUser));
          break;
        case 'provisoire':
        case 'code_provisoire':
        case 'premiere_connexion':
          emit(AuthTempCodeRequired(user: pendingUser));
          break;
        case 'bloque':
        case 'bloqué':
        case 'verrouille':
        case 'verrouillé':
          emit(AuthAccountLocked(user: pendingUser));
          break;
        default:
          emit(AuthUnauthenticated(error: 'auth.err_unknown_matricule'.tr()));
          break;
      }
    } on ApiException catch (e) {
      emit(AuthUnauthenticated(error: e.message));
    } catch (_) {
      emit(AuthUnauthenticated(error: 'auth.err_unknown_matricule'.tr()));
    }
  }

  Future<void> _onPinSubmitted(
    AuthPinSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthPinRequired(user: event.user, isLoading: true));

    try {
      final loginResponse = await repository.loginAgent(
        matricule: event.user.matricule,
        code: event.pin,
      );
      final profil = loginResponse.profil;

      if (profil.allowedModes.isEmpty) {
        await repository.logout();
        emit(
          AuthPinRequired(
            user: event.user,
            error: 'auth.err_no_agent_access'.tr(),
          ),
        );
        return;
      }

      final now = DateTime.now();
      emit(
        AuthAuthenticated(
          user: profil,
          loggedSinceMinutes: now.hour * 60 + now.minute,
          token: loginResponse.jeton,
        ),
      );
    } on ApiException catch (e) {
      if (e.statusCode == 423) {
        emit(AuthAccountLocked(user: event.user));
        return;
      }
      emit(AuthPinRequired(user: event.user, error: e.message));
    } catch (_) {
      emit(
        AuthPinRequired(
          user: event.user,
          error: 'auth.err_wrong_pin_one'.tr(),
        ),
      );
    }
  }

  Future<void> _onTempCodeSubmitted(
    AuthTempCodeSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthTempCodeRequired(user: event.user, isLoading: true));
    try {
      final valid = await repository.verifyTemporaryCode(
        matricule: event.user.matricule,
        codeProvisoire: event.code,
      );
      if (valid) {
        emit(
          AuthCreatePinRequired(
            user: event.user,
            temporaryCode: event.code,
          ),
        );
      } else {
        emit(
          AuthTempCodeRequired(
            user: event.user,
            error: 'auth.err_wrong_temp_code'.tr(),
          ),
        );
      }
    } on ApiException catch (e) {
      emit(AuthTempCodeRequired(user: event.user, error: e.message));
    } catch (_) {
      emit(
        AuthTempCodeRequired(
          user: event.user,
          error: 'auth.err_wrong_temp_code'.tr(),
        ),
      );
    }
  }

  Future<void> _onNewPinCreated(
    AuthNewPinCreated event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      AuthCreatePinRequired(
        user: event.user,
        temporaryCode: event.temporaryCode,
        isLoading: true,
      ),
    );
    try {
      final loginResponse = await repository.activateAgent(
        matricule: event.user.matricule,
        codeProvisoire: event.temporaryCode,
        nouveauCode: event.newPin,
      );
      final profil = loginResponse.profil;
      if (profil.allowedModes.isEmpty) {
        await repository.logout();
        emit(
          AuthCreatePinRequired(
            user: event.user,
            temporaryCode: event.temporaryCode,
            error: 'auth.err_no_agent_access'.tr(),
          ),
        );
        return;
      }

      final now = DateTime.now();
      emit(
        AuthAuthenticated(
          user: profil,
          loggedSinceMinutes: now.hour * 60 + now.minute,
          token: loginResponse.jeton,
        ),
      );
    } on ApiException catch (e) {
      emit(
        AuthCreatePinRequired(
          user: event.user,
          temporaryCode: event.temporaryCode,
          error: e.message,
        ),
      );
    } catch (_) {
      emit(
        AuthCreatePinRequired(
          user: event.user,
          temporaryCode: event.temporaryCode,
          error: 'auth.err_wrong_temp_code'.tr(),
        ),
      );
    }
  }

  Future<void> _onProfileRefreshed(
    AuthProfileRefreshed event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! AuthAuthenticated) return;
    try {
      final freshProfile = await repository.fetchProfile();
      if (freshProfile.allowedModes.isNotEmpty) {
        emit(
          AuthAuthenticated(
            user: freshProfile,
            loggedSinceMinutes: current.loggedSinceMinutes,
            token: current.token,
          ),
        );
      }
    } catch (_) {
      // Conserve le profil déjà chargé en cas d'erreur réseau/hors-ligne
    }
  }

  Future<void> _onLanguageChanged(
    AuthLanguageChanged event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! AuthAuthenticated) return;
    emit(
      AuthAuthenticated(
        user: current.user.copyWith(langue: event.langue),
        loggedSinceMinutes: current.loggedSinceMinutes,
        token: current.token,
      ),
    );
    try {
      await repository.updateLanguage(event.langue);
    } catch (_) {
      // Le changement local reste appliqué même hors réseau
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await repository.logout();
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
