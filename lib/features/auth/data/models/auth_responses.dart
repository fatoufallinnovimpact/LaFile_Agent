import 'agent_user_model.dart';

/// Réponse de `POST /v1/auth/agents/identify`.
class AgentIdentifyResponse {
  final String etape;
  final String nom;

  const AgentIdentifyResponse({
    required this.etape,
    required this.nom,
  });

  factory AgentIdentifyResponse.fromJson(Map<String, dynamic> json) {
    return AgentIdentifyResponse(
      etape: (json['etape'] ?? '').toString().trim(),
      nom: (json['nom'] ?? '').toString().trim(),
    );
  }
}

/// Réponse de `POST /v1/auth/agents/login`.
class AgentLoginResponse {
  final String jeton;
  final String type;
  final String expireDans;
  final AgentUserModel profil;

  const AgentLoginResponse({
    required this.jeton,
    required this.type,
    required this.expireDans,
    required this.profil,
  });

  factory AgentLoginResponse.fromJson(Map<String, dynamic> json) {
    final profilRaw = json['profil'];
    final profilMap = profilRaw is Map<String, dynamic>
        ? profilRaw
        : (profilRaw is Map
            ? Map<String, dynamic>.from(profilRaw)
            : <String, dynamic>{});

    return AgentLoginResponse(
      jeton: (json['jeton'] ?? '').toString(),
      type: (json['type'] ?? 'agent').toString(),
      expireDans: (json['expireDans'] ?? '').toString(),
      profil: AgentUserModel.fromProfilJson(profilMap),
    );
  }
}
