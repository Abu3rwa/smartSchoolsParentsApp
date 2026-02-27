import '../../../core/network/api_client.dart';
import '../domain/calendar_event.dart';

class CalendarRepository {
  CalendarRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<CalendarMonthResult> getEvents({
    required DateTime from,
    required DateTime to,
    String? category,
    int page = 1,
    int limit = 100,
  }) async {
    final query = <String, String>{
      'from': from.toUtc().toIso8601String(),
      'to': to.toUtc().toIso8601String(),
      'page': '$page',
      'limit': '$limit',
    };
    if ((category ?? '').trim().isNotEmpty && category != 'ALL') {
      query['category'] = category!.trim().toUpperCase();
    }
    final result = await _apiClient.getJson('/api/calendar/events', query: query);
    final data = result['data'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    return CalendarMonthResult.fromJson(data);
  }

  Future<List<CalendarEventItem>> getUpcoming({
    String? category,
    DateTime? from,
    int limit = 10,
  }) async {
    final query = <String, String>{
      'limit': '$limit',
    };
    if (from != null) {
      query['from'] = from.toUtc().toIso8601String();
    }
    if ((category ?? '').trim().isNotEmpty && category != 'ALL') {
      query['category'] = category!.trim().toUpperCase();
    }
    final result = await _apiClient.getJson('/api/calendar/upcoming', query: query);
    final data = result['data'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final itemsRaw = data['items'] as List<dynamic>? ?? const <dynamic>[];
    return itemsRaw
        .whereType<Map<String, dynamic>>()
        .map(CalendarEventItem.fromJson)
        .toList(growable: false);
  }

  Future<CalendarPreferences> getNotificationPreferences() async {
    final result = await _apiClient.getJson('/api/calendar/notifications/preferences');
    final data = result['data'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final preferences = data['preferences'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    return CalendarPreferences.fromJson(preferences);
  }

  Future<CalendarPreferences> updateNotificationPreferences({
    bool? enabled,
    List<String>? categoriesEnabled,
    List<String>? mutedEventIds,
    String? eventId,
    bool? eventEnabled,
  }) async {
    final payload = <String, dynamic>{};
    if (enabled != null) payload['enabled'] = enabled;
    if (categoriesEnabled != null) payload['categoriesEnabled'] = categoriesEnabled;
    if (mutedEventIds != null) payload['mutedEventIds'] = mutedEventIds;
    if ((eventId ?? '').trim().isNotEmpty) payload['eventId'] = eventId!.trim();
    if (eventEnabled != null) payload['eventEnabled'] = eventEnabled;

    final result = await _apiClient.putJson(
      '/api/calendar/notifications/preferences',
      body: payload,
    );
    final data = result['data'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final preferences = data['preferences'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    return CalendarPreferences.fromJson(preferences);
  }
}
