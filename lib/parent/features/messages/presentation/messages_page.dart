import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_spacing.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../application/parent_messages_notifier.dart';
import 'widgets/compose_teacher_message_sheet.dart';
import 'widgets/messages_states.dart';
import 'widgets/thread_tile.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  Timer? _refreshTimer;
  String? _lastComposeIntent;

  Widget _wrapContent(Widget child) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.maxContentWidth),
        child: child,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = context.read<ParentMessagesNotifier>();
      if (!notifier.hasLoaded) {
        notifier.load();
      }
    });
    _startAutoRefresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startAutoRefresh();
      if (mounted) {
        context.read<ParentMessagesNotifier>().refresh();
      }
      return;
    }
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _refreshTimer?.cancel();
    }
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!mounted) return;
      final notifier = context.read<ParentMessagesNotifier>();
      if (!notifier.isLoading && !notifier.isLoadingMore) {
        notifier.refresh();
      }
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 180;
    if (_scrollController.position.pixels >= threshold) {
      context.read<ParentMessagesNotifier>().loadMore();
    }
  }

  Future<void> _openComposeSheet() async {
    final threadId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const ComposeTeacherMessageSheet(),
    );

    if (!mounted || threadId == null || threadId.trim().isEmpty) return;
    context.push('/messages/$threadId');
  }

  void _handleComposeIntentFromQuery() {
    final state = GoRouterState.of(context);
    final compose = state.uri.queryParameters['compose'];
    if (compose != '1') {
      _lastComposeIntent = null;
      return;
    }

    final signature = state.uri.toString();
    if (_lastComposeIntent == signature) return;
    _lastComposeIntent = signature;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _openComposeSheet();
      if (!mounted) return;
      context.go('/messages');
    });
  }

  @override
  Widget build(BuildContext context) {
    _handleComposeIntentFromQuery();
    final notifier = context.watch<ParentMessagesNotifier>();
    final threads = notifier.threads;

    if (notifier.isLoading && threads.isEmpty) {
      return ParentStateView.loading(message: context.tr('Loading messages...'));
    }

    if ((notifier.error ?? '').isNotEmpty && threads.isEmpty) {
      return MessagesError(
        message: notifier.error!,
        onRetry: () => context.read<ParentMessagesNotifier>().load(force: true),
      );
    }

    if (threads.isEmpty) {
      return MessagesEmpty(
        onRefresh: () => context.read<ParentMessagesNotifier>().refresh(),
        onCompose: _openComposeSheet,
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<ParentMessagesNotifier>().refresh(),
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: _wrapContent(
                ParentHeroBanner(
                  title: notifier.unreadCount > 0
                      ? context.tr(
                          '{count} unread messages',
                          args: <String, String>{
                            'count': '${notifier.unreadCount}',
                          },
                        )
                      : context.tr('All caught up'),
                  subtitle: context.tr('Messages from teachers and school staff'),
                  icon: Icons.chat_bubble_outline_rounded,
                  trailing: FilledButton.tonalIcon(
                    onPressed: _openComposeSheet,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(context.tr('New')),
                    style: FilledButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              0,
            ),
            sliver: SliverList.separated(
              itemCount: threads.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final thread = threads[index];
                return _wrapContent(
                  ThreadTile(
                    thread: thread,
                    onTap: () => context.push('/messages/${thread.id}'),
                  ),
                );
              },
            ),
          ),
          if (notifier.isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }
}
