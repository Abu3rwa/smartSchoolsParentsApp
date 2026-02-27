import '../../../core/network/api_client.dart';

class ParentAttendanceSummary {
  const ParentAttendanceSummary({
    required this.childId,
    required this.present,
    required this.absent,
    required this.late,
    required this.attendanceRate,
  });

  final String childId;
  final int present;
  final int absent;
  final int late;
  final double attendanceRate;

  factory ParentAttendanceSummary.fromJson(Map<String, dynamic> json) {
    return ParentAttendanceSummary(
      childId: (json['childId'] ?? '').toString(),
      present: (json['present'] as num?)?.toInt() ?? 0,
      absent: (json['absent'] as num?)?.toInt() ?? 0,
      late: (json['late'] as num?)?.toInt() ?? 0,
      attendanceRate: _toDouble(json['attendanceRate']),
    );
  }
}

class ParentTimetableClassInfo {
  const ParentTimetableClassInfo({
    required this.id,
    required this.name,
    required this.grade,
    required this.section,
  });

  final String id;
  final String name;
  final String grade;
  final String section;

  factory ParentTimetableClassInfo.fromJson(Map<String, dynamic> json) {
    return ParentTimetableClassInfo(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      grade: (json['grade'] ?? '').toString(),
      section: (json['section'] ?? '').toString(),
    );
  }
}

class ParentTimetablePeriod {
  const ParentTimetablePeriod({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.order,
  });

  final String id;
  final String name;
  final String startTime;
  final String endTime;
  final int order;

  factory ParentTimetablePeriod.fromJson(Map<String, dynamic> json) {
    return ParentTimetablePeriod(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      startTime: (json['startTime'] ?? '').toString(),
      endTime: (json['endTime'] ?? '').toString(),
      order: (json['order'] as num?)?.toInt() ?? 999,
    );
  }
}

class ParentTimetableEntity {
  const ParentTimetableEntity({
    required this.id,
    required this.name,
    required this.code,
  });

  final String id;
  final String name;
  final String code;

  factory ParentTimetableEntity.fromJson(
    Map<String, dynamic>? json, {
    String codeField = 'code',
  }) {
    final item = json ?? <String, dynamic>{};
    return ParentTimetableEntity(
      id: (item['id'] ?? item['_id'] ?? '').toString(),
      name: (item['name'] ?? '').toString(),
      code: (item[codeField] ?? '').toString(),
    );
  }
}

class ParentTimetableEntry {
  const ParentTimetableEntry({
    required this.id,
    required this.dayOfWeek,
    required this.dayLabel,
    required this.period,
    required this.subject,
    required this.room,
    required this.teacher,
  });

  final String id;
  final int dayOfWeek;
  final String dayLabel;
  final ParentTimetablePeriod? period;
  final ParentTimetableEntity? subject;
  final ParentTimetableEntity? room;
  final ParentTimetableEntity? teacher;

  factory ParentTimetableEntry.fromJson(Map<String, dynamic> json) {
    final periodJson = json['period'] as Map<String, dynamic>?;
    final subjectJson = json['subject'] as Map<String, dynamic>?;
    final roomJson = json['room'] as Map<String, dynamic>?;
    final teacherJson = json['teacher'] as Map<String, dynamic>?;
    return ParentTimetableEntry(
      id: (json['id'] ?? '').toString(),
      dayOfWeek: (json['dayOfWeek'] as num?)?.toInt() ?? 0,
      dayLabel: (json['dayLabel'] ?? '').toString(),
      period: periodJson == null ? null : ParentTimetablePeriod.fromJson(periodJson),
      subject: subjectJson == null
          ? null
          : ParentTimetableEntity.fromJson(subjectJson, codeField: 'code'),
      room: roomJson == null
          ? null
          : ParentTimetableEntity.fromJson(roomJson, codeField: 'name'),
      teacher: teacherJson == null
          ? null
          : ParentTimetableEntity.fromJson(teacherJson, codeField: 'name'),
    );
  }
}

class ParentTimetableSummary {
  const ParentTimetableSummary({
    required this.childId,
    required this.classInfo,
    required this.weekStart,
    required this.weekEnd,
    required this.entries,
  });

