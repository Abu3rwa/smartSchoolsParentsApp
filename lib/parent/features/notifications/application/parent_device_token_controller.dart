import 'package:flutter/foundation.dart';
import '../data/parent_device_registration_repository.dart';

class ParentDeviceTokenController {
  static const Duration _forcedRegistrationInterval = Duration(minutes: 5);

  ParentDeviceTokenController({
    required ParentDeviceRegistrationRepository repository,
  }) : _repository = repository;

  ParentDeviceRegistrationRepository _repository;
  String? _pushToken;
  String? _registeredToken;
  DateTime? _lastRegisteredAt;
  bool _syncInProgress = false;

  String? get pushToken => _pushToken;

  void updateRepository(ParentDeviceRegistrationRepository repository) {
    _repository = repository;
  }

  Future<void> setPushToken(
    String? token, {
    required bool isAuthenticated,
  }) async {
    _pushToken = _normalize(token);
    await syncAuthState(isAuthenticated: isAuthenticated);
  }

  Future<void> syncAuthState({required bool isAuthenticated}) async {
    if (_syncInProgress) {
      debugPrint('[PushToken] ⏭ Sync already in progress, skipping.');
      return;
    }
    _syncInProgress = true;
    try {
      if (!isAuthenticated) {
        debugPrint('[PushToken] ⏭ Not authenticated, skipping token sync.');
        return;
      }
      final token = _pushToken;
      if (token == null) {
        debugPrint(
          '[PushToken] ⏭ No push token set, unregistering previous if any.',
        );
        final previousToken = _registeredToken;
        if (previousToken != null) {
          await _repository.unregisterDeviceToken(previousToken);
        }
        _registeredToken = null;
        _lastRegisteredAt = null;
        return;
      }
      final now = DateTime.now();
      final recentlyRegistered =
          _lastRegisteredAt != null &&
          now.difference(_lastRegisteredAt!) < _forcedRegistrationInterval;
      if (_registeredToken == token && recentlyRegistered) {
        debugPrint(
          '[PushToken] ⏭ Token unchanged and recently registered — SKIPPING server call.',
        );
        return;
      }
      final previousToken = _registeredToken;
      if (previousToken != null && previousToken != token) {
        debugPrint(
          '[PushToken] 🔄 Token changed, unregistering old token first.',
        );
        await _repository.unregisterDeviceToken(previousToken);
      }
      debugPrint('[PushToken] 📡 Calling POST /api/devices/register ...');
      await _repository.registerDeviceToken(token);
      _registeredToken = token;
      _lastRegisteredAt = now;
      debugPrint('[PushToken] ✅ POST /api/devices/register succeeded.');
    } catch (e) {
      debugPrint('[PushToken] ❌ Device token sync failed: $e');
      // Keep token lifecycle best-effort and avoid blocking auth flows.
    } finally {
      _syncInProgress = false;
    }
  }

  Future<void> unregisterBeforeLogout() async {
    final token = _registeredToken ?? _pushToken;
    if (token == null) {
      _registeredToken = null;
      return;
    }
    try {
      await _repository.unregisterDeviceToken(token);
    } catch (_) {
      // Keep logout path resilient even if unregister fails.
    } finally {
      _registeredToken = null;
      _lastRegisteredAt = null;
    }
  }

  void clearRegisteredState() {
    _registeredToken = null;
    _lastRegisteredAt = null;
  }

  String? _normalize(String? value) {
    final next = (value ?? '').trim();
    if (next.isEmpty) return null;
    return next;
  }
}
