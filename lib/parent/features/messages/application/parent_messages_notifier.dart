import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/parent_messages_repository.dart';
import '../data/parent_messages_realtime_service.dart';
import '../domain/parent_message.dart';

class ParentMessagesNotifier extends ChangeNotifier {
  ParentMessagesNotifier({
    required ParentMessagesRepository repository,
    required ParentMessagesRealtimeService realtimeService,
  }) : _repository = repository,
       _realtimeService = realtimeService {
    _bindRealtimeEvents();
  }

  ParentMessagesRepository _repository;
  ParentMessagesRealtimeService _realtimeService;
  StreamSubscription<ParentMessageRealtimeEvent>? _realtimeSubscription;
  bool _authEnabled = false;
  bool _realtimeSyncInProgress = false;
  Timer? _fallbackRefreshTimer;
  Timer? _realtimeRefreshDebounceTimer;

  List<ParentMessageThreadSummary> _threads = const [];
  bool _loading = false;
  bool _loadingMore = false;
  bool _hasLoaded = false;
  bool _hasMore = true;
  int _page = 1;
  String? _error;

  final Map<String, ParentMessageThreadDetail> _threadDetails = <String, ParentMessageThreadDetail>{};
  final Set<String> _threadLoading = <String>{};
  final Set<String> _sendingReplies = <String>{};
  final Map<String, String> _threadErrors = <String, String>{};

  List<ParentMessageThreadSummary> get threads => _threads;
  bool get isLoading => _loading;
  bool get isLoadingMore => _loadingMore;
  bool get hasLoaded => _hasLoaded;
  bool get hasMore => _hasMore;
  String? get error => _error;
  int get unreadCount => _threads.fold(0, (sum, thread) => sum + thread.unreadCount);
  bool get isRealtimeConnected => _realtimeService.isConnected;

  void updateRepository(ParentMessagesRepository repository) {
    _repository = repository;
    _autoEnableAuthFromToken();
    unawaited(_ensureRealtimeConnection());
  }

  void updateRealtimeService(ParentMessagesRealtimeService realtimeService) {
    if (identical(_realtimeService, realtimeService)) return;
    _realtimeSubscription?.cancel();
    _realtimeService = realtimeService;
    _bindRealtimeEvents();
    unawaited(_ensureRealtimeConnection());
  }

  Future<void> syncAuthState({required bool isAuthenticated}) async {
    _authEnabled = isAuthenticated;
    _ensureFallbackRefreshLoop();
    if (!_authEnabled) {
      await _realtimeService.disconnect();
      return;
    }
    await _ensureRealtimeConnection();
  }

  ParentMessageThreadDetail? threadById(String threadId) => _threadDetails[threadId];
  bool isThreadLoading(String threadId) => _threadLoading.contains(threadId);
  bool isSendingReply(String threadId) => _sendingReplies.contains(threadId);
  String? threadErrorFor(String threadId) => _threadErrors[threadId];

