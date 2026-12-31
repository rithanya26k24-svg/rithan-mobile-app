/// Compile-time environment configuration supplied via `--dart-define`
/// or `--dart-define-from-file=.env.local`.
///
/// Never hardcode secret API keys, service-role keys, or database passwords
/// in Dart source files.
abstract final class EnvConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'SENIORSYNC_API_BASE_URL',
    defaultValue: '',
  );

  static const String supabaseUrl = String.fromEnvironment(
    'SENIORSYNC_SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SENIORSYNC_SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static const bool useRemoteApi = bool.fromEnvironment(
    'SENIORSYNC_USE_REMOTE_API',
    defaultValue: false,
  );

  /// Returns true only when remote API mode is enabled and configured with an HTTPS URL.
  static bool get isRemoteConfigured =>
      useRemoteApi && isHttpsUrl(apiBaseUrl);

  static bool isHttpsUrl(String url) {
    if (url.trim().isEmpty) return false;
    final uri = Uri.tryParse(url.trim());
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }
}
