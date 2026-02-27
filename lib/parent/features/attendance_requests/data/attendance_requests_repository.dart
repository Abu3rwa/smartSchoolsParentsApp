import '../../../core/network/api_client.dart';

class AttendanceRequestTypeItem {
  const AttendanceRequestTypeItem({
    required this.id,
    required this.label,
    required this.useDateRange,
  });

  final String id;
  final String label;
  final bool useDateRange;

  factory AttendanceRequestTypeItem.fromJson(Map<String, dynamic> json) {
    return AttendanceRequestTypeItem(
      id: (json['_id'] ?? '').toString(),
      label: (json['labelEn'] ?? json['labelAr'] ?? json['code'] ?? 'Request').toString(),
      useDateRange: json['useDateRange'] == true,
    );
  }
}

class EligibleStudentItem {
  const EligibleStudentItem({
    required this.id,
    required this.name,
    required this.studentId,
    required this.className,
  });

  final String id;
  final String name;
  final String studentId;
  final String className;

  factory EligibleStudentItem.fromJson(Map<String, dynamic> json) {
    final classJson = json['currentClass'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final firstName = (json['firstName'] ?? '').toString();
    final lastName = (json['lastName'] ?? '').toString();
    return EligibleStudentItem(
      id: (json['_id'] ?? '').toString(),
      name: '$firstName $lastName'.trim(),
      studentId: (json['studentId'] ?? '').toString(),
      className: (classJson['name'] ?? '').toString(),
    );
  }
}

class AttendanceRequestItem {
  const AttendanceRequestItem({
    required this.id,
    required this.typeLabel,
    required this.status,
    required this.dateText,
    required this.reviewNote,
  });

  final String id;
  final String typeLabel;
  final String status;
  final String dateText;
  final String reviewNote;

  AttendanceRequestItem copyWith({
    String? status,
    String? reviewNote,
  }) {
    return AttendanceRequestItem(
      id: id,
      typeLabel: typeLabel,
      status: status ?? this.status,
      dateText: dateText,
      reviewNote: reviewNote ?? this.reviewNote,
    );
  }

  factory AttendanceRequestItem.fromJson(Map<String, dynamic> json) {
    final requestType = (json['requestType'] as Map<String, dynamic>? ?? <String, dynamic>{});
    final requestDate = (json['requestDate'] ?? json['startDate'] ?? json['createdAt'] ?? '').toString();
    return AttendanceRequestItem(
      id: (json['_id'] ?? '').toString(),
      typeLabel: (requestType['labelEn'] ?? requestType['labelAr'] ?? 'Request').toString(),
      status: (json['status'] ?? 'pending').toString(),
      dateText: requestDate.split('T').first,
      reviewNote: (json['reviewNote'] ?? '').toString(),
    );
  }
}

class AttendanceRequestDetail {
  const AttendanceRequestDetail({
    required this.id,
    required this.typeLabel,
    required this.status,
    required this.requestDate,
    required this.startDate,
    required this.endDate,
    required this.fromTime,
    required this.toTime,
    required this.notes,
    required this.reviewNote,
    required this.requesterName,
    required this.reviewedByName,
    required this.createdAt,
    required this.reviewedAt,
  });

  final String id;
  final String typeLabel;
  final String status;
  final String requestDate;
  final String startDate;
  final String endDate;
  final String fromTime;
  final String toTime;
  final String notes;
  final String reviewNote;
  final String requesterName;
  final String reviewedByName;
  final DateTime? createdAt;
  final DateTime? reviewedAt;

