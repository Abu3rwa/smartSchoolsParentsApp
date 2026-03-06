import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../shared/presentation/parent_page_components.dart';
import '../../domain/parent_update.dart';

class UpdateDetailsHeaderCard extends StatelessWidget {
  const UpdateDetailsHeaderCard({
    super.key,
    required this.update,
    required this.typeColor,
  });

  final ParentUpdate update;
  final Color typeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final childName = update.childName.trim().isEmpty
        ? 'Student'
        : update.childName.trim();
    final childLabel = [
      childName,
      if (update.childGrade.trim().isNotEmpty) update.childGrade.trim(),
      if (update.childSection.trim().isNotEmpty) update.childSection.trim(),
    ].join(' · ');
    final subject = update.subject.trim().isEmpty
        ? _updateTypeLabel(update.type)
        : update.subject.trim();
    final createdAtLabel = _friendlyDateLabel(update.createdAt);
    final normalizedDeliveryStatus = update.deliveryStatus.trim().toLowerCase();
    final deliveryStatus = normalizedDeliveryStatus.isEmpty
        ? 'Delivered'
        : _titleCase(update.deliveryStatus);
    final deliveryColor = normalizedDeliveryStatus == 'failed'
        ? theme.colorScheme.error
        : theme.colorScheme.primary;
    final showDeliveryStatusPill =
        !(update.isRead && normalizedDeliveryStatus == 'read');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      margin: const EdgeInsets.only(bottom: AppSpacing.sm, top: AppSpacing.sm),
      // margin: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.brandBlue,
            AppColors.brandBlue.withValues(alpha: 0.8),
            AppColors.brandBlue.withValues(alpha: 0.6),
            AppColors.brandBlue.withValues(alpha: 0.4),
            AppColors.brandBlue.withValues(alpha: 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: typeColor.withValues(alpha: 0.24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: theme.colorScheme.onSurface,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  childLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusPill(
                      label: update.isRead ? 'Read' : 'New',
                      color: update.isRead
                          ? theme.colorScheme.primary
                          : typeColor,
                    ),
                    if (showDeliveryStatusPill)
                      StatusPill(label: deliveryStatus, color: deliveryColor),
                    if (createdAtLabel.isNotEmpty)
                      StatusPill(
                        label: createdAtLabel,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _updateTypeLabel(String type) {
  switch (type) {
    case 'grade_update':
      return 'Grade Update';
    case 'attendance':
      return 'Attendance';
    case 'announcement':
      return 'Announcement';
    case 'daily_report':
      return 'Daily Report';
    case 'monthly_report':
      return 'Monthly Report';
    case 'ai_report':
      return 'AI Report';
    case 'daily_classwork_update':
      return 'Classwork';
    case 'homework_posted':
    case 'assignment_posted':
      return 'Homework Posted';
    case 'homework_due_reminder':
      return 'Homework Due';
    case 'homework_graded':
    case 'assignment_graded':
      return 'Homework Graded';
    case 'attendance_request':
      return 'Request Update';
    case 'attendance_request_status':
      return 'Request Status';
    default:
      return 'School Update';
  }
}

IconData _updateTypeIcon(String type) {
  switch (type) {
    case 'grade_update':
      return Icons.grade_outlined;
    case 'attendance':
      return Icons.how_to_reg_outlined;
    case 'announcement':
      return Icons.campaign_outlined;
    case 'daily_report':
      return Icons.today_outlined;
    case 'monthly_report':
      return Icons.calendar_month_outlined;
    case 'ai_report':
      return Icons.auto_awesome_outlined;
    case 'daily_classwork_update':
      return Icons.assignment_outlined;
    case 'homework_posted':
    case 'assignment_posted':
      return Icons.assignment_rounded;
    case 'homework_due_reminder':
      return Icons.event_note_outlined;
    case 'homework_graded':
    case 'assignment_graded':
      return Icons.assignment_turned_in_outlined;
    case 'attendance_request':
    case 'attendance_request_status':
      return Icons.fact_check_outlined;
    default:
      return Icons.notifications_outlined;
  }
}

String _friendlyDateLabel(DateTime? date) {
  if (date == null) return '';
  final local = date.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final selected = DateTime(local.year, local.month, local.day);
  final timeLabel =
      "${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}";

  if (selected == today) return 'Today $timeLabel';
  if (selected == today.subtract(const Duration(days: 1))) {
    return 'Yesterday $timeLabel';
  }
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d $timeLabel';
}

String _titleCase(String value) {
  if (value.trim().isEmpty) return value;
  final normalized = value.trim().replaceAll('_', ' ');
  return normalized
      .split(' ')
      .where((part) => part.isNotEmpty)
      .map((part) {
        if (part.length == 1) return part.toUpperCase();
        return '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}';
      })
      .join(' ');
}
