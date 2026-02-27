import '../../../core/network/api_client.dart';

class ParentAcademicSubjectSummary {
  const ParentAcademicSubjectSummary({
    required this.subjectId,
    required this.subjectName,
    required this.subjectCode,
    required this.overallAverage,
    required this.assessments,
  });

  final String subjectId;
  final String subjectName;
  final String subjectCode;
  final double overallAverage;
  final int assessments;

  factory ParentAcademicSubjectSummary.fromJson(Map<String, dynamic> json) {
    return ParentAcademicSubjectSummary(
      subjectId: (json['subjectId'] ?? '').toString(),
      subjectName: (json['subjectName'] ?? '').toString(),
      subjectCode: (json['subjectCode'] ?? '').toString(),
      overallAverage: _toDouble(json['overallAverage']),
      assessments: (json['assessments'] as num?)?.toInt() ?? 0,
    );
  }
}

class ParentAcademicStatsSummary {
  const ParentAcademicStatsSummary({
    required this.childId,
    required this.scoreMethod,
    required this.period,
    required this.overallAverage,
    required this.subjects,
  });

  final String childId;
  final String scoreMethod;
  final String period;
  final double overallAverage;
  final List<ParentAcademicSubjectSummary> subjects;

  factory ParentAcademicStatsSummary.fromJson(Map<String, dynamic> json) {
    final subjectsRaw = json['subjects'] as List<dynamic>? ?? const <dynamic>[];
    return ParentAcademicStatsSummary(
      childId: (json['childId'] ?? '').toString(),
      scoreMethod: (json['scoreMethod'] ?? '').toString(),
      period: (json['period'] ?? '').toString(),
      overallAverage: _toDouble(json['overallAverage']),
      subjects: subjectsRaw
          .whereType<Map<String, dynamic>>()
          .map(ParentAcademicSubjectSummary.fromJson)
          .toList(growable: false),
    );
  }
}

class ParentAcademicCategoryScore {
  const ParentAcademicCategoryScore({
    required this.category,
    required this.averagePercentage,
    required this.assessments,
  });

  final String category;
  final double averagePercentage;
  final int assessments;

  factory ParentAcademicCategoryScore.fromJson(Map<String, dynamic> json) {
    return ParentAcademicCategoryScore(
      category: (json['category'] ?? '').toString(),
      averagePercentage: _toDouble(json['averagePercentage']),
      assessments: (json['assessments'] as num?)?.toInt() ?? 0,
    );
  }
}

class ParentAcademicMonthlyBreakdown {
  const ParentAcademicMonthlyBreakdown({
    required this.month,
    required this.monthLabel,
    required this.averagePercentage,
    required this.assessments,
    required this.categories,
  });

  final String month;
  final String monthLabel;
  final double averagePercentage;
  final int assessments;
  final List<ParentAcademicCategoryScore> categories;

  factory ParentAcademicMonthlyBreakdown.fromJson(Map<String, dynamic> json) {
    final categoriesRaw =
        json['categories'] as List<dynamic>? ?? const <dynamic>[];
    return ParentAcademicMonthlyBreakdown(
      month: (json['month'] ?? '').toString(),
      monthLabel: (json['monthLabel'] ?? '').toString(),
      averagePercentage: _toDouble(json['averagePercentage']),
      assessments: (json['assessments'] as num?)?.toInt() ?? 0,
      categories: categoriesRaw
          .whereType<Map<String, dynamic>>()
          .map(ParentAcademicCategoryScore.fromJson)
          .toList(growable: false),
    );
  }
}

class ParentSubjectAcademicStats {
  const ParentSubjectAcademicStats({
    required this.childId,
    required this.subjectId,
    required this.subjectName,
    required this.subjectCode,
    required this.scoreMethod,
    required this.period,
    required this.overallAverage,
    required this.assessments,
    required this.categories,
    required this.monthlyBreakdown,
  });

  final String childId;
  final String subjectId;
  final String subjectName;
  final String subjectCode;
  final String scoreMethod;
  final String period;
  final double overallAverage;
  final int assessments;
  final List<ParentAcademicCategoryScore> categories;
  final List<ParentAcademicMonthlyBreakdown> monthlyBreakdown;

  factory ParentSubjectAcademicStats.fromJson(Map<String, dynamic> json) {
    final subjectJson =
        json['subject'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final categoriesRaw =
        json['categories'] as List<dynamic>? ?? const <dynamic>[];
    final monthlyRaw =
        json['monthlyBreakdown'] as List<dynamic>? ?? const <dynamic>[];
    return ParentSubjectAcademicStats(
      childId: (json['childId'] ?? '').toString(),
      subjectId: (subjectJson['id'] ?? subjectJson['_id'] ?? '').toString(),
      subjectName: (subjectJson['name'] ?? '').toString(),
      subjectCode: (subjectJson['code'] ?? '').toString(),
      scoreMethod: (json['scoreMethod'] ?? '').toString(),
      period: (json['period'] ?? '').toString(),
      overallAverage: _toDouble(json['overallAverage']),
      assessments: (json['assessments'] as num?)?.toInt() ?? 0,
      categories: categoriesRaw
          .whereType<Map<String, dynamic>>()
          .map(ParentAcademicCategoryScore.fromJson)
          .toList(growable: false),
      monthlyBreakdown: monthlyRaw
          .whereType<Map<String, dynamic>>()
          .map(ParentAcademicMonthlyBreakdown.fromJson)
          .toList(growable: false),
    );
  }
}

class ParentAcademicsRepository {
  ParentAcademicsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<ParentAcademicStatsSummary> getAcademicStats({
    required String childId,
    String? from,
    String? to,
  }) async {
    final query = <String, String>{};
    if ((from ?? '').trim().isNotEmpty) query['from'] = from!.trim();
    if ((to ?? '').trim().isNotEmpty) query['to'] = to!.trim();
    final result = await _apiClient.getJson(
      '/api/parent/children/$childId/academic-stats',
      query: query.isEmpty ? null : query,
    );
    final data = result['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return ParentAcademicStatsSummary.fromJson(data);
  }

  Future<ParentSubjectAcademicStats> getSubjectAcademicStats({
    required String childId,
    required String subjectId,
    String? from,
    String? to,
  }) async {
    final query = <String, String>{};
    if ((from ?? '').trim().isNotEmpty) query['from'] = from!.trim();
    if ((to ?? '').trim().isNotEmpty) query['to'] = to!.trim();
    final result = await _apiClient.getJson(
      '/api/parent/children/$childId/academic-stats/$subjectId',
      query: query.isEmpty ? null : query,
    );
    final data = result['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return ParentSubjectAcademicStats.fromJson(data);
  }
}

double _toDouble(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}
