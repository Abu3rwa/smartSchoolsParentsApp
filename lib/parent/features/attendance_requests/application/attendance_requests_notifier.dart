import 'package:flutter/foundation.dart';

import '../data/attendance_requests_repository.dart';

/// Manages the state for the attendance requests list screen.
///
/// Consumed via [ChangeNotifierProvider] — widgets call [load] and [createRequest]
/// and rebuild only when [notifyListeners] fires.
class AttendanceRequestsNotifier extends ChangeNotifier {
  AttendanceRequestsNotifier({required AttendanceRequestsRepository repository})
    : _repository = repository;

  AttendanceRequestsRepository _repository;

  // ── State ──────────────────────────────────────────────────────────────────

  List<AttendanceRequestItem> _items = const [];
  bool _loading = false;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  String? _error;

  // Request types (for the "New Request" form dropdown)
  List<AttendanceRequestTypeItem> _requestTypes = const [];
  bool _isLoadingTypes = false;
  String? _typesError;

  // Eligible students (for the "New Request" form dropdown)
  List<EligibleStudentItem> _eligibleStudents = const [];
  bool _isLoadingStudents = false;
  String? _studentsError;

  List<AttendanceRequestItem> get items => _items;
  bool get isLoading => _loading;
  bool get isLoadingMore => _loadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;

  List<AttendanceRequestTypeItem> get requestTypes => _requestTypes;
  bool get isLoadingTypes => _isLoadingTypes;
  String? get typesError => _typesError;

  List<EligibleStudentItem> get eligibleStudents => _eligibleStudents;
  bool get isLoadingStudents => _isLoadingStudents;
  String? get studentsError => _studentsError;

  void updateRepository(AttendanceRequestsRepository repository) {
    _repository = repository;
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  /// Fetches the parent's attendance requests from the API.
  Future<void> load({bool force = false}) async {
    if (_loading && !force) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _page = 1;
      final result = await _repository.getMyRequests(page: _page, limit: 20);
      _items = result;
      _hasMore = result.length >= 20;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_loadingMore || _loading || !_hasMore) return;
    _loadingMore = true;
    _error = null;
    notifyListeners();
    try {
      final nextPage = _page + 1;
      final result = await _repository.getMyRequests(page: nextPage, limit: 20);
      _items = [..._items, ...result];
      _page = nextPage;
      _hasMore = result.length >= 20;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  /// Loads the available request types for the New Request form.
  Future<void> loadRequestTypes() async {
    if (_isLoadingTypes) return;
    _isLoadingTypes = true;
    _typesError = null;
    notifyListeners();
    try {
      _requestTypes = await _repository.getRequestTypes();
    } catch (e) {
      _typesError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingTypes = false;
      notifyListeners();
    }
  }

  /// Loads the eligible students for the New Request form.
  Future<void> loadEligibleStudents() async {
    if (_isLoadingStudents) return;
    _isLoadingStudents = true;
    _studentsError = null;
    notifyListeners();
    try {
      _eligibleStudents = await _repository.getEligibleStudents();
    } catch (e) {
      _studentsError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingStudents = false;
      notifyListeners();
    }
  }

  /// Submits a new attendance request and refreshes the list on success.
  Future<void> createRequest({
    required String requestTypeId,
    required bool useDateRange,
    required DateTime requestDate,
    DateTime? startDate,
    DateTime? endDate,
    String? fromTime,
    String? toTime,
    String? studentId,
    String notes = '',
  }) async {
    await _repository.createRequest(
      requestTypeId: requestTypeId,
      useDateRange: useDateRange,
      requestDate: requestDate,
      startDate: startDate,
      endDate: endDate,
      fromTime: fromTime,
      toTime: toTime,
      studentId: studentId,
      notes: notes,
    );
    // Refresh list after successful submission.
    await load(force: true);
  }

  Future<void> cancelRequest({
    required String requestId,
    String reason = '',
  }) async {
    await _repository.cancelRequest(id: requestId, reason: reason);
    _items = _items
        .map(
          (item) => item.id == requestId
              ? item.copyWith(status: 'cancelled', reviewNote: reason)
              : item,
        )
        .toList(growable: false);
    notifyListeners();
  }
}
