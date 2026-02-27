import 'package:flutter/material.dart';

import '../../../../theme/app_spacing.dart';
import '../../domain/parent_message.dart';

class ThreadHeader extends StatelessWidget {
  const ThreadHeader({
    super.key,
    required this.detail,
  });

  final ParentMessageThreadDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSpacing.md, 14, AppSpacing.md, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            detail.subject,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (detail.participantsLabel.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              detail.participantsLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
