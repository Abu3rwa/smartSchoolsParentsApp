import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../domain/parent_update.dart';

class UpdateListTile extends StatelessWidget {
  const UpdateListTile({
    super.key,
    required this.update,
    required this.onTap,
    this.bottomSpacing = 8,
  });

  final ParentUpdate update;
  final VoidCallback onTap;
  final double bottomSpacing;

  Color _getAccentColor(String type) {
    switch (type) {
      case 'ai_report':
        return AppColors.brandBlue;
      case 'daily_report':
      case 'monthly_report':
        return AppColors.typeAttendance;
      case 'grade_update':
        return AppColors.typeGrade;
      case 'attendance_request_status':
      case 'attendance_request':
        return AppColors.typeRequest;
      case 'announcement':
        return AppColors.typeAnnouncement;
      default:
        return AppColors.typeDefault;
    }
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'ai_report':
        return Icons.auto_awesome;
      case 'daily_report':
        return Icons.today;
      case 'monthly_report':
        return Icons.calendar_month;
      case 'grade_update':
        return Icons.grade;
      case 'daily_classwork_update':
        return Icons.assignment;
      case 'attendance_request_status':
        return Icons.fact_check;
      case 'attendance_request':
        return Icons.event_note;
      case 'attendance':
        return Icons.how_to_reg;
      case 'announcement':
        return Icons.campaign;
      default:
        return Icons.info;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${date.day}/${date.month}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = _getAccentColor(update.type);
    final icon = _getIcon(update.type);
    final isUnread = !update.isRead;
    final unreadMainColor = theme.colorScheme.primary;
    final cardColor = isUnread
        ? accent.withValues(alpha: 0.06)
        : theme.colorScheme.surface;
    final borderColor = isUnread
        ? accent.withValues(alpha: 0.45)
        : theme.colorScheme.outlineVariant.withValues(alpha: 0.3);
    final iconBgColor = isUnread
        ? accent.withValues(alpha: 0.18)
        : accent.withValues(alpha: 0.1);
    final titleColor = isUnread ? accent : theme.colorScheme.onSurface;
    final subject = update.subject.trim().isNotEmpty ? update.subject : 'Update';

    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: accent, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: update.isRead
                              ? FontWeight.w600
                              : FontWeight.w800,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        update.preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatDate(update.createdAt),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (isUnread) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: unreadMainColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'NEW',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: unreadMainColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
