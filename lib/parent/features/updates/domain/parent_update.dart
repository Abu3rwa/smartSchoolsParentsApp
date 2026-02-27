class ParentUpdate {
  const ParentUpdate({
    required this.id,
    required this.childId,
    required this.childName,
    required this.childGrade,
    required this.childSection,
    required this.type,
    required this.subject,
    required this.preview,
    required this.message,
    required this.htmlContent,
    required this.hasHtmlContent,
    required this.isRead,
    required this.createdAt,
    required this.sentVia,
    required this.deliveryStatus,
  });

  final String id;
  final String childId;
  final String childName;
  final String childGrade;
  final String childSection;
  final String type;
  final String subject;
  final String preview;
  final String message;
  final String htmlContent;
  final bool hasHtmlContent;
  final bool isRead;
  final DateTime? createdAt;
  final List<String> sentVia;
  final String deliveryStatus;

  ParentUpdate copyWith({
    bool? isRead,
    String? message,
    String? htmlContent,
    bool? hasHtmlContent,
  }) {
    return ParentUpdate(
      id: id,
      childId: childId,
      childName: childName,
      childGrade: childGrade,
      childSection: childSection,
      type: type,
      subject: subject,
      preview: preview,
      message: message ?? this.message,
      htmlContent: htmlContent ?? this.htmlContent,
      hasHtmlContent: hasHtmlContent ?? this.hasHtmlContent,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      sentVia: sentVia,
      deliveryStatus: deliveryStatus,
    );
  }

  factory ParentUpdate.fromJson(Map<String, dynamic> json) {
    final sentViaRaw = json['sentVia'] as List<dynamic>? ?? const <dynamic>[];
    final createdAtRaw = json['createdAt']?.toString();
    return ParentUpdate(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      childId: (json['childId'] ?? '').toString(),
      childName: (json['childName'] ?? '').toString(),
      childGrade: (json['childGrade'] ?? '').toString(),
      childSection: (json['childSection'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      preview: (json['preview'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      htmlContent: (json['htmlContent'] ?? '').toString(),
      hasHtmlContent: json['hasHtmlContent'] == true,
      isRead: json['isRead'] == true,
      createdAt: createdAtRaw == null ? null : DateTime.tryParse(createdAtRaw),
      sentVia: sentViaRaw.map((item) => item.toString()).toList(growable: false),
      deliveryStatus: (json['deliveryStatus'] ?? '').toString(),
    );
  }
}

class ParentUpdatesPagination {
  const ParentUpdatesPagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory ParentUpdatesPagination.fromJson(Map<String, dynamic> json) {
    return ParentUpdatesPagination(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
    );
  }
}

class ParentUpdatesPageResult {
  const ParentUpdatesPageResult({
    required this.updates,
    required this.pagination,
    required this.unreadCount,
  });

  final List<ParentUpdate> updates;
  final ParentUpdatesPagination pagination;
  final int unreadCount;

  factory ParentUpdatesPageResult.fromJson(Map<String, dynamic> json) {
    final updatesRaw = json['updates'] as List<dynamic>? ?? const <dynamic>[];
    final paginationRaw = json['pagination'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    return ParentUpdatesPageResult(
      updates: updatesRaw
          .whereType<Map<String, dynamic>>()
          .map(ParentUpdate.fromJson)
          .toList(growable: false),
      pagination: ParentUpdatesPagination.fromJson(paginationRaw),
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }
}
