class ParentMessageThreadSummary {
  const ParentMessageThreadSummary({
    required this.id,
    required this.subject,
    required this.preview,
    required this.participantsLabel,
    required this.lastMessageAt,
    required this.unreadCount,
    required this.isRead,
  });

  final String id;
  final String subject;
  final String preview;
  final String participantsLabel;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool isRead;

  ParentMessageThreadSummary copyWith({
    String? subject,
    String? preview,
    DateTime? lastMessageAt,
    int? unreadCount,
    bool? isRead,
    bool clearLastMessageAt = false,
  }) {
    return ParentMessageThreadSummary(
      id: id,
      subject: subject ?? this.subject,
      preview: preview ?? this.preview,
      participantsLabel: participantsLabel,
      lastMessageAt: clearLastMessageAt ? null : (lastMessageAt ?? this.lastMessageAt),
      unreadCount: unreadCount ?? this.unreadCount,
      isRead: isRead ?? this.isRead,
    );
  }

  factory ParentMessageThreadSummary.fromJson(Map<String, dynamic> json) {
    final lastMessage = json['lastMessage'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final unreadCount = (json['unreadCount'] as num?)?.toInt() ??
        (json['unreadMessages'] as num?)?.toInt() ??
        0;
    final subject = (json['subject'] ?? '').toString().trim();
    final participantsLabel =
        (json['participantsLabel'] ?? '').toString().trim().isNotEmpty
        ? (json['participantsLabel'] ?? '').toString().trim()
        : _participantsLabelFromJson(json);
    return ParentMessageThreadSummary(
      id: (json['id'] ?? json['_id'] ?? json['threadId'] ?? '').toString(),
      subject: subject.isEmpty ? 'Conversation' : subject,
      preview: (json['lastMessagePreview'] ??
              json['preview'] ??
              lastMessage['body'] ??
              lastMessage['message'] ??
              '')
          .toString(),
      participantsLabel: participantsLabel,
      lastMessageAt: _toDateTime(
        json['lastMessageAt'] ?? lastMessage['createdAt'] ?? json['updatedAt'] ?? json['createdAt'],
      ),
      unreadCount: unreadCount,
      isRead: json['isRead'] == true || unreadCount <= 0,
    );
  }
}

class ParentThreadMessage {
  const ParentThreadMessage({
    required this.id,
    required this.body,
    required this.senderName,
    required this.senderRole,
    required this.isMine,
    required this.createdAt,
  });

  final String id;
  final String body;
  final String senderName;
  final String senderRole;
  final bool isMine;
  final DateTime? createdAt;

  factory ParentThreadMessage.fromJson(Map<String, dynamic> json) {
    final sender = json['sender'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final senderName = (json['senderName'] ??
            sender['displayName'] ??
            sender['fullName'] ??
            sender['name'] ??
            'Unknown')
        .toString()
        .trim();
    final senderRole = (json['senderRole'] ?? sender['role'] ?? '').toString();
    final isMine = json['isMine'] == true || sender['isSelf'] == true || senderRole == 'parent';
    return ParentThreadMessage(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      body: (json['body'] ?? json['message'] ?? json['text'] ?? '').toString(),
      senderName: senderName.isEmpty ? 'Unknown' : senderName,
      senderRole: senderRole,
      isMine: isMine,
      createdAt: _toDateTime(json['createdAt'] ?? json['sentAt'] ?? json['timestamp']),
    );
  }
}

class ParentMessageThreadDetail {
  const ParentMessageThreadDetail({
    required this.threadId,
    required this.subject,
    required this.participantsLabel,
    required this.messages,
    required this.unreadCount,
  });

  final String threadId;
  final String subject;
  final String participantsLabel;
  final List<ParentThreadMessage> messages;
  final int unreadCount;

