import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

enum ParentMessageRealtimeEventType {
  threadMessage,
  threadRead,
  unknown,
}

class ParentMessageRealtimeEvent {
  const ParentMessageRealtimeEvent({
    required this.type,
    required this.eventName,
    required this.threadId,
    required this.messageId,
    required this.actorUserId,
    required this.preview,
    required this.occurredAt,
    required this.unreadCountForCurrentUser,
  });

  final ParentMessageRealtimeEventType type;
  final String eventName;
  final String threadId;
  final String messageId;
  final String actorUserId;
  final String preview;
  final DateTime? occurredAt;
  final int? unreadCountForCurrentUser;
}

class ParentMessagesRealtimeService {
  ParentMessagesRealtimeService();

  final StreamController<ParentMessageRealtimeEvent> _eventsController =
      StreamController<ParentMessageRealtimeEvent>.broadcast();

  WebSocket? _socket;
  Uri? _lastUri;
  Map<String, dynamic>? _lastHeaders;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  bool _manuallyDisconnected = false;
  bool _connecting = false;
  bool _connected = false;
  String _currentUserId = '';
  DateTime? _lastInboundAt;

  Stream<ParentMessageRealtimeEvent> get events => _eventsController.stream;
  bool get isConnected => _connected;
  String get currentUserId => _currentUserId;

  Future<void> connect(Uri uri, {Map<String, dynamic>? headers}) async {
    if (_connecting) return;
    if (_socket != null &&
        _lastUri == uri &&
        (_socket!.readyState == WebSocket.open ||
            _socket!.readyState == WebSocket.connecting)) {
      return;
    }

    _connecting = true;
    _manuallyDisconnected = false;
    _lastUri = uri;
    _lastHeaders = headers == null ? null : Map<String, dynamic>.from(headers);
    _reconnectTimer?.cancel();

    try {
      await _socket?.close();
      final socket = await WebSocket.connect(
        uri.toString(),
        headers: _lastHeaders,
      );
      _socket = socket;
      _connected = true;
      _lastInboundAt = DateTime.now();
      socket.listen(
        _onData,
        onError: (_) => _scheduleReconnect(),
        onDone: _scheduleReconnect,
        cancelOnError: true,
      );
      _startPing();
    } catch (_) {
      _scheduleReconnect();
    } finally {
      _connecting = false;
    }
  }

  Future<void> disconnect() async {
    _manuallyDisconnected = true;
    _reconnectTimer?.cancel();
    _stopPing();
    _connected = false;
    _currentUserId = '';
    _lastInboundAt = null;
    _lastHeaders = null;
    final socket = _socket;
    _socket = null;
    if (socket != null) {
      await socket.close();
    }
  }

  Future<void> dispose() async {
    await disconnect();
    await _eventsController.close();
  }

  void _scheduleReconnect() {
    _connected = false;
    _stopPing();
    _socket = null;
    _lastInboundAt = null;
    if (_manuallyDisconnected || _lastUri == null) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      final uri = _lastUri;
      if (uri == null) return;
      unawaited(connect(uri, headers: _lastHeaders));
    });
  }

  void _startPing() {
    _stopPing();
    _pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      final socket = _socket;
      if (socket == null || socket.readyState != WebSocket.open) return;
      final lastInboundAt = _lastInboundAt;
      if (lastInboundAt != null &&
          DateTime.now().difference(lastInboundAt) > const Duration(seconds: 70)) {
        _connected = false;
        _stopPing();
        _socket = null;
        try {
          socket.close();
        } catch (_) {
          // Best effort close.
        }
        _scheduleReconnect();
        return;
      }
      try {
        socket.add(jsonEncode(const {'type': 'ping'}));
      } catch (_) {
        // Connection health is best-effort.
      }
    });
  }

  void _stopPing() {
    _pingTimer?.cancel();
    _pingTimer = null;
  }

  void _onData(dynamic raw) {
    _lastInboundAt = DateTime.now();
    final payload = _tryParseJson(raw);
    if (payload == null) return;

    final eventName = (payload['event'] ?? '').toString();
    if (eventName == 'system.connected') {
      final data = payload['data'];
      final map = data is Map<String, dynamic> ? data : <String, dynamic>{};
      _currentUserId = (map['userId'] ?? '').toString().trim();
      return;
    }
    if (!eventName.startsWith('message.thread.')) return;

    final data = payload['data'];
    final map = data is Map<String, dynamic> ? data : <String, dynamic>{};
    final unreadByUser = map['unreadByUser'] as List<dynamic>? ?? const <dynamic>[];
    int? unreadCountForCurrentUser;
    if (_currentUserId.isNotEmpty) {
      for (final item in unreadByUser) {
        final row = item is Map<String, dynamic> ? item : <String, dynamic>{};
        final userId = (row['userId'] ?? '').toString();
        if (userId != _currentUserId) continue;
        final unread = row['unreadCount'];
        if (unread is num) {
          unreadCountForCurrentUser = unread.toInt();
        }
        break;
      }
    }
    _eventsController.add(
      ParentMessageRealtimeEvent(
        type: _toEventType(eventName),
        eventName: eventName,
        threadId: (map['threadId'] ?? '').toString(),
        messageId: (map['messageId'] ?? '').toString(),
        actorUserId: (map['actorUserId'] ?? '').toString(),
        preview: (map['preview'] ?? '').toString(),
        occurredAt: DateTime.tryParse((map['occurredAt'] ?? '').toString()),
        unreadCountForCurrentUser: unreadCountForCurrentUser,
      ),
    );
  }

  Map<String, dynamic>? _tryParseJson(dynamic raw) {
    try {
      if (raw is String) {
        final decoded = jsonDecode(raw);
        return decoded is Map<String, dynamic> ? decoded : null;
      }
      if (raw is List<int>) {
        final decoded = jsonDecode(utf8.decode(raw));
        return decoded is Map<String, dynamic> ? decoded : null;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  ParentMessageRealtimeEventType _toEventType(String eventName) {
    switch (eventName) {
      case 'message.thread.message':
        return ParentMessageRealtimeEventType.threadMessage;
      case 'message.thread.read':
        return ParentMessageRealtimeEventType.threadRead;
      default:
        return ParentMessageRealtimeEventType.unknown;
    }
  }
}
