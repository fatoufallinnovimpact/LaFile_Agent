import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/token_storage.dart';
import '../models/agent_user_model.dart';
import '../models/auth_responses.dart';

/// Repository d'authentification connecté à l'API La File (`/v1/auth/agents/*`).
/// Aucun compte fictif local : seuls les agents existant en base peuvent se connecter.
class AuthRepository {
  AuthRepository({
    required this.apiClient,
    required this.tokenStorage,
  });

  final ApiClient apiClient;
  final TokenStorage tokenStorage;

  /// Étape 1 : vérifie le matricule et récupère l'étape suivante + le nom de l'agent.
  Future<AgentIdentifyResponse> identifyAgent(String matricule) async {
    final data = await apiClient.post(
      ApiEndpoints.authAgentIdentify,
      data: {'matricule': matricule},
    );
    return AgentIdentifyResponse.fromJson(data);
  }

  /// Étape 2 : authentifie l'agent par matricule + code PIN à 6 chiffres et stocke le JWT.
  Future<AgentLoginResponse> loginAgent({
    required String matricule,
    required String code,
  }) async {
    final data = await apiClient.post(
      ApiEndpoints.authAgentLogin,
      data: {
        'matricule': matricule,
        'code': code,
      },
    );
    final response = AgentLoginResponse.fromJson(data);
    if (response.jeton.isNotEmpty) {
      await tokenStorage.saveToken(response.jeton);
    }
    return response;
  }

  /// Vérifie le code provisoire donné par l'administrateur (`POST /v1/auth/agents/temporary-code/verify`).
  Future<bool> verifyTemporaryCode({
    required String matricule,
    required String codeProvisoire,
  }) async {
    final data = await apiClient.post(
      ApiEndpoints.authAgentVerifyTempCode,
      data: {
        'matricule': matricule,
        'codeProvisoire': codeProvisoire,
      },
    );
    return data['valide'] == true;
  }

  /// Active le compte agent avec le code provisoire + nouveau code PIN (`POST /v1/auth/agents/activate`).
  Future<AgentLoginResponse> activateAgent({
    required String matricule,
    required String codeProvisoire,
    required String nouveauCode,
  }) async {
    final data = await apiClient.post(
      ApiEndpoints.authAgentActivate,
      data: {
        'matricule': matricule,
        'codeProvisoire': codeProvisoire,
        'nouveauCode': nouveauCode,
      },
    );
    final response = AgentLoginResponse.fromJson(data);
    if (response.jeton.isNotEmpty) {
      await tokenStorage.saveToken(response.jeton);
    }
    return response;
  }

  /// Récupère le profil à jour de l'agent connecté (`GET /v1/auth/me`).
  Future<AgentUserModel> fetchProfile() async {
    final data = await apiClient.get(ApiEndpoints.authMe);
    return AgentUserModel.fromProfilJson(data);
  }

  /// Met à jour la langue préférée côté serveur (`PATCH /v1/auth/language`).
  Future<void> updateLanguage(String langue) async {
    final token = await tokenStorage.getToken();
    if (token == null || token.isEmpty) return;
    await apiClient.patch(
      ApiEndpoints.authLanguage,
      data: {'langue': langue},
    );
  }

  /// Déconnexion serveur (`POST /v1/auth/logout` avec Bearer JWT) puis suppression du token local.
  Future<void> logout() async {
    try {
      final token = await tokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        await apiClient.post(ApiEndpoints.authLogout);
      }
    } catch (_) {
      // On déconnecte toujours localement même si le réseau est coupé ou le jeton expiré
    } finally {
      await tokenStorage.clearToken();
    }
  }
}
