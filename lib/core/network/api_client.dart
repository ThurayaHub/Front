import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:thuraya/core/network/api_config.dart';

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.errors = const [],
    this.retryAfterSeconds,
  });

  final String message;
  final int? statusCode;
  final int? retryAfterSeconds;
  final List<String> errors;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class AuthenticationRequiredException extends ApiException {
  const AuthenticationRequiredException(super.message) : super(statusCode: 401);
}

abstract interface class ApiAuthorizationDelegate {
  Future<String?> getAccessToken();

  Future<String?> refreshAccessToken();

  Future<void> clearSession();
}

class ApiClient {
  ApiClient({
    String? baseUrl,
    http.Client? httpClient,
    this.authorizationDelegate,
    this.useAuthentication = true,
    this.requestTimeout = const Duration(seconds: 12),
  }) : _baseUri = Uri.parse(baseUrl ?? ApiConfig.baseUrl),
       _httpClient = httpClient ?? http.Client();

  static ApiAuthorizationDelegate? defaultAuthorizationDelegate;

  final Uri _baseUri;
  final http.Client _httpClient;
  final ApiAuthorizationDelegate? authorizationDelegate;
  final bool useAuthentication;
  final Duration requestTimeout;

  ApiAuthorizationDelegate? get _authDelegate => useAuthentication
      ? (authorizationDelegate ?? defaultAuthorizationDelegate)
      : null;

