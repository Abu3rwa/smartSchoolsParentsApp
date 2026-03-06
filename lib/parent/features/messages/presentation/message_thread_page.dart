import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_spacing.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../application/parent_messages_notifier.dart';
import '../domain/parent_message.dart';
import 'widgets/message_bubble.dart';
import 'widgets/thread_header.dart';

class MessageThreadPage extends StatefulWidget {
  const MessageThreadPage({super.key, required this.threadId});

  final String threadId;

  @override
  State<MessageThreadPage> createState() => _MessageThreadPageState();
}

class _MessageThreadPageState extends State<MessageThreadPage> with WidgetsBindingObserver {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _refreshTimer;
  int _lastMessageCount = 0;
  bool _backgroundSyncing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitial());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startRefreshLoop();
      if (mounted) {
        context.read<ParentMessagesNotifier>().loadThread(widget.threadId, force: true);
      }
      return;
    }
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _refreshTimer?.cancel();
    }
  }

  Future<void> _loadInitial() async {
    final notifier = context.read<ParentMessagesNotifier>();
    await notifier.loadThread(widget.threadId, force: true);
    await notifier.markThreadRead(widget.threadId);
    _lastMessageCount = notifier.threadById(widget.threadId)?.messages.length ?? 0;
    _scrollToBottom(jump: true);
    _startRefreshLoop();
  }

  void _startRefreshLoop() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      if (_backgroundSyncing) return;
      final notifier = context.read<ParentMessagesNotifier>();
      _backgroundSyncing = true;
      notifier
          .loadThread(widget.threadId, force: true)
          .then((_) => notifier.markThreadRead(widget.threadId))
          .whenComplete(() => _backgroundSyncing = false);
    });
  }

  Future<void> _sendReply() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final notifier = context.read<ParentMessagesNotifier>();
    try {
      await notifier.sendReply(threadId: widget.threadId, body: text);
      _controller.clear();
      await notifier.loadThread(widget.threadId, force: true);
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  void _scrollToBottom({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (jump) {
        _scrollController.jumpTo(target);
      } else {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notifier = context.watch<ParentMessagesNotifier>();
    final detail = notifier.threadById(widget.threadId);
    final isLoading = notifier.isThreadLoading(widget.threadId);
    final isSending = notifier.isSendingReply(widget.threadId);
    final error = notifier.threadErrorFor(widget.threadId);

    if (detail == null && isLoading) {
      return ParentStateView.loading(message: context.tr('Loading conversation...'));
    }

    if (detail == null && (error ?? '').isNotEmpty) {
      return ParentStateView.error(
        title: context.tr('Could not load conversation'),
        subtitle: error!,
        icon: Icons.chat_bubble_outline_rounded,
        onRetry: () => context.read<ParentMessagesNotifier>().loadThread(
          widget.threadId,
          force: true,
        ),
      );
    }

    if (detail == null) {
      return const SizedBox.shrink();
    }
    _syncIncomingMessages(detail);

    return Column(
      children: [
        ThreadHeader(detail: detail),
        if ((error ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              6,
              AppSpacing.md,
              0,
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 14, color: theme.colorScheme.error),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    error!,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: detail.messages.isEmpty
              ? Center(
                  child: Text(
                    context.tr('No messages yet'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  itemCount: detail.messages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (context, index) => MessageBubble(
                    message: detail.messages[index],
                  ),
                ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: context.tr('Type your reply...'),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: isSending ? null : _sendReply,
                child: isSending
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _syncIncomingMessages(ParentMessageThreadDetail detail) {
    final nextCount = detail.messages.length;
    if (nextCount <= _lastMessageCount) {
      _lastMessageCount = nextCount;
      return;
    }
    final shouldStickToBottom = !_scrollController.hasClients ||
        (_scrollController.position.maxScrollExtent - _scrollController.position.pixels) < 120;
    _lastMessageCount = nextCount;
    if (shouldStickToBottom) {
      _scrollToBottom();
    }
    unawaited(context.read<ParentMessagesNotifier>().markThreadRead(widget.threadId));
  }
}
