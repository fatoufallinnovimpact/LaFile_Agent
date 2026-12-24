import 'package:dio/dio.dart';
import 'api_endpoints.dart';
import 'api_exception.dart';
import 'token_storage.dart';

/// Client HTTP centralisé basé sur Dio avec injection automatique du jeton JWT.
class ApiClient {
  ApiClient({
    required this.tokenStorage,
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiEndpoints.baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStorage tokenStorage;

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: data,
        options: headers != null ? Options(headers: headers) : null,
      );
      return _normalizeMap(response.data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: headers != null ? Options(headers: headers) : null,
      );
      return _normalizeMap(response.data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  /// GET renvoyant la réponse brute (Map ou List) pour les endpoints retournant un tableau JSON.
  Future<dynamic> getRaw(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: headers != null ? Options(headers: headers) : null,
      );
      return response.data;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? data,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.patch<dynamic>(
        path,
        data: data,
        options: headers != null ? Options(headers: headers) : null,
      );
      return _normalizeMap(response.data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  /// Envoi `multipart/form-data` (ex. `POST /v1/agents/photos`).
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required FormData formData,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: formData,
        options: Options(
          headers: {
            ...?headers,
            'Content-Type': 'multipart/form-data',
          },
        ),
      );
      return _normalizeMap(response.data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Map<String, dynamic> _normalizeMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }

  ApiException _mapDioError(DioException e) {
    final statusCode = e.response?.statusCode;
    final body = e.response?.data;

    String? serverMessage;
    if (body is Map) {
      final rawMsg = body['message'] ?? body['error'] ?? body['detail'];
      if (rawMsg is String && rawMsg.trim().isNotEmpty) {
        serverMessage = rawMsg.trim();
      } else if (rawMsg is List && rawMsg.isNotEmpty) {
        serverMessage = rawMsg.map((e) => e.toString()).join('\n');
      }
    }

    if (serverMessage != null) {
      return ApiException(serverMessage, statusCode: statusCode);
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const ApiException(
        'Délai de connexion dépassé. Vérifiez votre réseau.',
      );
    }

    if (e.type == DioExceptionType.connectionError) {
      return const ApiException(
        'Impossible de joindre le serveur. Vérifiez votre connexion internet.',
      );
    }

    return ApiException(
      'Erreur serveur (${statusCode ?? 'inconnue'}). Veuillez réessayer.',
      statusCode: statusCode,
    );
  }
}
