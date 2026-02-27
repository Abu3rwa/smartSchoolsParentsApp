import '../../../core/network/api_client.dart';

class ParentSettings {
  const ParentSettings({
    required this.language,
    required this.push,
    required this.email,
    required this.attendance,
    required this.grades,
    required this.homework,
    required this.reports,
  });

  final String language;
  final bool push;
  final bool email;
  final bool attendance;
  final bool grades;
  final bool homework;
  final bool reports;

  factory ParentSettings.fromJson(Map<String, dynamic> json) {
    final notifications =
        json['notifications'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return ParentSettings(
      language: (json['language'] ?? 'en').toString(),
      push: notifications['push'] == true,
      email: notifications['email'] == true,
      attendance: notifications['attendance'] == true,
      grades: notifications['grades'] == true,
      homework: notifications['homework'] == true,
      reports: notifications['reports'] == true,
    );
  }

  ParentSettings copyWith({
    String? language,
    bool? push,
    bool? email,
    bool? attendance,
    bool? grades,
    bool? homework,
    bool? reports,
  }) {
    return ParentSettings(
      language: language ?? this.language,
      push: push ?? this.push,
      email: email ?? this.email,
      attendance: attendance ?? this.attendance,
      grades: grades ?? this.grades,
      homework: homework ?? this.homework,
      reports: reports ?? this.reports,
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'language': language,
      'notifications': {
        'push': push,
        'email': email,
        'attendance': attendance,
        'grades': grades,
        'homework': homework,
        'reports': reports,
      },
    };
  }
}

class ParentSettingsRepository {
  ParentSettingsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<ParentSettings> getSettings() async {
    final result = await _apiClient.getJson('/api/parent/settings');
    final data = result['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return ParentSettings.fromJson(data);
  }

  Future<ParentSettings> updateSettings(ParentSettings settings) async {
    final result = await _apiClient.patchJson(
      '/api/parent/settings',
      body: settings.toPayload(),
    );
    final data = result['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return ParentSettings.fromJson(data);
  }
}
