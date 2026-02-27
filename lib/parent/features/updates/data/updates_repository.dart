import '../../../core/network/api_client.dart';
import '../domain/parent_update.dart';

class UpdatesRepository {
  UpdatesRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<ParentUpdatesPageResult> getUpdates({
    int page = 1,
    int limit = 20,
    String? childId,
    String? type,
    bool unreadOnly = false,
  }) async {
    final query = <String, String>{
      'page': '$page',
      'limit': '$limit',
    };
    if (childId != null && childId.isNotEmpty) {
      query['childId'] = childId;
    }
    if (type != null && type.isNotEmpty) {
      query['type'] = type;
    }
    if (unreadOnly) {
      query['unreadOnly'] = 'true';
    }

    final result = await _apiClient.getJson('/api/parent/updates', query: query);
    final data = result['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return ParentUpdatesPageResult.fromJson(data);
  }

  Future<ParentUpdate> getUpdateById(String id) async {
    final result = await _apiClient.getJson('/api/parent/updates/$id');
    final data = result['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final updateJson = data['update'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return ParentUpdate.fromJson(updateJson);
  }

  Future<void> markAsRead(String id) async {
    await _apiClient.patchJson('/api/notifications/$id/read');
  }

  Future<int> markAllAsRead() async {
    final result = await _apiClient.patchJson(
      '/api/parent/updates/read-all',
      body: const <String, dynamic>{},
    );
    final data = result['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final updated = data['updated'];
    if (updated is num) return updated.toInt();
    return 0;
  }
}
