import 'package:flutter/material.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_colors.dart';
import '../../dashboard/data/parent_dashboard_repository.dart';

class HomeRecentUpdatesCard extends StatelessWidget {
  const HomeRecentUpdatesCard({
    super.key,
    required this.alerts,
    required this.onSeeAll,
  });

  final List<ParentDashboardAlert> alerts;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sortedAlerts = [...alerts]
      ..sort((left, right) {
        final leftTime = left.createdAt?.millisecondsSinceEpoch ?? 0;
        final rightTime = right.createdAt?.millisecondsSinceEpoch ?? 0;
        return rightTime.compareTo(leftTime);
      });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  context.tr('Today'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onSeeAll,
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: Text(context.tr('See all')),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (sortedAlerts.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  context.tr('No new updates for this child right now.'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              ...sortedAlerts
                  .take(3)
                  .map((alert) => _UpdateRow(alert: alert)),
          ],
        ),
      ),
    );
  }
}

class _UpdateRow extends StatelessWidget {
  const _UpdateRow({required this.alert});

  final ParentDashboardAlert alert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = AppColors.forUpdateType(alert.type);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: alert.isRead ? theme.colorScheme.outlineVariant : accent,
            width: 3,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            alert.isRead ? Icons.drafts_outlined : Icons.campaign_outlined,
            size: 18,
            color: alert.isRead ? theme.colorScheme.onSurfaceVariant : accent,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (alert.message.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    alert.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (alert.createdAt != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    _relativeTime(context, alert.createdAt!),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!alert.isRead)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}

String _relativeTime(BuildContext context, DateTime date) {
  final now = DateTime.now();
  final diff = now.difference(date);
  if (diff.inMinutes < 1) return context.tr('Just now');
  if (diff.inMinutes < 60) {
    return context.tr(
      '{count}m ago',
      args: <String, String>{'count': '${diff.inMinutes}'},
    );
  }
  if (diff.inHours < 24) {
    return context.tr(
      '{count}h ago',
      args: <String, String>{'count': '${diff.inHours}'},
    );
  }
  return context.formatYyyyMmDd(date);
}
