import 'dart:async';

import '../core/env_config.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Secure API configuration and header builder.
/// - Enforces HTTPS endpoints.
/// - Reads base URLs strictly from [EnvConfig] (never hardcoded secrets).
/// - Attaches bearer tokens dynamically for persistent authenticated requests.
class SecureApiClient {
  SecureApiClient({
    String? baseUrl,
    this.timeout = const Duration(seconds: 15),
  }) : baseUrl = (baseUrl ?? EnvConfig.apiBaseUrl).trim();

  final String baseUrl;
  final Duration timeout;
  String? _authToken;

  bool get isConfigured => EnvConfig.isHttpsUrl(baseUrl);

  void setAuthToken(String? token) {
    _authToken = (token == null || token.trim().isEmpty) ? null : token.trim();
  }

  Map<String, String> buildHeaders({bool includeAuth = true}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (includeAuth && _authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    if (EnvConfig.supabaseAnonKey.isNotEmpty) {
      headers['apikey'] = EnvConfig.supabaseAnonKey;
    }
    return headers;
  }

  Uri resolveEndpoint(String path) {
    if (!isConfigured) {
      throw const ApiException(
        'Secure HTTPS backend URL is not configured.',
      );
    }
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$cleanBase$cleanPath');
    if (uri.scheme != 'https') {
      throw const ApiException('Only HTTPS API endpoints are permitted.');
    }
    return uri;
  }
}
