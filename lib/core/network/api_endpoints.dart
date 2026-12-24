/// Endpoints centralisés de l'API La File (`https://lafile-api.innov.sn`).
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://lafile-api.innov.sn';
  static const String realtimeUrl = '$baseUrl/realtime';

  // Paramètres publics des apps (clés Google Maps & activation)
  static const String appParams = '/v1/app/params';

  // Application Agent — Références, Zones & Rendez-vous
  static const String agentReferences = '/v1/agents/references';
  static String agentZoneById(String id) => '/v1/agents/zones/$id';
  static const String agentZoneEntry = '/v1/agents/zones/entry';
  static const String agentZoneExit = '/v1/agents/zones/exit';
  static const String agentAppointments = '/v1/agents/appointments';
  static const String agentBeaconsExpected = '/v1/agents/beacons/expected';
  static const String agentBeaconsPose = '/v1/agents/beacons';
  static const String agentGoods = '/v1/agents/goods';
  static String agentGoodsById(String id) => '/v1/agents/goods/$id';
  static const String agentPhotos = '/v1/agents/photos';
  static const String agentPickup = '/v1/agents/pickup';

  // Authentification Agent
  static const String authAgentIdentify = '/v1/auth/agents/identify';
  static const String authAgentLogin = '/v1/auth/agents/login';
  static const String authAgentVerifyTempCode =
      '/v1/auth/agents/temporary-code/verify';
  static const String authAgentActivate = '/v1/auth/agents/activate';
  static const String authMe = '/v1/auth/me';
  static const String authLanguage = '/v1/auth/language';
  static const String authLogout = '/v1/auth/logout';
}
