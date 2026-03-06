import 'package:flutter/material.dart';

import '../../../../localization/parent_localization.dart';
import '../../../../theme/app_spacing.dart';
import '../../../shared/presentation/parent_page_components.dart';

class MessagesError extends StatelessWidget {
  const MessagesError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ParentStateView.error(
      title: context.tr('Could not load messages'),
      subtitle: message,
      icon: Icons.chat_bubble_outline_rounded,
      onRetry: onRetry,
    );
  }
}

class MessagesEmpty extends StatelessWidget {
  const MessagesEmpty({
    super.key,
    required this.onRefresh,
    required this.onCompose,
  });

  final Future<void> Function() onRefresh;
  final Future<void> Function() onCompose;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.xxl),
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppLayout.maxStateCardWidth,
              ),
              child: ParentStateView.empty(
                title: context.tr('No conversations yet'),
                subtitle: context.tr(
                  'Messages from teachers and school staff will appear here.',
                ),
                icon: Icons.forum_outlined,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: FilledButton.icon(
              onPressed: () {
                onCompose();
              },
              icon: const Icon(Icons.edit_outlined),
              label: Text(context.tr('New message')),
            ),
          ),
        ],
      ),
    );
  }
}
