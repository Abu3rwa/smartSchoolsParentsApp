import 'package:flutter/foundation.dart';

import '../data/parent_dashboard_repository.dart';

class ParentDashboardNotifier extends ChangeNotifier {
  ParentDashboardNotifier({required ParentDashboardRepository repository}) : _repository = repository;

  ParentDashboardRepository _repository;

  ParentDashboardSummary? _summary;
  bool _loading = false;
  String? _error;
  String? _selectedChildId;
  DateTime? _lastUpdatedAt;

  ParentDashboardSummary? get summary => _summary;
  bool get isLoading => _loading;
  String? get error => _error;
  DateTime? get lastUpdatedAt => _lastUpdatedAt;

  List<ParentDashboardChild> get children => _summary?.children ?? const [];

  ParentDashboardChild? get selectedChild {
    final items = children;
    if (items.isEmpty) return null;
    if (_selectedChildId == null || _selectedChildId!.isEmpty) return items.first;
    return items.firstWhere(
      (child) => child.id == _selectedChildId,
      orElse: () => items.first,
    );
  }

  String? get selectedChildId => selectedChild?.id;

  void updateRepository(ParentDashboardRepository repository) {
    _repository = repository;
  }

  Future<void> load({bool force = false}) async {
    if (_loading && !force) return;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final next = await _repository.getDashboard();
      _summary = next;
      if (_selectedChildId == null || !next.children.any((child) => child.id == _selectedChildId)) {
        _selectedChildId = next.children.isEmpty ? null : next.children.first.id;
      }
      _lastUpdatedAt = DateTime.now();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void selectChild(String childId) {
    if (_selectedChildId == childId) return;
    _selectedChildId = childId;
    notifyListeners();
  }
}

