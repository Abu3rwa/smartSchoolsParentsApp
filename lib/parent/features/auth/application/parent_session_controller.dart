import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/token_refresh_service.dart';
import '../../../core/storage/token_store.dart';
import '../../notifications/application/parent_device_token_controller.dart';
import '../data/auth_repository.dart';
import '../domain/parent_user.dart';

class ParentSessionController extends ChangeNotifier {
  ParentSessionController({
    required ApiClient apiClient,
    required TokenStore tokenStore,
    required AuthRepository authRepository,
    required ParentDeviceTokenController deviceTokenController,
  }) : _apiClient = apiClient,
       _tokenStore = tokenStore,
       _authRepository = authRepository,
       _deviceTokenController = deviceTokenController {
    _wireApiClient();
  }

  ApiClient _apiClient;
  TokenStore _tokenStore;
  AuthRepository _authRepository;
  ParentDeviceTokenController _deviceTokenController;
  TokenRefreshService? _tokenRefreshService;
  bool _bootstrapped = false;

  ParentUser? _user;
  bool _bootstrapping = false;
  bool _authLoading = false;
  String? _error;
  bool _sessionExpired = false;

  ParentUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isBootstrapping => _bootstrapping;
  bool get isAuthLoading => _authLoading;
  String? get error => _error;
  bool get sessionExpired => _sessionExpired;

  void updateDependencies({
    required ApiClient apiClient,
    required TokenStore tokenStore,
    required AuthRepository authRepository,
    required ParentDeviceTokenController deviceTokenController,
  }) {
    _apiClient = apiClient;
    _tokenStore = tokenStore;
    _authRepository = authRepository;
    _deviceTokenController = deviceTokenController;
    _wireApiClient();
  }

  void bootstrapIfNeeded() {
    if (_bootstrapped) return;
    _bootstrapped = true;
    unawaited(bootstrap());
  }

  void _wireApiClient() {
    _tokenRefreshService = TokenRefreshService(
      tokenStore: _tokenStore,
      refreshTokenExecutor: (refreshToken) =>
          _authRepository.refreshSession(refreshToken),
    );
    _apiClient.setTokenRefreshService(_tokenRefreshService);
    _apiClient.setSessionExpiredListener(_handleSessionExpired);
  }

  Future<void> _handleSessionExpired() async {
    final hadActiveSession = _user != null;
    _deviceTokenController.clearRegisteredState();
    _sessionExpired = true;
    _error = hadActiveSession
        ? 'Your session expired. Please sign in again.'
        : null;
    _user = null;
    _apiClient.setAuthToken(null);
    await _tokenStore.clear();
    notifyListeners();
  }

  Future<void> bootstrap() async {
    if (_bootstrapping) return;
    _bootstrapping = true;
    _error = null;
    _sessionExpired = false;
    notifyListeners();
    try {
      final tokens = await _tokenStore.readTokens();
      if (tokens == null) return;

      var accessToken = tokens.accessToken;
      if (accessToken.trim().isEmpty && tokens.hasRefreshToken) {
        final refreshed = await _tokenRefreshService?.refresh();
        accessToken = refreshed?.accessToken ?? '';
      }
      if (accessToken.trim().isEmpty) return;

      _apiClient.setAuthToken(accessToken);
      final me = await _authRepository.getMe();
      if (me.role != 'parent') {
        await logout();
        throw Exception('This mobile app is for parent accounts only.');
      }
      _user = me;
      _sessionExpired = false;
      await _deviceTokenController.syncAuthState(isAuthenticated: true);
    } catch (e) {
      final message = e is ApiException
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      final isSessionExpired = e is ApiException && e.isSessionExpired;
      _error = isSessionExpired ? null : message;
      _user = null;
      if (isSessionExpired) {
        await _tokenStore.clear();
        _apiClient.setAuthToken(null);
      }
    } finally {
      _bootstrapping = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _authLoading = true;
    _error = null;
    _sessionExpired = false;
    notifyListeners();
    try {
      final result = await _authRepository.login(
        email: email,
        password: password,
      );
      final user = result.user;
      if (user.role != 'parent') {
        throw Exception('This mobile app is for parent accounts only.');
      }
      _apiClient.setAuthToken(result.tokens.accessToken);
      await _tokenStore.saveTokens(
        accessToken: result.tokens.accessToken,
        refreshToken: result.tokens.refreshToken,
      );
      _user = user;
      _error = null;
      await _deviceTokenController.syncAuthState(isAuthenticated: true);
    } catch (e) {
      _error = e is ApiException
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _authLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _deviceTokenController.unregisterBeforeLogout();
    try {
      if ((_apiClient.authToken ?? '').trim().isNotEmpty) {
        await _authRepository.logout();
      }
    } catch (_) {
      // Logout must remain resilient even if server-side revoke fails.
    }
    _user = null;
    _error = null;
    _sessionExpired = false;
    _apiClient.setAuthToken(null);
    await _tokenStore.clear();
    notifyListeners();
  }

  Future<void> updatePushDeviceToken(String? token) async {
    await _deviceTokenController.setPushToken(
      token,
      isAuthenticated: isAuthenticated,
    );
  }

  Future<void> syncPushDeviceRegistration() async {
    await _deviceTokenController.syncAuthState(
      isAuthenticated: isAuthenticated,
    );
  }
}
