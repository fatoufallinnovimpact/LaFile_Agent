import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'api_client.dart';
import 'api_endpoints.dart';

/// Paramètres publics renvoyés par `GET /v1/app/params` (clés Maps & activation).
class AppParamsModel extends Equatable {
  final String? androidMapsKey;
  final String? iosMapsKey;
  final String? webMapsKey;
  final bool androidMapsEnabled;
  final bool iosMapsEnabled;
  final bool webMapsEnabled;

  const AppParamsModel({
    this.androidMapsKey,
    this.iosMapsKey,
    this.webMapsKey,
    this.androidMapsEnabled = true,
    this.iosMapsEnabled = true,
    this.webMapsEnabled = true,
  });

  factory AppParamsModel.fromJson(Map<String, dynamic> json) {
    final maps = json['maps'] is Map ? json['maps'] as Map : const {};
    final enabled =
        json['mapsEnabled'] is Map ? json['mapsEnabled'] as Map : const {};

    String? parseKey(dynamic v) {
      final s = v?.toString().trim();
      return (s == null || s.isEmpty) ? null : s;
    }

    return AppParamsModel(
      androidMapsKey: parseKey(maps['android']),
      iosMapsKey: parseKey(maps['ios']),
      webMapsKey: parseKey(maps['web']),
      androidMapsEnabled: enabled['android'] == true,
      iosMapsEnabled: enabled['ios'] == true,
      webMapsEnabled: enabled['web'] == true,
    );
  }

  /// Indique si Google Maps est activé ET doté d'une clé pour la plateforme courante.
  bool get isGoogleMapsActiveForCurrentPlatform {
    if (kIsWeb) {
      return webMapsEnabled && webMapsKey != null;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return androidMapsEnabled && androidMapsKey != null;
      case TargetPlatform.iOS:
        return iosMapsEnabled && iosMapsKey != null;
      default:
        return false;
    }
  }

  @override
  List<Object?> get props => [
        androidMapsKey,
        iosMapsKey,
        webMapsKey,
        androidMapsEnabled,
        iosMapsEnabled,
        webMapsEnabled,
      ];
}

/// Repository des paramètres applicatifs avec cache mémoire de 5 minutes.
class AppParamsRepository {
  AppParamsRepository({required this.apiClient});

  final ApiClient apiClient;
  static const Duration _cacheTtl = Duration(minutes: 5);

  AppParamsModel? _cached;
  DateTime? _cachedAt;

  Future<AppParamsModel> fetchParams({bool forceRefresh = false}) async {
    final now = DateTime.now();
    if (!forceRefresh &&
        _cached != null &&
        _cachedAt != null &&
        now.difference(_cachedAt!) < _cacheTtl) {
      return _cached!;
    }

    final data = await apiClient.get(ApiEndpoints.appParams);
    final parsed = AppParamsModel.fromJson(data);
    _cached = parsed;
    _cachedAt = now;
    return parsed;
  }
}

/// Cubit global exposant les paramètres de l'application (`GET /v1/app/params`).
class AppParamsCubit extends Cubit<AppParamsModel> {
  AppParamsCubit({required this.repository})
      : super(
          const AppParamsModel(
            androidMapsKey: 'configured',
            iosMapsKey: 'configured',
            androidMapsEnabled: true,
            iosMapsEnabled: true,
          ),
        );

  final AppParamsRepository repository;

  Future<void> load({bool forceRefresh = false}) async {
    try {
      final params = await repository.fetchParams(forceRefresh: forceRefresh);
      emit(params);
    } catch (_) {
      // Garde les paramètres précédents en cas de mode hors réseau
    }
  }
}
