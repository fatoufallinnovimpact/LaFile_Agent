import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lafile_agent/core/di/app_providers.dart';
import 'package:lafile_agent/core/network/api_client.dart';
import 'package:lafile_agent/core/network/api_exception.dart';
import 'package:lafile_agent/core/network/app_params_cubit.dart';
import 'package:lafile_agent/core/network/realtime_service.dart';
import 'package:lafile_agent/core/network/token_storage.dart';
import 'package:lafile_agent/core/utils/app_constants.dart';
import 'package:lafile_agent/features/auth/data/models/agent_user_model.dart';
import 'package:lafile_agent/features/auth/data/models/auth_responses.dart';
import 'package:lafile_agent/features/auth/data/repositories/auth_repository.dart';
import 'package:lafile_agent/features/zone/data/models/zone_models.dart';
import 'package:lafile_agent/features/zone/data/repositories/zone_repository.dart';
import 'package:lafile_agent/main.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository()
      : super(
          apiClient: ApiClient(tokenStorage: TokenStorage()),
          tokenStorage: TokenStorage(),
        );

  @override
  Future<AgentIdentifyResponse> identifyAgent(String matricule) async {
    if (matricule == 'PAD-0002') {
      return AgentIdentifyResponse.fromJson(const {
        'etape': 'code',
        'nom': 'Fatou',
      });
    }
    if (matricule == 'PAD-0005') {
      return AgentIdentifyResponse.fromJson(const {
        'etape': 'code_provisoire',
        'nom': 'Aby',
      });
    }
    throw const ApiException('Matricule inconnu.', statusCode: 404);
  }

  @override
  Future<bool> verifyTemporaryCode({
    required String matricule,
    required String codeProvisoire,
  }) async {
    if (matricule == 'PAD-0005' && codeProvisoire == '121483') {
      return true;
    }
    throw const ApiException('Code provisoire incorrect.', statusCode: 401);
  }

  @override
  Future<AgentLoginResponse> activateAgent({
    required String matricule,
    required String codeProvisoire,
    required String nouveauCode,
  }) async {
    return AgentLoginResponse.fromJson(const {
      'jeton': 'fake-activated-jwt',
      'type': 'agent',
      'expireDans': '12h',
      'profil': {
        'type': 'agent',
        'id': 'c0805c6a-55b8-4377-9c1d-aaf57a51cd85',
        'nom': 'Aby FALL',
        'matricule': 'PAD-0005',
        'langue': 'fr',
        'role': 'agent_zone',
        'libelleRole': 'Agent de zone',
        'site': null,
        'postes': ['zone'],
      },
    });
  }

  @override
  Future<AgentLoginResponse> loginAgent({
    required String matricule,
    required String code,
  }) async {
    if (matricule == 'PAD-0002' && code == '121214') {
      return AgentLoginResponse.fromJson(const {
        'jeton': 'fake-jwt-token',
        'type': 'agent',
        'expireDans': '12h',
        'profil': {
          'type': 'agent',
          'id': 'f0b58a7d-d0d4-4afd-ac26-4c15d05dd49e',
          'nom': 'Fatou FALL',
          'matricule': 'PAD-0002',
          'langue': 'fr',
          'role': 'agent_zone',
          'libelleRole': 'Agent de zone',
          'site': 'Parking GFC',
          'postes': ['zone'],
        },
      });
    }
    throw const ApiException('Code incorrect.', statusCode: 401);
  }

  @override
  Future<AgentUserModel> fetchProfile() async {
    return AgentUserModel.fromProfilJson(const {
      'type': 'agent',
      'id': 'f0b58a7d-d0d4-4afd-ac26-4c15d05dd49e',
      'nom': 'Fatou FALL',
      'matricule': 'PAD-0002',
      'langue': 'fr',
      'role': 'agent_zone',
      'libelleRole': 'Agent de zone',
      'site': 'Parking GFC',
      'postes': ['zone'],
    });
  }

  @override
  Future<void> updateLanguage(String langue) async {}

  @override
  Future<void> logout() async {}
}

class _FakeRealtimeService extends RealtimeService {
  @override
  void connect(String jeton) {}

  @override
  void disconnect() {}
}

class _FakeAppParamsRepository extends AppParamsRepository {
  _FakeAppParamsRepository()
      : super(apiClient: ApiClient(tokenStorage: TokenStorage()));

  @override
  Future<AppParamsModel> fetchParams({bool forceRefresh = false}) async {
    return const AppParamsModel(
      androidMapsKey: 'test-android-key',
      iosMapsKey: 'test-ios-key',
      androidMapsEnabled: true,
      iosMapsEnabled: true,
    );
  }
}

class _FakeZoneRepository extends ZoneRepository {
  _FakeZoneRepository()
      : super(apiClient: ApiClient(tokenStorage: TokenStorage()));

  @override
  Future<AgentReferencesData> fetchReferences() async {
    return AgentReferencesData.fromJson(const {
      'zones': [
        {
          'id': 'GFC',
          'nom': 'Parking GFC',
          'type': 'proche',
          'capacite': 3,
          'avanceMaxMin': 120,
        },
      ],
    });
  }

  @override
  Future<ZoneDashboardData> fetchZoneDashboard(String zoneId) async {
    return ZoneDashboardData.fromJson(const {
      'zone': {
        'id': 'GFC',
        'nom': 'Parking GFC',
        'type': 'proche',
        'capacite': 3,
        'avanceMaxMin': 120,
      },
      'occupation': 0,
      'presents': [],
      'attendus': [],
      'passages': [
        {
          'le': '2026-12-23T11:44:13.454Z',
          'sens': 'entree',
          'resultat': 'accepte',
          'detail': null,
          'plaque': 'DK1234AA',
          'reference': 'RDV-19',
          'agent': 'Fatou FALL',
        },
      ],
    });
  }
}

void main() {
  testWidgets('Parcours Splash -> Onboarding -> Connexion API -> Accueil Agent',
      (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppConstants.supportedLocales,
        path: AppConstants.translationsPath,
        fallbackLocale: AppConstants.fallbackLocale,
        startLocale: AppConstants.fallbackLocale,
        saveLocale: false,
        child: AppProviders(
          authRepositoryOverride: _FakeAuthRepository(),
          realtimeServiceOverride: _FakeRealtimeService(),
          appParamsRepositoryOverride: _FakeAppParamsRepository(),
          zoneRepositoryOverride: _FakeZoneRepository(),
          child: const LaFileAgentApp(),
        ),
      ),
    );
    await tester.pump();

    // Splash affiché
    expect(find.text('Application agent'), findsOneWidget);

    // Fin du timer du Splash -> transition vers Onboarding
    await tester.pump(AppConstants.splashHoldDuration);
    await tester.pumpAndSettle();
    expect(find.text('Passer'), findsOneWidget);
    expect(find.text('Scannez en un geste'), findsOneWidget);

    // Clic sur Passer -> page de connexion
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    expect(find.text('Continuer'), findsOneWidget);

    // Saisie du matricule PAD-0002 -> identify retourne "Fatou"
    await tester.enterText(find.byType(TextField), 'PAD-0002');
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour Fatou'), findsOneWidget);

    // Saisie du code PIN 121214 -> login retourne poste "zone"
    for (final digit in ['1', '2', '1', '2', '1', '4']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Bonjour Fatou'), findsNothing);
    expect(find.text("Zone d'approche"), findsOneWidget);

    // Changement de langue en direct depuis les initiales FF -> anglais instantané
    await tester.tap(find.text('FF'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Langue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('End of shift'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Approach Zone'), findsOneWidget);
  });
}