  ParentMessageThreadDetail copyWith({
    String? subject,
    String? participantsLabel,
    List<ParentThreadMessage>? messages,
    int? unreadCount,
  }) {
    return ParentMessageThreadDetail(
      threadId: threadId,
      subject: subject ?? this.subject,
      participantsLabel: participantsLabel ?? this.participantsLabel,
      messages: messages ?? this.messages,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  factory ParentMessageThreadDetail.empty(String threadId) {
    return ParentMessageThreadDetail(
      threadId: threadId,
      subject: 'Conversation',
      participantsLabel: '',
      messages: const [],
      unreadCount: 0,
    );
  }

  factory ParentMessageThreadDetail.fromJson(Map<String, dynamic> json) {
    final thread = json['thread'] as Map<String, dynamic>? ?? json;
    final messagesRaw = (json['messages'] as List<dynamic>? ??
            thread['messages'] as List<dynamic>? ??
            const <dynamic>[]);
    final subject = (thread['subject'] ?? '').toString().trim();
    final unreadCount = (thread['unreadCount'] as num?)?.toInt() ??
        (thread['unreadMessages'] as num?)?.toInt() ??
        0;
    final participantsLabel =
        (thread['participantsLabel'] ?? '').toString().trim().isNotEmpty
        ? (thread['participantsLabel'] ?? '').toString().trim()
        : _participantsLabelFromJson(thread);
    final messages = messagesRaw
        .whereType<Map<String, dynamic>>()
        .map(ParentThreadMessage.fromJson)
        .toList(growable: true)
      ..sort((a, b) {
        final left = a.createdAt;
        final right = b.createdAt;
        if (left == null && right == null) return 0;
        if (left == null) return -1;
        if (right == null) return 1;
        return left.compareTo(right);
      });

    return ParentMessageThreadDetail(
      threadId: (thread['id'] ?? thread['_id'] ?? thread['threadId'] ?? '').toString(),
      subject: subject.isEmpty ? 'Conversation' : subject,
      participantsLabel: participantsLabel,
      messages: messages.toList(growable: false),
      unreadCount: unreadCount,
    );
  }
}

class ParentMessageThreadsPageResult {
  const ParentMessageThreadsPageResult({
    required this.threads,
    required this.page,
    required this.totalPages,
    required this.total,
    required this.hasMore,
  });

  final List<ParentMessageThreadSummary> threads;
  final int page;
  final int totalPages;
  final int total;
  final bool hasMore;

  factory ParentMessageThreadsPageResult.fromJson(
    dynamic data, {
    required int requestedPage,
    required int limit,
  }) {
    if (data is List<dynamic>) {
      final threads = data
          .whereType<Map<String, dynamic>>()
          .map(ParentMessageThreadSummary.fromJson)
          .toList(growable: false);
      return ParentMessageThreadsPageResult(
        threads: threads,
        page: requestedPage,
        totalPages: 0,
        total: 0,
        hasMore: threads.length >= limit,
      );
    }

    final map = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    final pagination = map['pagination'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final threadsRaw = map['items'] as List<dynamic>? ??
        map['threads'] as List<dynamic>? ??
        const <dynamic>[];
    final page = (pagination['page'] as num?)?.toInt() ?? requestedPage;
    final totalPages =
        (pagination['totalPages'] as num?)?.toInt() ?? (pagination['pages'] as num?)?.toInt() ?? 0;
    final total = (pagination['total'] as num?)?.toInt() ?? 0;
    final threads = threadsRaw
        .whereType<Map<String, dynamic>>()
        .map(ParentMessageThreadSummary.fromJson)
        .toList(growable: false);
    final hasMore = totalPages > 0 ? page < totalPages : threads.length >= limit;
    return ParentMessageThreadsPageResult(
      threads: threads,
      page: page,
      totalPages: totalPages,
      total: total,
      hasMore: hasMore,
    );
  }
}

class ParentMessageTeacherOption {
  const ParentMessageTeacherOption({
    required this.id,
    required this.displayName,
    required this.email,
    required this.classLabels,
    required this.studentNames,
  });

  final String id;
  final String displayName;
  final String email;
  final List<String> classLabels;
  final List<String> studentNames;

  String get subtitle {
    if (classLabels.isNotEmpty) return classLabels.join(' • ');
    if (studentNames.isNotEmpty) return studentNames.join(', ');
    return email;
  }

  factory ParentMessageTeacherOption.fromJson(Map<String, dynamic> json) {
    final classLabels = (json['classLabels'] as List<dynamic>? ?? const <dynamic>[])
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
    final studentNames = (json['studentNames'] as List<dynamic>? ?? const <dynamic>[])
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
    final displayName = (json['displayName'] ?? json['name'] ?? '').toString().trim();
    final email = (json['email'] ?? '').toString().trim();
    return ParentMessageTeacherOption(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      displayName: displayName.isEmpty ? 'Teacher' : displayName,
      email: email,
      classLabels: classLabels,
      studentNames: studentNames,
    );
  }
}

class ParentThreadCreateResult {
  const ParentThreadCreateResult({
    required this.threadId,
    required this.messageId,
    required this.isNewThread,
  });

  final String threadId;
  final String messageId;
  final bool isNewThread;

  factory ParentThreadCreateResult.fromJson(Map<String, dynamic> json) {
    return ParentThreadCreateResult(
      threadId: (json['threadId'] ?? json['id'] ?? '').toString(),
      messageId: (json['messageId'] ?? '').toString(),
      isNewThread: json['isNewThread'] == true,
    );
  }
}

DateTime? _toDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  return DateTime.tryParse(value.toString());
}

String _participantsLabelFromJson(Map<String, dynamic> json) {
  final participantsRaw = json['participants'] as List<dynamic>? ?? const <dynamic>[];
  final names = participantsRaw
      .whereType<Map<String, dynamic>>()
      .map((item) => (item['displayName'] ?? item['fullName'] ?? item['name'] ?? '').toString())
      .where((name) => name.trim().isNotEmpty)
      .toList(growable: false);
  return names.join(', ');
}
