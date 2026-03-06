import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_colors.dart';
import '../../dashboard/data/parent_dashboard_repository.dart';

class HomeStudentStatusCard extends StatelessWidget {
  const HomeStudentStatusCard({
    super.key,
    required this.child,
    this.onViewRequests,
  });

  final ParentDashboardChild child;
  final VoidCallback? onViewRequests;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final attendance = (child.attendanceRate ?? 0).clamp(0.0, 100.0).toDouble();
    final attendanceColor = AppColors.forAttendanceRate(attendance);
    final initials = _initialsFor(child.name);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.14),
                  child: Text(
                    initials,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _classLabel(context, child),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (child.studentId.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          context.tr(
                            'Student ID: {id}',
                            args: <String, String>{'id': child.studentId},
                          ),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                RepaintBoundary(
                  child: _AttendanceRing(
                    percentage: attendance,
                    color: attendanceColor,
                    size: 94,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatusPill(
                  label: context.tr(
                    'Attendance {value}%',
                    args: <String, String>{
                      'value': attendance.toStringAsFixed(0),
                    },
                  ),
                  icon: Icons.insights_rounded,
                  color: attendanceColor,
                ),
                _StatusPill(
                  label: child.pendingRequestsCount == 0
                      ? context.tr('No pending requests')
                      : context.tr(
                          '{count} pending requests',
                          args: <String, String>{
                            'count': '${child.pendingRequestsCount}',
                          },
                        ),
                  icon: Icons.pending_actions_rounded,
                  color: child.pendingRequestsCount > 0
                      ? AppColors.statusPending
                      : AppColors.statusApproved,
                ),
              ],
            ),
            if (child.pendingRequestsCount > 0 && onViewRequests != null) ...[
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: onViewRequests,
                icon: const Icon(Icons.fact_check_outlined, size: 18),
                label: Text(context.tr('Review pending requests')),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  foregroundColor: AppColors.warningText,
                  backgroundColor: AppColors.warningSurface,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _classLabel(BuildContext context, ParentDashboardChild child) {
    final tokens = <String>[
      child.className.trim(),
      child.grade.trim(),
      child.section.trim().isEmpty
          ? ''
          : context.tr(
              'Section {section}',
              args: <String, String>{'section': child.section.trim()},
            ),
    ].where((token) => token.isNotEmpty).toList(growable: false);
    if (tokens.isEmpty) return context.tr('Class information unavailable');
    return tokens.join(' • ');
  }

  String _initialsFor(String value) {
    final parts = value
        .split(RegExp(r'\s+'))
        .where((part) => part.trim().isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _AttendanceRing extends StatelessWidget {
  const _AttendanceRing({
    required this.percentage,
    required this.color,
    required this.size,
  });

  final double percentage;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final progress = (percentage / 100).clamp(0.0, 1.0);
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _AttendanceArcPainter(
              progress: progress,
              color: color,
              trackColor: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
              strokeWidth: 8,
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${percentage.toStringAsFixed(0)}%',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                context.tr('Attendance'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttendanceArcPainter extends CustomPainter {
  _AttendanceArcPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    const startAngle = -math.pi / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, math.pi * 2, false, trackPaint);
    if (progress > 0) {
      canvas.drawArc(rect, startAngle, math.pi * 2 * progress, false, progressPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AttendanceArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
