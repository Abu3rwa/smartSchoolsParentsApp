import 'package:flutter/material.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_colors.dart';

class HomeDashboardSummaryStrip extends StatelessWidget {
  const HomeDashboardSummaryStrip({
    super.key,
    required this.unreadAlerts,
    required this.pendingRequests,
    required this.childrenCount,
  });

  final int unreadAlerts;
  final int pendingRequests;
  final int childrenCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetric(
              icon: Icons.mark_email_unread_rounded,
              label: context.tr('Unread'),
              value: unreadAlerts.toString(),
              color: unreadAlerts > 0 ? AppColors.typeReport : theme.colorScheme.onSurface,
            ),
          ),
          _divider(theme),
          Expanded(
            child: _SummaryMetric(
              icon: Icons.pending_actions_rounded,
              label: context.tr('Pending'),
              value: pendingRequests.toString(),
              color: pendingRequests > 0
                  ? AppColors.statusPending
                  : theme.colorScheme.onSurface,
            ),
          ),
          _divider(theme),
          Expanded(
            child: _SummaryMetric(
              icon: Icons.groups_2_rounded,
              label: context.tr('Children'),
              value: childrenCount.toString(),
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(ThemeData theme) {
    return Container(
      width: 1,
      height: 44,
      color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: context.tr(
        '{label}: {value}',
        args: <String, String>{'label': label, 'value': value},
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
