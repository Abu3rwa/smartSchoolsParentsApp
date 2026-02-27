import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';

class ParentDeviceRegistrationRepository {
  ParentDeviceRegistrationRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<void> registerDeviceToken(String token) async {
    final normalized = token.trim();
    if (normalized.isEmpty) return;
    await _apiClient.postJson(
      '/api/devices/register',
      body: <String, dynamic>{
        'deviceToken': normalized,
        'platform': _platform,
      },
    );
  }

  Future<void> unregisterDeviceToken(String token) async {
    final normalized = token.trim();
    if (normalized.isEmpty) return;
    await _apiClient.postJson(
      '/api/devices/unregister',
      body: <String, dynamic>{'deviceToken': normalized},
    );
  }

  String get _platform {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.android:
        return 'android';
      default:
        return 'web';
    }
  }
}
