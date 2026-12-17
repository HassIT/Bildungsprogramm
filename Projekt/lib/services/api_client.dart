import 'package:dio/dio.dart';

import '../config/api_config.dart';
import 'storage.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  bool get isNetworkError => statusCode == null;

  @override
  String toString() => message;
}

/// Dünner Wrapper um Dio mit einheitlicher Fehlerbehandlung.
class ApiClient {
  ApiClient({Dio? dio, String? baseUrl})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? ApiConfig.baseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
                sendTimeout: const Duration(seconds: 10),
                headers: const {'Accept': 'application/json'},
                responseType: ResponseType.json,
              ),
            ) {
    if (baseUrl != null) {
      _dio.options.baseUrl = baseUrl;
    }

    // Hängt den gespeicherten Auth-Token automatisch als Bearer-Header an jede
    // Anfrage. Das Backend liest den Token ausschließlich aus diesem Header.
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await Storage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;

  String get baseUrl => _dio.options.baseUrl;

  Future<List<dynamic>> getList(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final data = await _request(() => _dio.get<dynamic>(path, queryParameters: query));
    final list = data is Map<String, dynamic> ? data['data'] : data;
    return list is List ? list : const [];
  }

  Future<Map<String, dynamic>> getObject(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final data = await _request(() => _dio.get<dynamic>(path, queryParameters: query));
    final object = data is Map<String, dynamic> ? data['data'] : data;
    if (object is Map<String, dynamic>) return object;
    throw const ApiException('Unerwartete Antwort der API.');
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final data = await _request(() => _dio.post<dynamic>(path, data: body));
    final object = data is Map<String, dynamic> ? data['data'] : data;
    if (object is Map<String, dynamic>) return object;
    throw const ApiException('Unerwartete Antwort der API.');
  }

  /// Sendet ein Formular inklusive Dateien (multipart/form-data).
  ///
  /// [files] ordnet Feldnamen (z. B. `images`) den Dateien zu.
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    Map<String, String> fields = const {},
    Map<String, List<MultipartFile>> files = const {},
  }) async {
    final form = FormData();
    fields.forEach((key, value) => form.fields.add(MapEntry(key, value)));
    files.forEach((field, list) {
      for (final file in list) {
        form.files.add(MapEntry(field, file));
      }
    });

    final data = await _request(
      () => _dio.post<dynamic>(
        path,
        data: form,
        options: Options(
          sendTimeout: const Duration(minutes: 10),
          receiveTimeout: const Duration(minutes: 5),
        ),
      ),
    );
    final object = data is Map<String, dynamic> ? data['data'] : data;
    if (object is Map<String, dynamic>) return object;
    throw const ApiException('Unerwartete Antwort der API.');
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final data = await _request(() => _dio.patch<dynamic>(path, data: body));
    final object = data is Map<String, dynamic> ? data['data'] : data;
    if (object is Map<String, dynamic>) return object;
    throw const ApiException('Unerwartete Antwort der API.');
  }

  Future<void> delete(String path) async {
    await _request(() => _dio.delete<dynamic>(path));
  }

  /// Löscht eine Ressource und liefert die optionale Daten-Nutzlast zurück.
  Future<Map<String, dynamic>> deleteObject(String path) async {
    final data = await _request(() => _dio.delete<dynamic>(path));
    if (data is Map<String, dynamic>) {
      final object = data['data'];
      if (object is Map<String, dynamic>) return object;
      return const {};
    }
    return const {};
  }

  Future<dynamic> _request(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      return response.data;
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  ApiException _toApiException(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;

    String? code;
    String? message;
    if (data is Map) {
      final apiError = data['error'];
      if (apiError is Map) {
        code = apiError['code']?.toString();
        message = apiError['message']?.toString();
      }
    }

    if (message == null) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          message = 'Zeitüberschreitung bei der Verbindung zur API.';
          break;
        case DioExceptionType.connectionError:
          message = 'Die API ist nicht erreichbar. Läuft das Backend?';
          break;
        default:
          message = status != null
              ? 'API-Fehler (HTTP $status).'
              : 'Unbekannter Netzwerkfehler.';
      }
    }

    return ApiException(message, statusCode: status, code: code);
  }
}
