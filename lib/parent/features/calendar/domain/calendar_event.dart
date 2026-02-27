class CalendarEventItem {
  const CalendarEventItem({
    required this.id,
    required this.instanceId,
    required this.title,
    required this.description,
    required this.category,
    required this.startAt,
    required this.endAt,
    required this.allDay,
    required this.location,
    required this.status,
    required this.recurrence,
  });

  final String id;
  final String instanceId;
  final String title;
  final String description;
  final String category;
  final DateTime startAt;
  final DateTime endAt;
  final bool allDay;
  final String location;
  final String status;
  final CalendarEventRecurrence recurrence;

  bool get isCancelled => status.toUpperCase() == 'CANCELLED';

  factory CalendarEventItem.fromJson(Map<String, dynamic> json) {
    final startAt = DateTime.tryParse((json['startAt'] ?? '').toString()) ?? DateTime.now();
    final endAt = DateTime.tryParse((json['endAt'] ?? '').toString()) ?? startAt;
    final id = (json['id'] ?? json['_id'] ?? '').toString();
    return CalendarEventItem(
      id: id,
      instanceId: (json['instanceId'] ?? '').toString().trim().isNotEmpty
          ? (json['instanceId'] ?? '').toString().trim()
          : id,
      title: (json['title'] ?? '').toString().trim(),
      description: (json['description'] ?? '').toString().trim(),
      category: (json['category'] ?? 'EVENT').toString().toUpperCase(),
      startAt: startAt.toLocal(),
      endAt: endAt.toLocal(),
      allDay: json['allDay'] != false,
      location: (json['location'] ?? '').toString().trim(),
      status: (json['status'] ?? 'ACTIVE').toString().toUpperCase(),
      recurrence: CalendarEventRecurrence.fromJson(
        json['recurrence'] is Map<String, dynamic>
            ? json['recurrence'] as Map<String, dynamic>
            : const <String, dynamic>{},
      ),
    );
  }
}

class CalendarEventRecurrence {
  const CalendarEventRecurrence({
    required this.isRecurring,
    required this.frequency,
    required this.interval,
    required this.weekDays,
    required this.until,
  });

  final bool isRecurring;
  final String? frequency;
  final int interval;
  final List<int> weekDays;
  final DateTime? until;

  factory CalendarEventRecurrence.fromJson(Map<String, dynamic> json) {
    final weekDaysRaw = json['weekDays'] as List<dynamic>? ?? const <dynamic>[];
    return CalendarEventRecurrence(
      isRecurring: json['isRecurring'] == true,
      frequency: (json['frequency'] ?? '').toString().trim().isEmpty
          ? null
          : (json['frequency'] ?? '').toString().trim().toUpperCase(),
      interval: (json['interval'] as num?)?.toInt() ?? 1,
      weekDays: weekDaysRaw
          .map((value) => (value as num?)?.toInt())
          .whereType<int>()
          .where((value) => value >= 0 && value <= 6)
          .toList(growable: false),
      until: DateTime.tryParse((json['until'] ?? '').toString())?.toLocal(),
    );
  }
}

class CalendarPagination {
  const CalendarPagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.hasMore,
  });

  final int page;
  final int limit;
  final int total;
  final bool hasMore;

  factory CalendarPagination.fromJson(Map<String, dynamic> json) {
    return CalendarPagination(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      total: (json['total'] as num?)?.toInt() ?? 0,
      hasMore: json['hasMore'] == true,
    );
  }
}

class CalendarMonthResult {
  const CalendarMonthResult({
    required this.items,
    required this.pagination,
    required this.from,
    required this.to,
  });

  final List<CalendarEventItem> items;
  final CalendarPagination pagination;
  final DateTime? from;
  final DateTime? to;

  factory CalendarMonthResult.fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['items'] as List<dynamic>? ?? const <dynamic>[];
    final paginationJson = json['pagination'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final range = json['range'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    return CalendarMonthResult(
      items: itemsRaw
          .whereType<Map<String, dynamic>>()
          .map(CalendarEventItem.fromJson)
          .toList(growable: false),
      pagination: CalendarPagination.fromJson(paginationJson),
      from: DateTime.tryParse((range['from'] ?? '').toString())?.toLocal(),
      to: DateTime.tryParse((range['to'] ?? '').toString())?.toLocal(),
    );
  }
}

class CalendarPreferences {
  const CalendarPreferences({
    required this.enabled,
    required this.categoriesEnabled,
    required this.mutedEventIds,
  });

  final bool enabled;
  final List<String> categoriesEnabled;
  final List<String> mutedEventIds;

  bool isEventEnabled(String eventId) {
    if (!enabled) return false;
    return !mutedEventIds.contains(eventId);
  }

  CalendarPreferences copyWith({
    bool? enabled,
    List<String>? categoriesEnabled,
    List<String>? mutedEventIds,
  }) {
    return CalendarPreferences(
      enabled: enabled ?? this.enabled,
      categoriesEnabled: categoriesEnabled ?? this.categoriesEnabled,
      mutedEventIds: mutedEventIds ?? this.mutedEventIds,
    );
  }

  factory CalendarPreferences.fromJson(Map<String, dynamic> json) {
    final categoriesRaw = json['categoriesEnabled'] as List<dynamic>? ?? const <dynamic>[];
    final mutedRaw = json['mutedEventIds'] as List<dynamic>? ?? const <dynamic>[];
    return CalendarPreferences(
      enabled: json['enabled'] != false,
      categoriesEnabled: categoriesRaw
          .map((value) => value.toString().trim().toUpperCase())
          .where((value) => value.isNotEmpty)
          .toList(growable: false),
      mutedEventIds: mutedRaw
          .map((value) => value.toString().trim())
          .where((value) => value.isNotEmpty)
          .toList(growable: false),
    );
  }
}
