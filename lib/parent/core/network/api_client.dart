import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import 'api_exception.dart';
import 'token_refresh_service.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _defaultTimeout = Duration(seconds: 20);
  String? _token;
  TokenRefreshService? _tokenRefreshService;
  VoidCallback? _sessionExpiredListener;

  String? get authToken => _token;

  void setAuthToken(String? token) {
    _token = token;
  }

  void setTokenRefreshService(TokenRefreshService? refreshService) {
    _tokenRefreshService = refreshService;
  }

  void setSessionExpiredListener(VoidCallback? listener) {
    _sessionExpiredListener = listener;
  }

  Uri buildWebSocketUri(
    String path, {
    Map<String, String>? query,
  }) {
    final base = Uri.parse(ApiConfig.apiBaseUrl);
    final wsScheme = base.scheme == 'https' ? 'wss' : 'ws';
    final basePathSegments = base.pathSegments
        .where((segment) => segment.trim().isNotEmpty)
        .toList(growable: true);

    // If API_BASE_URL is configured as ".../api", websocket should still target "/ws".
    if (basePathSegments.isNotEmpty &&
        basePathSegments.last.toLowerCase() == 'api') {
      basePathSegments.removeLast();
    }

    final cleanPathSegments = path
        .split('/')
        .where((segment) => segment.trim().isNotEmpty)
        .toList(growable: false);

    final pathSegments = <String>[
      ...basePathSegments,
      ...cleanPathSegments,
    ];

    return Uri(
      scheme: wsScheme,
      userInfo: base.userInfo,
      host: base.host,
      port: base.hasPort ? base.port : null,
      pathSegments: pathSegments,
      queryParameters: query,
    );
  }

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('${ApiConfig.apiBaseUrl}$path').replace(queryParameters: query);

  Map<String, String> _headers({
    Map<String, String>? extra,
    bool includeJsonContentType = true,
  }) {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (!includeJsonContentType) {
      headers.remove('Content-Type');
    }
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    if (extra != null) headers.addAll(extra);
    return headers;
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? query,
    Map<String, String>? headers,
    bool retryOnAuthFailure = true,
  }) async {
    return _executeJsonRequest(
      () => _client.get(_uri(path, query), headers: _headers(extra: headers)),
      retryOnAuthFailure: retryOnAuthFailure,
    );
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool retryOnAuthFailure = true,
  }) async {
    return _executeJsonRequest(
      () => _client.post(
        _uri(path),
        headers: _headers(extra: headers),
        body: jsonEncode(body ?? <String, dynamic>{}),
      ),
      retryOnAuthFailure: retryOnAuthFailure,
    );
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool retryOnAuthFailure = true,
  }) async {
    return _executeJsonRequest(
      () => _client.patch(
        _uri(path),
        headers: _headers(extra: headers),
        body: jsonEncode(body ?? <String, dynamic>{}),
      ),
      retryOnAuthFailure: retryOnAuthFailure,
    );
  }

  Future<Map<String, dynamic>> putJson(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool retryOnAuthFailure = true,
  }) async {
    return _executeJsonRequest(
      () => _client.put(
        _uri(path),
        headers: _headers(extra: headers),
        body: jsonEncode(body ?? <String, dynamic>{}),
      ),
      retryOnAuthFailure: retryOnAuthFailure,
    );
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    List<http.MultipartFile> files = const [],
    bool retryOnAuthFailure = true,
  }) async {
    return _executeJsonRequest(
      () async {
        final request = http.MultipartRequest('POST', _uri(path));
        request.headers.addAll(_headers(includeJsonContentType: false));
        request.fields.addAll(fields);
        request.files.addAll(files);
        final streamed = await _client.send(request);
        return http.Response.fromStream(streamed);
      },
      retryOnAuthFailure: retryOnAuthFailure,
    );
  }

  Future<Map<String, dynamic>> getHealth() => getJson('/api/health', retryOnAuthFailure: false);

  Future<Map<String, dynamic>> _executeJsonRequest(
    Future<http.Response> Function() requestBuilder, {
    required bool retryOnAuthFailure,
  }) async {
    final response = await _runWithTimeout(requestBuilder);
    final hasAuthToken = _token != null && _token!.trim().isNotEmpty;

    if (response.statusCode == 401 && retryOnAuthFailure && hasAuthToken) {
      final refreshed = await _attemptTokenRefresh();
      if (refreshed) {
        final retryResponse = await _runWithTimeout(requestBuilder);
        return _decode(retryResponse);
      }
      _sessionExpiredListener?.call();
      throw ApiException.sessionExpired();
    }

    return _decode(response);
  }

  Future<http.Response> _runWithTimeout(Future<http.Response> Function() requestBuilder) async {
    try {
      return await requestBuilder().timeout(_defaultTimeout);
    } on TimeoutException {
      throw ApiException.timeout();
    } on SocketException {
      throw const ApiException(
        message: 'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        message: e.message.isNotEmpty
            ? e.message
            : 'Network error. Please try again.',
      );
    }
  }

  Future<bool> _attemptTokenRefresh() async {
    final refreshService = _tokenRefreshService;
    if (refreshService == null) return false;
    try {
      final refreshedTokens = await refreshService.refresh();
      if (refreshedTokens == null || !refreshedTokens.hasAccessToken) return false;
      setAuthToken(refreshedTokens.accessToken);
      return true;
    } catch (_) {
      return false;
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    dynamic decoded;
    try {
      decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
    } on FormatException {
      final body = response.body.trimLeft();
      final looksLikeHtml = body.startsWith('<!DOCTYPE html') || body.startsWith('<html');
      if (looksLikeHtml) {
        throw ApiException(
          message: 'Server returned HTML instead of JSON. Check API_BASE_URL or deploy latest backend API routes.',
          statusCode: response.statusCode,
        );
      }
      throw ApiException(
        message: 'Invalid server response format (expected JSON).',
        statusCode: response.statusCode,
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw ApiException(
        message: 'Invalid server response payload (expected JSON object).',
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300 || decoded['success'] == false) {
      final message = decoded['message']?.toString() ?? 'Request failed (${response.statusCode})';
      final code = decoded['code']?.toString();
      if (response.statusCode == 401) {
        throw ApiException.sessionExpired(message);
      }
      throw ApiException(
        message: message,
        statusCode: response.statusCode,
        code: code,
      );
    }
    return decoded;
  }
}