  factory AttendanceRequestDetail.fromJson(Map<String, dynamic> json) {
    final requestType = json['requestType'] as Map<String, dynamic>? ??
        <String, dynamic>{};
    final requester = json['requester'] as Map<String, dynamic>? ??
        <String, dynamic>{};
    final reviewedBy = json['reviewedBy'] as Map<String, dynamic>? ??
        <String, dynamic>{};

    String fullName(Map<String, dynamic> user) {
      final first = (user['firstName'] ?? '').toString().trim();
      final last = (user['lastName'] ?? '').toString().trim();
      final combined = '$first $last'.trim();
      if (combined.isNotEmpty) return combined;
      return (user['email'] ?? '').toString().trim();
    }

    return AttendanceRequestDetail(
      id: (json['_id'] ?? '').toString(),
      typeLabel: (requestType['labelEn'] ?? requestType['labelAr'] ?? 'Request')
          .toString(),
      status: (json['status'] ?? 'pending').toString(),
      requestDate: (json['requestDate'] ?? '').toString(),
      startDate: (json['startDate'] ?? '').toString(),
      endDate: (json['endDate'] ?? '').toString(),
      fromTime: (json['fromTime'] ?? '').toString(),
      toTime: (json['toTime'] ?? '').toString(),
      notes: (json['notes'] ?? '').toString(),
      reviewNote: (json['reviewNote'] ?? '').toString(),
      requesterName: fullName(requester),
      reviewedByName: fullName(reviewedBy),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
      reviewedAt: DateTime.tryParse((json['reviewedAt'] ?? '').toString()),
    );
  }
}

class AttendanceRequestsRepository {
  AttendanceRequestsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<AttendanceRequestItem>> getMyRequests({
    int page = 1,
    int limit = 20,
  }) async {
    final result = await _apiClient.getJson(
      '/api/attendance-requests',
      query: {
        'page': '$page',
        'limit': '$limit',
      },
    );
    final data = result['data'];
    final list = data is List<dynamic>
        ? data
        : (data is Map<String, dynamic> ? (data['items'] as List<dynamic>? ?? <dynamic>[]) : <dynamic>[]);
    return list
        .whereType<Map<String, dynamic>>()
        .map(AttendanceRequestItem.fromJson)
        .toList(growable: false);
  }

  Future<List<AttendanceRequestTypeItem>> getRequestTypes() async {
    final result = await _apiClient.getJson('/api/attendance-request-types');
    final list = result['data'] as List<dynamic>? ?? <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(AttendanceRequestTypeItem.fromJson)
        .toList(growable: false);
  }

  Future<List<EligibleStudentItem>> getEligibleStudents() async {
    final result = await _apiClient.getJson('/api/attendance-requests/eligible-students');
    final list = result['data'] as List<dynamic>? ?? <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(EligibleStudentItem.fromJson)
        .toList(growable: false);
  }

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
    final payload = <String, dynamic>{
      'requestType': requestTypeId,
      'notes': notes,
    };
    if (useDateRange) {
      payload['startDate'] = _yyyyMmDd(startDate ?? requestDate);
      payload['endDate'] = _yyyyMmDd(endDate ?? requestDate);
    } else {
      final normalizedFromTime = _normalizeTime(fromTime);
      final normalizedToTime = _normalizeTime(toTime);
      if (normalizedFromTime == null || normalizedToTime == null) {
        throw Exception('Please provide valid from and to times.');
      }
      payload['requestDate'] = _yyyyMmDd(requestDate);
      payload['fromTime'] = normalizedFromTime;
      payload['toTime'] = normalizedToTime;
    }
    if (studentId != null && studentId.trim().isNotEmpty) {
      payload['student'] = studentId.trim();
    }
    await _apiClient.postJson('/api/attendance-requests', body: payload);
  }

  Future<void> cancelRequest({
    required String id,
    String reason = '',
  }) async {
    await _apiClient.patchJson('/api/attendance-requests/$id/cancel', body: {
      'reason': reason,
    });
  }

  Future<AttendanceRequestDetail> getRequestById(String id) async {
    final result = await _apiClient.getJson('/api/attendance-requests/$id');
    final data = result['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return AttendanceRequestDetail.fromJson(data);
  }

  String _yyyyMmDd(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String? _normalizeTime(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (!RegExp(r'^\d{2}:\d{2}$').hasMatch(trimmed)) return null;
    return trimmed;
  }
}
