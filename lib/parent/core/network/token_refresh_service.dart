import '../storage/token_store.dart';

typedef RefreshTokenExecutor = Future<TokenPair> Function(String refreshToken);

class TokenRefreshService {
  TokenRefreshService({
    required TokenStore tokenStore,
    required RefreshTokenExecutor refreshTokenExecutor,
  })  : _tokenStore = tokenStore,
        _refreshTokenExecutor = refreshTokenExecutor;

  final TokenStore _tokenStore;
  final RefreshTokenExecutor _refreshTokenExecutor;

  Future<TokenPair?>? _inFlight;

  Future<TokenPair?> refresh() {
    final existing = _inFlight;
    if (existing != null) return existing;
    final future = _performRefresh();
    _inFlight = future;
    future.whenComplete(() => _inFlight = null);
    return future;
  }

  Future<TokenPair?> _performRefresh() async {
    final storedTokens = await _tokenStore.readTokens();
    if (storedTokens == null || !storedTokens.hasRefreshToken) {
      return null;
    }
    final nextTokens = await _refreshTokenExecutor(storedTokens.refreshToken);
    await _tokenStore.saveTokens(
      accessToken: nextTokens.accessToken,
      refreshToken: nextTokens.refreshToken,
    );
    return nextTokens.hasAccessToken ? nextTokens : null;
  }
}
