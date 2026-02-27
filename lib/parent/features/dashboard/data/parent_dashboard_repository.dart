import '../../../core/network/api_client.dart';

class ParentDashboardAlert {
  const ParentDashboardAlert({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final String type;
  final String title;
  final String message;
  final DateTime? createdAt;
  final bool isRead;

  factory ParentDashboardAlert.fromJson(Map<String, dynamic> json) {
    final createdAtRaw = json['createdAt']?.toString();
    final readAtRaw = json['readAt']?.toString();
    return ParentDashboardAlert(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      createdAt: createdAtRaw == null ? null : DateTime.tryParse(createdAtRaw),
      isRead: readAtRaw != null && readAtRaw.isNotEmpty,
    );
  }
}

class ParentDashboardChild {
  const ParentDashboardChild({
    required this.id,
    required this.name,
    required this.studentId,
    required this.className,
    required this.grade,
    required this.section,
    required this.attendanceRate,
    required this.pendingRequestsCount,
    required this.recentAlerts,
  });

  final String id;
  final String name;
  final String studentId;
  final String className;
  final String grade;
  final String section;
  final double? attendanceRate;
  final int pendingRequestsCount;
  final List<ParentDashboardAlert> recentAlerts;

  factory ParentDashboardChild.fromJson(Map<String, dynamic> json) {
    final alertsList = json['recentAlerts'] as List<dynamic>? ?? <dynamic>[];
    return ParentDashboardChild(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      studentId: (json['studentId'] ?? '').toString(),
      className: (json['class'] ?? '').toString(),
      grade: (json['grade'] ?? '').toString(),
      section: (json['section'] ?? '').toString(),
      attendanceRate: _toDouble(json['attendanceRate']),
      pendingRequestsCount: (json['pendingRequestsCount'] as num?)?.toInt() ?? 0,
      recentAlerts: alertsList
          .whereType<Map<String, dynamic>>()
          .map(ParentDashboardAlert.fromJson)
          .toList(growable: false),
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}

class ParentDashboardSummary {
  const ParentDashboardSummary({
    required this.academicYear,
    required this.children,
    required this.unreadNotificationsCount,
    required this.pendingRequestsCount,
  });

  final String academicYear;
  final List<ParentDashboardChild> children;
  final int unreadNotificationsCount;
  final int pendingRequestsCount;

  factory ParentDashboardSummary.fromJson(Map<String, dynamic> json) {
    final childrenList = json['children'] as List<dynamic>? ?? <dynamic>[];
    return ParentDashboardSummary(
      academicYear: (json['academicYear'] ?? '').toString(),
      children: childrenList
          .whereType<Map<String, dynamic>>()
          .map(ParentDashboardChild.fromJson)
          .toList(growable: false),
      unreadNotificationsCount: (json['unreadNotificationsCount'] as num?)?.toInt() ?? 0,
      pendingRequestsCount: (json['pendingRequestsCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class ParentDashboardRepository {
  ParentDashboardRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<ParentDashboardSummary> getDashboard() async {
    final result = await _apiClient.getJson('/api/parent/dashboard');
    final data = (result['data'] as Map<String, dynamic>? ?? <String, dynamic>{});
    return ParentDashboardSummary.fromJson(data);
  }
}

