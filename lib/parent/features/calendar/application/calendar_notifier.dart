import 'package:flutter/foundation.dart';

import '../data/calendar_repository.dart';
import '../domain/calendar_event.dart';

class CalendarNotifier extends ChangeNotifier {
  CalendarNotifier({required CalendarRepository repository}) : _repository = repository;

  CalendarRepository _repository;

  final Map<String, CalendarMonthResult> _monthCache = <String, CalendarMonthResult>{};
  final Map<String, List<CalendarEventItem>> _upcomingCache = <String, List<CalendarEventItem>>{};

  DateTime _currentMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _selectedDate = DateTime.now();
  String _category = 'ALL';
  int _upcomingLimit = 10;
  bool _monthLoading = false;
  bool _upcomingLoading = false;
  bool _preferencesLoading = false;
  bool _hasLoaded = false;
  String? _error;
  CalendarPreferences? _preferences;

  DateTime get currentMonth => _currentMonth;
  DateTime get selectedDate => _selectedDate;
  String get category => _category;
  bool get isMonthLoading => _monthLoading;
  bool get isUpcomingLoading => _upcomingLoading;
  bool get isPreferencesLoading => _preferencesLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  CalendarPreferences? get preferences => _preferences;
  int get upcomingLimit => _upcomingLimit;

  List<CalendarEventItem> get monthEvents {
    final key = _monthKey(_currentMonth, _category);
    return _monthCache[key]?.items ?? const <CalendarEventItem>[];
  }

  List<CalendarEventItem> get upcomingEvents {
    final key = _upcomingKey(_category, _upcomingLimit);
    return _upcomingCache[key] ?? const <CalendarEventItem>[];
  }

  List<CalendarEventItem> get selectedDateEvents {
    final targetDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    final sorted = [...monthEvents]
      ..sort((left, right) => left.startAt.compareTo(right.startAt));
    return sorted.where((event) {
      return _eventIncludesDate(event, targetDate);
    }).toList(growable: false);
  }

  void updateRepository(CalendarRepository repository) {
    _repository = repository;
  }

  Future<void> bootstrap() async {
    await Future.wait<void>([
      loadPreferences(),
      loadMonth(),
      loadUpcoming(),
    ]);
  }

  Future<void> loadPreferences() async {
    if (_preferencesLoading) return;
    _preferencesLoading = true;
    _error = null;
    notifyListeners();
    try {
      _preferences = await _repository.getNotificationPreferences();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _preferencesLoading = false;
      notifyListeners();
    }
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final current = _preferences;
    if (current != null && current.enabled == enabled) return;
    _preferences = (current ?? const CalendarPreferences(
      enabled: true,
      categoriesEnabled: <String>['EVENT', 'HOLIDAY', 'MEETING', 'EXAM'],
      mutedEventIds: <String>[],
    )).copyWith(enabled: enabled);
    notifyListeners();
    try {
      _preferences = await _repository.updateNotificationPreferences(enabled: enabled);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _preferences = current;
    } finally {
      notifyListeners();
    }
  }

  Future<void> toggleEventNotification(String eventId) async {
    final current = _preferences;
    if (current == null) {
      await loadPreferences();
    }
    final resolved = _preferences;
    if (resolved == null) return;

    final isEnabled = resolved.isEventEnabled(eventId);
    final muted = [...resolved.mutedEventIds];
    if (isEnabled) {
      muted.add(eventId);
    } else {
      muted.removeWhere((id) => id == eventId);
    }
    _preferences = resolved.copyWith(mutedEventIds: muted);
    notifyListeners();

    try {
      _preferences = await _repository.updateNotificationPreferences(
        eventId: eventId,
        eventEnabled: !isEnabled,
      );
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _preferences = resolved;
    } finally {
      notifyListeners();
    }
  }

  Future<void> loadMonth({bool force = false}) async {
    final key = _monthKey(_currentMonth, _category);
    if (_monthLoading) return;
    if (!force && _monthCache.containsKey(key)) {
      _hasLoaded = true;
      notifyListeners();
      return;
    }

    _monthLoading = true;
    _error = null;
    notifyListeners();
    try {
      final range = _monthRange(_currentMonth);
      final result = await _repository.getEvents(
        from: range.start,
        to: range.end,
        category: _category == 'ALL' ? null : _category,
        page: 1,
        limit: 100,
      );
      _monthCache[key] = result;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _hasLoaded = true;
      _monthLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUpcoming({bool force = false}) async {
    final key = _upcomingKey(_category, _upcomingLimit);
    if (_upcomingLoading) return;
    if (!force && _upcomingCache.containsKey(key)) {
      notifyListeners();
      return;
    }
    _upcomingLoading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _repository.getUpcoming(
        category: _category == 'ALL' ? null : _category,
        limit: _upcomingLimit,
      );
      _upcomingCache[key] = result;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _upcomingLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreUpcoming() async {
    _upcomingLimit += 10;
    await loadUpcoming(force: true);
  }

  Future<void> refresh() async {
    await Future.wait<void>([
      loadMonth(force: true),
      loadUpcoming(force: true),
      loadPreferences(),
    ]);
  }

  Future<void> setCategory(String value) async {
    final normalized = value.trim().toUpperCase();
    if (_category == normalized) return;
    _category = normalized.isEmpty ? 'ALL' : normalized;
    _upcomingLimit = 10;
    await Future.wait<void>([
      loadMonth(),
      loadUpcoming(),
    ]);
  }

  Future<void> setMonth(DateTime month) async {
    final normalized = DateTime(month.year, month.month, 1);
    if (_currentMonth.year == normalized.year && _currentMonth.month == normalized.month) return;
    _currentMonth = normalized;
    if (_selectedDate.year != normalized.year || _selectedDate.month != normalized.month) {
      _selectedDate = normalized;
    }
    await loadMonth();
  }

  Future<void> previousMonth() async {
    await setMonth(DateTime(_currentMonth.year, _currentMonth.month - 1, 1));
  }

  Future<void> nextMonth() async {
    await setMonth(DateTime(_currentMonth.year, _currentMonth.month + 1, 1));
  }

  void selectDate(DateTime date) {
    _selectedDate = DateTime(date.year, date.month, date.day);
    notifyListeners();
  }

  int eventCountForDay(DateTime day) {
    final targetDate = DateTime(day.year, day.month, day.day);
    return monthEvents.where((event) {
      return _eventIncludesDate(event, targetDate);
    }).length;
  }

  String _monthKey(DateTime month, String category) {
    final monthText = month.month.toString().padLeft(2, '0');
    return '${month.year}-$monthText:${category.trim().toUpperCase()}';
  }

  String _upcomingKey(String category, int limit) => '${category.trim().toUpperCase()}:$limit';

  _MonthRange _monthRange(DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0, 23, 59, 59, 999);
    return _MonthRange(start: start, end: end);
  }
}

bool _eventIncludesDate(CalendarEventItem event, DateTime targetDate) {
  final startDate = DateTime(event.startAt.year, event.startAt.month, event.startAt.day);
  final endDate = DateTime(event.endAt.year, event.endAt.month, event.endAt.day);
  return !targetDate.isBefore(startDate) && !targetDate.isAfter(endDate);
}

class _MonthRange {
  const _MonthRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}
