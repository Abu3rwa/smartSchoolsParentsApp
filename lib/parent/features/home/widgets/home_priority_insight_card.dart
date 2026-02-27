import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';

enum HomeInsightSeverity { info, warning, critical }

enum HomeInsightActionType { none, requests, updates, messages }

class HomePriorityInsight {
  const HomePriorityInsight({
    required this.title,
    required this.message,
    required this.severity,
    this.primaryActionLabel,
    this.actionType = HomeInsightActionType.none,
  });

  final String title;
  final String message;
  final HomeInsightSeverity severity;
  final String? primaryActionLabel;
  final HomeInsightActionType actionType;
}

class HomePriorityInsightCard extends StatelessWidget {
  const HomePriorityInsightCard({
    super.key,
    required this.insight,
    this.onPrimaryAction,
  });

  final HomePriorityInsight insight;
  final VoidCallback? onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = _palette(theme, insight.severity);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: palette.iconContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              palette.icon,
              color: palette.iconColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: palette.titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  insight.message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if ((insight.primaryActionLabel ?? '').trim().isNotEmpty &&
                    onPrimaryAction != null) ...[
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: onPrimaryAction,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(insight.primaryActionLabel!),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      backgroundColor: palette.buttonColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  _InsightPalette _palette(ThemeData theme, HomeInsightSeverity severity) {
    switch (severity) {
      case HomeInsightSeverity.warning:
        return _InsightPalette(
          background: AppColors.warningSurface,
          border: AppColors.warningBorder,
          iconContainer: AppColors.warningSoft,
          iconColor: AppColors.statusPending,
          icon: Icons.warning_amber_rounded,
          titleColor: AppColors.warningText,
          buttonColor: AppColors.statusPending,
        );
      case HomeInsightSeverity.critical:
        return _InsightPalette(
          background: AppColors.criticalSurface,
          border: AppColors.criticalBorder,
          iconContainer: AppColors.criticalSoft,
          iconColor: AppColors.statusRejected,
          icon: Icons.error_outline_rounded,
          titleColor: AppColors.criticalText,
          buttonColor: AppColors.statusRejected,
        );
      case HomeInsightSeverity.info:
        return _InsightPalette(
          background: theme.colorScheme.primary.withValues(alpha: 0.08),
          border: theme.colorScheme.primary.withValues(alpha: 0.2),
          iconContainer: theme.colorScheme.primary.withValues(alpha: 0.15),
          iconColor: theme.colorScheme.primary,
          icon: Icons.info_outline_rounded,
          titleColor: theme.colorScheme.primary,
          buttonColor: theme.colorScheme.primary,
        );
    }
  }
}

class _InsightPalette {
  const _InsightPalette({
    required this.background,
    required this.border,
    required this.iconContainer,
    required this.iconColor,
    required this.icon,
    required this.titleColor,
    required this.buttonColor,
  });

  final Color background;
  final Color border;
  final Color iconContainer;
  final Color iconColor;
  final IconData icon;
  final Color titleColor;
  final Color buttonColor;
}
