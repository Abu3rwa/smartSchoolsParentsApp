import '../../../core/network/api_client.dart';
import '../../../core/storage/token_store.dart';
import '../domain/parent_user.dart';

class AuthLoginResult {
  const AuthLoginResult({
    required this.user,
    required this.tokens,
  });

  final ParentUser user;
  final TokenPair tokens;
}

class AuthRepository {
  AuthRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthLoginResult> login({
    required String email,
    required String password,
  }) async {
    final result = await _apiClient.postJson(
      '/api/auth/login',
      body: {'email': email.trim(), 'password': password},
      retryOnAuthFailure: false,
    );
    final data = (result['data'] as Map<String, dynamic>? ?? <String, dynamic>{});
    final token = (data['token'] ?? '').toString();
    final refreshToken = (data['refreshToken'] ?? '').toString();
    final userJson = (data['user'] as Map<String, dynamic>? ?? <String, dynamic>{});
    final user = ParentUser.fromJson(userJson);
    if (token.isEmpty || user.id.isEmpty) {
      throw Exception('Invalid login response');
    }
    return AuthLoginResult(
      user: user,
      tokens: TokenPair(
        accessToken: token,
        refreshToken: refreshToken,
      ),
    );
  }

  Future<ParentUser> getMe() async {
    final result = await _apiClient.getJson('/api/auth/me');
    final data = (result['data'] as Map<String, dynamic>? ?? <String, dynamic>{});
    final userJson = (data['user'] as Map<String, dynamic>? ?? <String, dynamic>{});
    final user = ParentUser.fromJson(userJson);
    if (user.id.isEmpty) throw Exception('Invalid profile response');
    return user;
  }

  Future<TokenPair> refreshSession(String refreshToken) async {
    final result = await _apiClient.postJson(
      '/api/auth/refresh',
      body: {'refreshToken': refreshToken},
      retryOnAuthFailure: false,
    );
    final data = (result['data'] as Map<String, dynamic>? ?? <String, dynamic>{});
    final token = (data['token'] ?? '').toString();
    final nextRefreshToken = (data['refreshToken'] ?? '').toString();
    if (token.isEmpty) {
      throw Exception('Invalid refresh response');
    }
    return TokenPair(
      accessToken: token,
      refreshToken: nextRefreshToken,
    );
  }

  Future<void> logout() async {
    await _apiClient.postJson(
      '/api/auth/logout',
      body: const <String, dynamic>{},
      retryOnAuthFailure: false,
    );
  }
}