  // Private moderator previews stay in memory. Never put a token in an image URL.
  Future<Uint8List> getPrivateBytes(String path) async {
    final uri = _buildUri(path, const {});
    final token = await _authDelegate?.getAccessToken();
    if (token == null || uri.origin != _baseUri.origin) {
      throw const AuthenticationRequiredException('Authentication required.');
    }
    final request = http.Request('GET', uri)
      ..followRedirects = false
      ..headers['Authorization'] = 'Bearer $token';
    final response = await _httpClient.send(request).timeout(requestTimeout);
    final bytes = await response.stream.toBytes().timeout(requestTimeout);
    if (response.statusCode != 200 ||
        response.headers['content-type'] != 'image/jpeg') {
      throw ApiException(
        'Preview unavailable.',
        statusCode: response.statusCode,
      );
    }
    return bytes;
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String> queryParameters = const {},
  }) {
    return _requestJson('GET', path, queryParameters: queryParameters);
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    Map<String, String> queryParameters = const {},
  }) {
    return _requestJson(
      'POST',
      path,
      queryParameters: queryParameters,
      body: body,
    );
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? body,
    Map<String, String> queryParameters = const {},
  }) {
    return _requestJson(
      'PATCH',
      path,
      queryParameters: queryParameters,
      body: body,
    );
  }

  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Object? body,
    Map<String, String> queryParameters = const {},
  }) {
    return _requestJson(
      'DELETE',
      path,
      queryParameters: queryParameters,
      body: body,
    );
  }

  Future<Object?> getResultData(
    String path, {
    Map<String, String> queryParameters = const {},
  }) async {
    final response = await getJson(path, queryParameters: queryParameters);
    return _resultData(response);
  }

  Future<Object?> postResultData(
    String path, {
    Object? body,
    Map<String, String> queryParameters = const {},
  }) async {
    final response = await postJson(
      path,
      body: body,
      queryParameters: queryParameters,
    );
    return _resultData(response);
  }

  Future<Object?> patchResultData(
    String path, {
    Object? body,
    Map<String, String> queryParameters = const {},
  }) async {
    final response = await patchJson(
      path,
      body: body,
      queryParameters: queryParameters,
    );
    return _resultData(response);
  }

  Future<Object?> putResultData(
    String path, {
    Object? body,
    Map<String, String> queryParameters = const {},
  }) async {
    final response = await _requestJson(
      'PUT',
      path,
      body: body,
      queryParameters: queryParameters,
    );
    return _resultData(response);
  }

  Future<Object?> postMultipartResultData(
    String path, {
    Map<String, String> queryParameters = const {},
    required Map<String, String> fields,
    required List<http.MultipartFile> Function() files,
    Duration? timeout,
  }) async {
    final response = await _requestJson(
      'POST',
      path,
      queryParameters: queryParameters,
      timeout: timeout,
      buildRequest: (uri) => http.MultipartRequest('POST', uri)
        ..fields.addAll(fields)
        ..files.addAll(files()),
    );
    return _resultData(response);
  }

  Future<Object?> deleteResultData(
    String path, {
    Object? body,
    Map<String, String> queryParameters = const {},
  }) async {
    final response = await deleteJson(
      path,
      body: body,
      queryParameters: queryParameters,
    );
    return _resultData(response);
  }

  Future<Map<String, dynamic>> _requestJson(
    String method,
    String path, {
    required Map<String, String> queryParameters,
    Object? body,
    http.BaseRequest Function(Uri)? buildRequest,
    Duration? timeout,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final authDelegate = _authDelegate;
    final accessToken = await authDelegate?.getAccessToken();
    var response = await _sendRequest(
      method,
      uri,
      body: body,
      accessToken: accessToken,
      buildRequest: buildRequest,
      timeout: timeout,
    );

    if (response.statusCode == 401 && authDelegate != null) {
      final refreshedToken = await authDelegate.refreshAccessToken();
      if (refreshedToken != null && refreshedToken.isNotEmpty) {
        response = await _sendRequest(
          method,
          uri,
          body: body,
          accessToken: refreshedToken,
          buildRequest: buildRequest,
          timeout: timeout,
        );
      }

      if (response.statusCode == 401) {
        await authDelegate.clearSession();
        throw AuthenticationRequiredException(
          _readMessage(response.body) ?? 'Authentication is required.',
        );
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _readMessage(response.body) ?? 'The request failed.',
        statusCode: response.statusCode,
        retryAfterSeconds: response.retryAfterSeconds,
        errors: _readErrors(response.body),
      );
    }

    if (response.body is! Map) {
      throw ApiException(
        'The server returned an invalid response.',
        statusCode: response.statusCode,
      );
    }

    return Map<String, dynamic>.from(response.body as Map);
  }

  Uri _buildUri(String path, Map<String, String> queryParameters) {
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    final baseWithTrailingSlash = _baseUri.toString().endsWith('/')
        ? _baseUri
        : Uri.parse('${_baseUri.toString()}/');
    return baseWithTrailingSlash
        .resolve(normalizedPath)
        .replace(
          queryParameters: queryParameters.isEmpty ? null : queryParameters,
        );
  }

  Future<_ApiResponse> _sendRequest(
    String method,
    Uri uri, {
    Object? body,
    String? accessToken,
    http.BaseRequest Function(Uri)? buildRequest,
    Duration? timeout,
  }) async {
    final request = buildRequest?.call(uri) ?? http.Request(method, uri);
    request.headers['Accept'] = 'application/json';
    if (accessToken != null && accessToken.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $accessToken';
    }
    if (body != null && request is http.Request) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final limit = timeout ?? requestTimeout;
    final rawResponse = await _httpClient.send(request).timeout(limit);
    final seconds = rawResponse.statusCode == 429
        ? int.tryParse(rawResponse.headers['retry-after'] ?? '')
        : null;
    final retryAfter = seconds != null && seconds > 0 && seconds <= 86400
        ? seconds
        : null;
    final responseBody = await rawResponse.stream.bytesToString().timeout(
      limit,
    );

    Object? decodedBody;
    if (responseBody.isNotEmpty) {
      try {
        decodedBody = jsonDecode(responseBody);
      } on FormatException {
        throw ApiException(
          'The server returned an invalid response.',
          statusCode: rawResponse.statusCode,
          retryAfterSeconds: retryAfter,
        );
      }
    }

    return _ApiResponse(rawResponse.statusCode, decodedBody, retryAfter);
  }

  Object? _resultData(Map<String, dynamic> response) {
    if (response['success'] != true) {
      final statusCode = response['statusCode'];
      throw ApiException(
        response['message'] is String
            ? response['message'] as String
            : 'The request failed.',
        statusCode: statusCode is num ? statusCode.toInt() : null,
        errors: _readErrors(response),
      );
    }
    return response['data'];
  }

  void close() => _httpClient.close();

  static String? _readMessage(Object? decodedBody) {
    if (decodedBody is Map && decodedBody['message'] is String) {
      return decodedBody['message'] as String;
    }
    return null;
  }

  static List<String> _readErrors(Object? response) {
    final errors = response is Map ? response['errors'] : null;
    return errors is List
        ? List.unmodifiable(errors.whereType<String>())
        : const [];
  }
}

class _ApiResponse {
  const _ApiResponse(this.statusCode, this.body, this.retryAfterSeconds);

  final int statusCode;
  final Object? body;
  final int? retryAfterSeconds;
}
