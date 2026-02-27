import 'package:flutter/foundation.dart';

import '../data/updates_repository.dart';
import '../domain/parent_update.dart';

class UpdatesNotifier extends ChangeNotifier {
  UpdatesNotifier({required UpdatesRepository repository}) : _repository = repository;

  UpdatesRepository _repository;

  List<ParentUpdate> _updates = const [];
  bool _loading = false;
  bool _loadingMore = false;
  bool _hasLoaded = false;
  bool _hasMore = true;
  int _page = 1;
  int _unreadCount = 0;
  String? _error;
  String? _selectedChildId;
  String? _selectedType;
  bool _unreadOnly = false;

  List<ParentUpdate> get updates => _updates;
  bool get isLoading => _loading;
  bool get isLoadingMore => _loadingMore;
  bool get hasLoaded => _hasLoaded;
  bool get hasMore => _hasMore;
  int get unreadCount => _unreadCount;
  String? get error => _error;
  String? get selectedChildId => _selectedChildId;
  String? get selectedType => _selectedType;
  bool get unreadOnly => _unreadOnly;

  void updateRepository(UpdatesRepository repository) {
    _repository = repository;
  }

  Future<void> load({bool force = false}) async {
    if (_loading && !force) return;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _page = 1;
      final result = await _repository.getUpdates(
        page: _page,
        limit: 20,
        childId: _selectedChildId,
        type: _selectedType,
        unreadOnly: _unreadOnly,
      );
      _updates = result.updates;
      _unreadCount = result.unreadCount;
      _hasMore = result.pagination.page < result.pagination.totalPages;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _hasLoaded = true;
      _loading = false;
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
      final result = await _repository.getUpdates(
        page: nextPage,
        limit: 20,
        childId: _selectedChildId,
        type: _selectedType,
        unreadOnly: _unreadOnly,
      );
      _updates = [..._updates, ...result.updates];
      _page = nextPage;
      _hasMore = result.pagination.page < result.pagination.totalPages;
      _unreadCount = result.unreadCount;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _hasLoaded = true;
      _loadingMore = false;
      notifyListeners();
    }
  }

  Future<void> setChildFilter(String? childId) async {
    final next = (childId == null || childId.isEmpty) ? null : childId;
    if (_selectedChildId == next) return;
    _selectedChildId = next;
    await load(force: true);
  }

  Future<void> setTypeFilter(String? type) async {
    final next = (type == null || type.isEmpty) ? null : type;
    if (_selectedType == next) return;
    _selectedType = next;
    await load(force: true);
  }

  Future<void> setUnreadOnly(bool value) async {
    if (_unreadOnly == value) return;
    _unreadOnly = value;
    await load(force: true);
  }

  Future<ParentUpdate?> loadUpdateById(String id) async {
    try {
      return await _repository.getUpdateById(id);
    } catch (_) {
      return null;
    }
  }

  Future<bool> markAsRead(String id) async {
    final index = _updates.indexWhere((item) => item.id == id);
    if (index >= 0 && _updates[index].isRead) return false;

    await _repository.markAsRead(id);
    if (index >= 0) {
      _updates = _updates
          .asMap()
          .entries
          .map((entry) => entry.key == index ? entry.value.copyWith(isRead: true) : entry.value)
          .toList(growable: false);
    }
    if (_unreadCount > 0) {
      _unreadCount -= 1;
    }
    notifyListeners();
    return true;
  }

  Future<int> markAllAsRead() async {
    if (_unreadCount <= 0) return 0;
    final previousUpdates = _updates;
    final previousUnreadCount = _unreadCount;

    _updates = _updates
        .map((item) => item.isRead ? item : item.copyWith(isRead: true))
        .toList(growable: false);
    _unreadCount = 0;
    notifyListeners();

    try {
      final updated = await _repository.markAllAsRead();
      return updated;
    } catch (_) {
      _updates = previousUpdates;
      _unreadCount = previousUnreadCount;
      notifyListeners();
      rethrow;
    }
  }

  void upsertUpdate(ParentUpdate update) {
    final index = _updates.indexWhere((item) => item.id == update.id);
    if (index < 0) return;
    _updates = _updates
        .asMap()
        .entries
        .map((entry) => entry.key == index ? update : entry.value)
        .toList(growable: false);
    notifyListeners();
  }
}
