import 'package:shared_preferences/shared_preferences.dart';

/// Stockage local du jeton JWT agent (mémoire + SharedPreferences).
class TokenStorage {
  static const String _tokenKey = 'lafile_agent_jwt_token';

  String? _cachedToken;

  Future<String?> getToken() async {
    if (_cachedToken != null && _cachedToken!.isNotEmpty) {
      return _cachedToken;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      _cachedToken = prefs.getString(_tokenKey);
      return _cachedToken;
    } catch (_) {
      return _cachedToken;
    }
  }

  Future<void> saveToken(String token) async {
    _cachedToken = token;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
    } catch (_) {
      // Conservation en mémoire si le stockage local est indisponible
    }
  }

  Future<void> clearToken() async {
    _cachedToken = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
    } catch (_) {
      // Rien à faire
    }
  }
}