  final String childId;
  final ParentTimetableClassInfo? classInfo;
  final DateTime? weekStart;
  final DateTime? weekEnd;
  final List<ParentTimetableEntry> entries;

  factory ParentTimetableSummary.fromJson(Map<String, dynamic> json) {
    final entriesRaw = json['entries'] as List<dynamic>? ?? const <dynamic>[];
    final classRaw = json['class'] as Map<String, dynamic>?;
    return ParentTimetableSummary(
      childId: (json['childId'] ?? '').toString(),
      classInfo: classRaw == null ? null : ParentTimetableClassInfo.fromJson(classRaw),
      weekStart: _toDate(json['weekStart']),
      weekEnd: _toDate(json['weekEnd']),
      entries: entriesRaw
          .whereType<Map<String, dynamic>>()
          .map(ParentTimetableEntry.fromJson)
          .toList(growable: false),
    );
  }
}

class ParentChildReportItem {
  const ParentChildReportItem({
    required this.id,
    required this.type,
    required this.sourceType,
    required this.title,
    required this.preview,
    required this.hasHtmlContent,
    required this.isRead,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String sourceType;
  final String title;
  final String preview;
  final bool hasHtmlContent;
  final bool isRead;
  final DateTime? createdAt;

  factory ParentChildReportItem.fromJson(Map<String, dynamic> json) {
    return ParentChildReportItem(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      sourceType: (json['sourceType'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      preview: (json['preview'] ?? '').toString(),
      hasHtmlContent: json['hasHtmlContent'] == true,
      isRead: json['isRead'] == true,
      createdAt: _toDate(json['createdAt']),
    );
  }
}

class ParentChildReportsSummary {
  const ParentChildReportsSummary({
    required this.childId,
    required this.reports,
  });

  final String childId;
  final List<ParentChildReportItem> reports;

  factory ParentChildReportsSummary.fromJson(Map<String, dynamic> json) {
    final reportsRaw = json['reports'] as List<dynamic>? ?? const <dynamic>[];
    return ParentChildReportsSummary(
      childId: (json['childId'] ?? '').toString(),
      reports: reportsRaw
          .whereType<Map<String, dynamic>>()
          .map(ParentChildReportItem.fromJson)
          .toList(growable: false),
    );
  }
}

class ParentProgressRepository {
  ParentProgressRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<ParentAttendanceSummary> getAttendanceSummary({
    required String childId,
    String? from,
    String? to,
  }) async {
    final query = <String, String>{};
    if ((from ?? '').trim().isNotEmpty) query['from'] = from!.trim();
    if ((to ?? '').trim().isNotEmpty) query['to'] = to!.trim();
    final result = await _apiClient.getJson(
      '/api/parent/children/$childId/attendance-summary',
      query: query.isEmpty ? null : query,
    );
    final data = result['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return ParentAttendanceSummary.fromJson(data);
  }

  Future<ParentTimetableSummary> getTimetable({
    required String childId,
    String? date,
  }) async {
    final query = <String, String>{};
    if ((date ?? '').trim().isNotEmpty) query['date'] = date!.trim();
    final result = await _apiClient.getJson(
      '/api/parent/children/$childId/timetable',
      query: query.isEmpty ? null : query,
    );
    final data = result['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return ParentTimetableSummary.fromJson(data);
  }

  Future<ParentChildReportsSummary> getReports({
    required String childId,
    String? type,
    String? period,
  }) async {
    final query = <String, String>{};
    if ((type ?? '').trim().isNotEmpty) query['type'] = type!.trim();
    if ((period ?? '').trim().isNotEmpty) query['period'] = period!.trim();
    final result = await _apiClient.getJson(
      '/api/parent/children/$childId/reports',
      query: query.isEmpty ? null : query,
    );
    final data = result['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return ParentChildReportsSummary.fromJson(data);
  }
}

double _toDouble(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}

DateTime? _toDate(dynamic raw) {
  final value = raw?.toString();
  if (value == null || value.trim().isEmpty) return null;
  return DateTime.tryParse(value);
}
