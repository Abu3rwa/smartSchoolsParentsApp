import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenPair {
  const TokenPair({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  bool get hasAccessToken => accessToken.trim().isNotEmpty;
  bool get hasRefreshToken => refreshToken.trim().isNotEmpty;
}

class ParentLoginCredentials {
  const ParentLoginCredentials({required this.email, this.password = ''});

  final String email;
  final String password;
}

class TokenStore {
  TokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _accessTokenKey = 'parent_auth_access_token';
  static const _refreshTokenKey = 'parent_auth_refresh_token';
  static const _savedEmailKey = 'parent_saved_email';
  static const _savedPasswordKey = 'parent_saved_password';
  final FlutterSecureStorage _storage;

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  Future<void> saveToken(String token) =>
      saveTokens(accessToken: token, refreshToken: '');

  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<TokenPair?> readTokens() async {
    final accessToken = await readAccessToken();
    final refreshToken = await readRefreshToken();
    if ((accessToken ?? '').trim().isEmpty &&
        (refreshToken ?? '').trim().isEmpty)
      return null;
    return TokenPair(
      accessToken: accessToken ?? '',
      refreshToken: refreshToken ?? '',
    );
  }

  Future<String?> readToken() => readAccessToken();

  Future<void> saveParentLoginCredentials({
    required String email,
    required String password,
  }) async {
    await _storage.write(key: _savedEmailKey, value: email.trim());
    // Never persist plaintext passwords.
    await _storage.delete(key: _savedPasswordKey);
  }

  Future<ParentLoginCredentials?> readParentLoginCredentials() async {
    final email = (await _storage.read(key: _savedEmailKey) ?? '').trim();
    // Cleanup any legacy stored password value from older builds.
    await _storage.delete(key: _savedPasswordKey);
    if (email.isEmpty) return null;
    return ParentLoginCredentials(email: email);
  }

  Future<void> clearParentLoginCredentials() async {
    await _storage.delete(key: _savedEmailKey);
    await _storage.delete(key: _savedPasswordKey);
  }

  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _savedPasswordKey);
  }
}
