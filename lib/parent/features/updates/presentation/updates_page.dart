import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_spacing.dart';
import '../../dashboard/application/parent_dashboard_notifier.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../application/updates_notifier.dart';
import '../domain/parent_update.dart';
import 'widgets/update_list_tile.dart';

class UpdatesPage extends StatefulWidget {
  const UpdatesPage({super.key});

  @override
  State<UpdatesPage> createState() => _UpdatesPageState();
}

class _UpdatesPageState extends State<UpdatesPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UpdatesNotifier>().load();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 200;
    if (_scrollController.position.pixels >= threshold) {
      context.read<UpdatesNotifier>().loadMore();
    }
  }

  Future<void> _openUpdate(String id) async {
    final updatesNotifier = context.read<UpdatesNotifier>();
    try {
      final marked = await updatesNotifier.markAsRead(id);
      if (marked && mounted) {
        await context.read<ParentDashboardNotifier>().load(force: true);
      }
    } catch (_) {}
    if (!mounted) return;
    context.push('/updates/$id');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notifier = context.watch<UpdatesNotifier>();
    final updates = notifier.updates;

    // Sort updates by date (newest first)
    final sortedUpdates = [...updates]
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });

    if (notifier.isLoading && updates.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if ((notifier.error ?? '').isNotEmpty && updates.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(context.tr('Could not load updates')),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => context.read<UpdatesNotifier>().load(force: true),
              child: Text(context.tr('Retry')),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<UpdatesNotifier>().refresh(),
      child: sortedUpdates.isEmpty
          ? _buildEmptyState(theme)
          : _buildUpdatesList(notifier, sortedUpdates),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      children: [
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_none,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                context.tr('No updates yet'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('Updates from teachers will appear here'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUpdatesList(UpdatesNotifier notifier, List<ParentUpdate> updates) {
    final showFooter = notifier.hasMore || notifier.isLoadingMore;
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      itemCount: updates.length + (showFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= updates.length) {
          if (!notifier.isLoadingMore) {
            return const SizedBox.shrink();
          }
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        final update = updates[index];
        return UpdateListTile(
          update: update,
          onTap: () => _openUpdate(update.id),
        );
      },
    );
  }
}
