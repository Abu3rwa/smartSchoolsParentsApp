import '../../../core/network/api_client.dart';
import '../domain/parent_message.dart';

class ParentMessagesRepository {
  ParentMessagesRepository(this._apiClient);

  final ApiClient _apiClient;

  Uri? buildRealtimeUri() {
    final token = (_apiClient.authToken ?? '').trim();
    if (token.isEmpty) return null;
    return _apiClient.buildWebSocketUri(
      '/ws',
      query: {'client': 'parent'},
    );
  }

  Map<String, dynamic>? buildRealtimeHeaders() {
    final token = (_apiClient.authToken ?? '').trim();
    if (token.isEmpty) return null;
    return <String, dynamic>{'Authorization': 'Bearer $token'};
  }

  Future<ParentMessageThreadsPageResult> getThreads({
    int page = 1,
    int limit = 20,
  }) async {
    final result = await _apiClient.getJson(
      '/api/parent/messages/threads',
      query: {
        'page': '$page',
        'limit': '$limit',
      },
    );
    return ParentMessageThreadsPageResult.fromJson(
      result['data'],
      requestedPage: page,
      limit: limit,
    );
  }

  Future<ParentMessageThreadDetail> getThread(String threadId) async {
    final result = await _apiClient.getJson('/api/parent/messages/threads/$threadId');
    final data = result['data'];
    if (data is Map<String, dynamic>) {
      return ParentMessageThreadDetail.fromJson(data);
    }
    return ParentMessageThreadDetail.empty(threadId);
  }

  Future<void> markThreadRead(String threadId) async {
    await _apiClient.patchJson(
      '/api/parent/messages/threads/$threadId/read',
      body: const <String, dynamic>{},
    );
  }

  Future<ParentThreadMessage?> sendReply({
    required String threadId,
    required String body,
  }) async {
    final result = await _apiClient.postJson(
      '/api/parent/messages/threads/$threadId/replies',
      body: {'body': body},
    );
    final data = result['data'];
    if (data is! Map<String, dynamic>) return null;
    final messageData = data['message'];
    final messageJson = messageData is Map<String, dynamic> ? messageData : data;
    return ParentThreadMessage.fromJson(messageJson);
  }

  Future<List<ParentMessageTeacherOption>> getTeacherOptions({
    String search = '',
    int limit = 50,
  }) async {
    final query = <String, String>{'limit': '$limit'};
    final normalizedSearch = search.trim();
    if (normalizedSearch.isNotEmpty) {
      query['search'] = normalizedSearch;
    }
    final result = await _apiClient.getJson(
      '/api/parent/messages/teachers',
      query: query,
    );
    final data = result['data'];
    final teachersRaw = data is Map<String, dynamic>
        ? (data['teachers'] as List<dynamic>? ?? const <dynamic>[])
        : const <dynamic>[];
    return teachersRaw
        .whereType<Map<String, dynamic>>()
        .map(ParentMessageTeacherOption.fromJson)
        .toList(growable: false);
  }

  Future<ParentThreadCreateResult> createThreadToTeacher({
    required String teacherUserId,
    required String body,
    String? subject,
  }) async {
    final payload = <String, dynamic>{
      'teacherUserId': teacherUserId,
      'body': body.trim(),
    };
    final normalizedSubject = (subject ?? '').trim();
    if (normalizedSubject.isNotEmpty) {
      payload['subject'] = normalizedSubject;
    }

    final result = await _apiClient.postJson(
      '/api/parent/messages/threads',
      body: payload,
    );
    final data = result['data'];
    if (data is Map<String, dynamic>) {
      return ParentThreadCreateResult.fromJson(data);
    }
    return const ParentThreadCreateResult(
      threadId: '',
      messageId: '',
      isNewThread: false,
    );
  }
}