  Future<void> load({bool force = false}) async {
    _autoEnableAuthFromToken();
    unawaited(_ensureRealtimeConnection());
    if (_loading && !force) return;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _page = 1;
      final result = await _repository.getThreads(page: _page, limit: 20);
      _threads = result.threads;
      _hasMore = result.hasMore;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _loading = false;
      _hasLoaded = true;
      notifyListeners();
    }
  }

  Future<void> refresh() => load(force: true);

  Future<void> loadMore() async {
    if (_loadingMore || _loading || !_hasMore) return;
    _loadingMore = true;
    _error = null;
    notifyListeners();

    try {
      final nextPage = _page + 1;
      final result = await _repository.getThreads(page: nextPage, limit: 20);
      _threads = [..._threads, ...result.threads];
      _page = nextPage;
      _hasMore = result.hasMore;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  Future<ParentMessageThreadDetail?> loadThread(String threadId, {bool force = false}) async {
    _autoEnableAuthFromToken();
    unawaited(_ensureRealtimeConnection());
    final cached = _threadDetails[threadId];
    if (cached != null && !force) return cached;
    if (_threadLoading.contains(threadId) && !force) return cached;

    _threadLoading.add(threadId);
    _threadErrors.remove(threadId);
    notifyListeners();
    try {
      final detail = await _repository.getThread(threadId);
      _threadDetails[threadId] = detail;
      _upsertThreadFromDetail(detail);
      return detail;
    } catch (e) {
      _threadErrors[threadId] = e.toString().replaceFirst('Exception: ', '');
      return cached;
    } finally {
      _threadLoading.remove(threadId);
      notifyListeners();
    }
  }

  Future<void> markThreadRead(String threadId) async {
    final index = _threads.indexWhere((thread) => thread.id == threadId);
    final detail = _threadDetails[threadId];
    final hasUnreadInList = index >= 0 && _threads[index].unreadCount > 0;
    final hasUnreadInDetail = (detail?.unreadCount ?? 0) > 0;
    if (!hasUnreadInList && !hasUnreadInDetail) return;

    await _repository.markThreadRead(threadId);
    if (index >= 0) {
      _threads = _threads
          .asMap()
          .entries
          .map(
            (entry) => entry.key == index
                ? entry.value.copyWith(
                    unreadCount: 0,
                    isRead: true,
                  )
                : entry.value,
          )
          .toList(growable: false);
    }

    if (detail != null) {
      _threadDetails[threadId] = detail.copyWith(unreadCount: 0);
    }
    notifyListeners();
  }

  Future<void> sendReply({
    required String threadId,
    required String body,
  }) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return;
    if (_sendingReplies.contains(threadId)) return;
    _autoEnableAuthFromToken();
    unawaited(_ensureRealtimeConnection());

    _sendingReplies.add(threadId);
    _threadErrors.remove(threadId);
    notifyListeners();
    try {
      final reply = await _repository.sendReply(threadId: threadId, body: trimmed);
      if (reply != null) {
        final detail = _threadDetails[threadId];
        if (detail != null) {
          _threadDetails[threadId] = detail.copyWith(
            messages: [...detail.messages, reply],
          );
        }
        _upsertThreadSummaryAfterReply(
          threadId: threadId,
          preview: reply.body,
          at: reply.createdAt ?? DateTime.now(),
        );
      } else {
        await loadThread(threadId, force: true);
      }
      await markThreadRead(threadId);
    } catch (e) {
      _threadErrors[threadId] = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      _sendingReplies.remove(threadId);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _realtimeSubscription?.cancel();
    _fallbackRefreshTimer?.cancel();
    _realtimeRefreshDebounceTimer?.cancel();
    unawaited(_realtimeService.disconnect());
    super.dispose();
  }

  void _bindRealtimeEvents() {
    _realtimeSubscription = _realtimeService.events.listen((event) {
      unawaited(_handleRealtimeEvent(event));
    });
  }

  Future<void> _ensureRealtimeConnection() async {
    _autoEnableAuthFromToken();
    if (!_authEnabled) return;
    final uri = _repository.buildRealtimeUri();
    final headers = _repository.buildRealtimeHeaders();
    if (uri == null || headers == null) return;
    await _realtimeService.connect(uri, headers: headers);
  }

  Future<void> _handleRealtimeEvent(ParentMessageRealtimeEvent event) async {
    if (!_authEnabled) return;

    final threadId = event.threadId.trim();
    if (threadId.isNotEmpty) {
      _applyRealtimeEventToThreadList(event);
      if (_threadDetails.containsKey(threadId)) {
        unawaited(loadThread(threadId, force: true));
      }
      notifyListeners();
    }
    _scheduleRealtimeRefresh(threadId: threadId);
  }

  Future<List<ParentMessageTeacherOption>> getTeacherOptions({
    String search = '',
    int limit = 50,
  }) {
    return _repository.getTeacherOptions(search: search, limit: limit);
  }

  Future<String> startThreadWithTeacher({
    required String teacherUserId,
    required String body,
    String? subject,
  }) async {
    final result = await _repository.createThreadToTeacher(
      teacherUserId: teacherUserId,
      body: body.trim(),
      subject: subject?.trim(),
    );
    if (result.threadId.trim().isEmpty) {
      throw Exception('Could not start conversation. Please try again.');
    }
    await loadThread(result.threadId, force: true);
    await markThreadRead(result.threadId);
    await refresh();
    return result.threadId;
  }

  void _upsertThreadFromDetail(ParentMessageThreadDetail detail) {
    final preview = detail.messages.isEmpty ? '' : detail.messages.last.body;
    final at = detail.messages.isEmpty ? null : detail.messages.last.createdAt;
    final index = _threads.indexWhere((thread) => thread.id == detail.threadId);
    if (index < 0) {
      _threads = [
        ParentMessageThreadSummary(
          id: detail.threadId,
          subject: detail.subject,
          preview: preview,
          participantsLabel: detail.participantsLabel,
          lastMessageAt: at,
          unreadCount: detail.unreadCount,
          isRead: detail.unreadCount <= 0,
        ),
        ..._threads,
      ];
      return;
    }
    _upsertThreadSummaryAfterReply(
      threadId: detail.threadId,
      preview: preview,
      at: at,
      subject: detail.subject,
      unreadCount: detail.unreadCount,
    );
  }

  void _upsertThreadSummaryAfterReply({
    required String threadId,
    required String preview,
    required DateTime? at,
    String? subject,
    int? unreadCount,
  }) {
    final index = _threads.indexWhere((thread) => thread.id == threadId);
    if (index < 0) return;
    final nextThread = _threads[index].copyWith(
      subject: subject,
      preview: preview,
      lastMessageAt: at,
      unreadCount: unreadCount ?? 0,
      isRead: (unreadCount ?? 0) <= 0,
    );
    final reordered = [..._threads]..removeAt(index);
    _threads = [nextThread, ...reordered];
  }

  void _autoEnableAuthFromToken() {
    if (_authEnabled) return;
    final headers = _repository.buildRealtimeHeaders();
    if (headers == null) return;
    _authEnabled = true;
    _ensureFallbackRefreshLoop();
  }

  void _ensureFallbackRefreshLoop() {
    _fallbackRefreshTimer?.cancel();
    _fallbackRefreshTimer = null;

    if (!_authEnabled) return;
    _fallbackRefreshTimer = Timer.periodic(const Duration(seconds: 12), (_) async {
      if (!_authEnabled) return;
      if (_loading || _loadingMore || _realtimeSyncInProgress) return;
      if (_realtimeService.isConnected) return;

      if (_hasLoaded) {
        await refresh();
      } else {
        await load();
      }
    });
  }

  void _applyRealtimeEventToThreadList(ParentMessageRealtimeEvent event) {
    final threadId = event.threadId.trim();
    if (threadId.isEmpty) return;

    final index = _threads.indexWhere((thread) => thread.id == threadId);
    if (index < 0) return;

    final current = _threads[index];
    final unreadCount = event.unreadCountForCurrentUser ?? current.unreadCount;
    final next = current.copyWith(
      preview: event.preview.trim().isNotEmpty ? event.preview : current.preview,
      lastMessageAt: event.occurredAt ?? DateTime.now(),
      unreadCount: unreadCount,
      isRead: unreadCount <= 0,
    );

    final reordered = [..._threads]..removeAt(index);
    _threads = [next, ...reordered];
  }

  void _scheduleRealtimeRefresh({required String threadId}) {
    _realtimeRefreshDebounceTimer?.cancel();
    _realtimeRefreshDebounceTimer = Timer(const Duration(milliseconds: 700), () async {
      if (!_authEnabled) return;
      if (_realtimeSyncInProgress) {
        _scheduleRealtimeRefresh(threadId: threadId);
        return;
      }
      await _performRealtimeSync(threadId: threadId);
    });
  }

  Future<void> _performRealtimeSync({required String threadId}) async {
    _realtimeSyncInProgress = true;
    try {
      await refresh();
      if (threadId.isNotEmpty && _threadDetails.containsKey(threadId)) {
        await loadThread(threadId, force: true);
      }
    } finally {
      _realtimeSyncInProgress = false;
    }
  }
}
