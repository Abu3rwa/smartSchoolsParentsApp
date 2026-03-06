import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../theme/app_colors.dart';
import '../../features/auth/application/parent_session_controller.dart';
import '../academics/data/parent_academics_repository.dart';
import '../dashboard/application/parent_dashboard_notifier.dart';
import '../dashboard/data/parent_dashboard_repository.dart';
import 'widgets/home_collapsible_header.dart';
import 'widgets/home_quick_actions_grid.dart';

class ParentHomePage extends StatefulWidget {
  const ParentHomePage({super.key});

  @override
  State<ParentHomePage> createState() => _ParentHomePageState();
}

class _ParentHomePageState extends State<ParentHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ParentDashboardNotifier>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = context.watch<ParentSessionController>();
    final dashboard = context.watch<ParentDashboardNotifier>();
    final summary = dashboard.summary;
    final selectedChild = dashboard.selectedChild;
    final firstName = (session.user?.firstName ?? '').trim().isEmpty
        ? 'Parent'
        : session.user!.firstName;

    if (dashboard.isLoading && summary == null) {
      return _LoadingSkeleton(theme: theme);
    }

    if ((dashboard.error ?? '').isNotEmpty && summary == null) {
      return _StateCard(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load dashboard',
        message: dashboard.error!,
        actionLabel: 'Retry',
        onAction: () =>
            context.read<ParentDashboardNotifier>().load(force: true),
      );
    }

    if (dashboard.children.isEmpty) {
      return const _StateCard(
        icon: Icons.child_care_outlined,
        title: 'No linked children',
        message:
            'Ask school admin to verify your parent email in student records.',
      );
    }

    final child = selectedChild ?? dashboard.children.first;

    return RefreshIndicator(
      onRefresh: () =>
          context.read<ParentDashboardNotifier>().load(force: true),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // ── Collapsible hero header ────────────────────────────────────────
          SliverPersistentHeader(
            pinned: false,
            delegate: HomeCollapsibleHeaderDelegate(
              firstName: firstName,
              dateLabel: _formatToday(DateTime.now()),
              academicYear: summary?.academicYear ?? '',
              unreadAlerts: summary?.unreadNotificationsCount ?? 0,
              pendingRequests: summary?.pendingRequestsCount ?? 0,
              childrenCount: dashboard.children.length,
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                children: [
                  // ── Child picker ──────────────────────────────────────────
                  if (dashboard.children.length > 1) ...[
                    _ChildPicker(
                      items: dashboard.children,
                      selectedChildId: dashboard.selectedChildId,
                      onChanged: (value) {
                        if (value == null || value.isEmpty) return;
                        context.read<ParentDashboardNotifier>().selectChild(
                          value,
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                  ],

                  // ── Performance card (standards + overall) ───────────────────
                  _StudentOverviewCard(child: child),
                  const SizedBox(height: 14),

                  // ── Quick‑action grid ─────────────────────────────────────
                  HomeQuickActionsGrid(
                    actions: [
                      HomeQuickAction(
                        icon: Icons.fact_check_rounded,
                        label: 'Requests',
                        color: AppColors.quickActionRequests,
                        onTap: () => context.go('/requests'),
                      ),
                      HomeQuickAction(
                        icon: Icons.notifications_rounded,
                        label: 'Updates',
                        color: AppColors.quickActionUpdates,
                        onTap: () => context.go('/updates'),
                      ),
                      HomeQuickAction(
                        icon: Icons.calendar_month_rounded,
                        label: 'Calendar',
                        color: AppColors.quickActionTimetable,
                        onTap: () => context.go('/calendar'),
                      ),
                      HomeQuickAction(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'Messages',
                        color: AppColors.quickActionMessages,
                        onTap: () => context.go('/messages'),
                      ),
                      HomeQuickAction(
                        icon: Icons.school_rounded,
                        label: 'Academics',
                        color: AppColors.quickActionAcademics,
                        onTap: () => context.go('/academics'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── Recent updates ────────────────────────────────────────
                  _RecentUpdatesCard(
                    alerts: child.recentAlerts,
                    onSeeAll: () => context.go('/updates'),
                    theme: theme,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

}

// ─────────────────────────────────────────────────────────────────────────────
// Child picker
// ─────────────────────────────────────────────────────────────────────────────

class _ChildPicker extends StatelessWidget {
  const _ChildPicker({
    required this.items,
    required this.selectedChildId,
    required this.onChanged,
  });

  final List<ParentDashboardChild> items;
  final String? selectedChildId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: DropdownButtonFormField<String>(
          value: selectedChildId,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Viewing child',
            prefixIcon: const Icon(Icons.bedroom_child_rounded),
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.35,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
          items: items
              .map(
                (child) => DropdownMenuItem<String>(
                  value: child.id,
                  child: Text(child.name),
                ),
              )
              .toList(growable: false),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Performance card: attendance + overall performance (circular charts side by side)
// ─────────────────────────────────────────────────────────────────────────────

class _StudentOverviewCard extends StatelessWidget {
  const _StudentOverviewCard({required this.child});

  final ParentDashboardChild child;

  ({String from, String to}) _dateRange() {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month - 5, 1);
    final to = DateTime(now.year, now.month + 1, 0);
    final pad = (int n, int w) => n.toString().padLeft(w, '0');
    return (
      from: '${from.year}-${pad(from.month, 2)}-${pad(from.day, 2)}',
      to: '${to.year}-${pad(to.month, 2)}-${pad(to.day, 2)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final range = _dateRange();
    final repo = context.read<ParentAcademicsRepository>();

    final attendance = child.attendanceRate;
    final attendanceProgress = attendance == null
        ? 0.0
        : (attendance / 100).clamp(0.0, 1.0);

    return Card(
      child: InkWell(
        onTap: () => context.push(
          '/academics?childId=${Uri.encodeComponent(child.id)}',
        ),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: FutureBuilder<ParentAcademicStatsSummary>(
            future: repo.getAcademicStats(
              childId: child.id,
              from: range.from,
              to: range.to,
            ),
            builder: (context, snapshot) {
              final loading = snapshot.connectionState == ConnectionState.waiting;
              final data = snapshot.data;
              final hasGrades = data != null && data.subjects.isNotEmpty;
              final overall = hasGrades ? data.overallAverage : 0.0;
              final overallProgress = (overall / 100).clamp(0.0, 1.0);

              return Row(
                children: [
                  Expanded(
                    child: _CircularChart(
                      label: 'Attendance',
                      progress: attendanceProgress,
                      value: attendance != null
                          ? '${attendance.toStringAsFixed(0)}%'
                          : 'N/A',
                      color: attendance != null
                          ? AppColors.forAttendanceRate(attendance)
                          : theme.colorScheme.onSurfaceVariant,
                      trackColor: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _CircularChart(
                      label: 'Overall performance',
                      progress: loading ? 0.0 : overallProgress,
                      value: loading
                          ? '…'
                          : (hasGrades ? '${overall.toStringAsFixed(0)}%' : '—'),
                      color: hasGrades
                          ? AppColors.forScoreRate(overall)
                          : theme.colorScheme.onSurfaceVariant,
                      trackColor: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CircularChart extends StatelessWidget {
  const _CircularChart({
    required this.label,
    required this.progress,
    required this.value,
    required this.color,
    required this.trackColor,
  });

  final String label;
  final double progress;
  final String value;
  final Color color;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    const size = 100.0;
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _CircularChartPainter(
              progress: progress,
              color: color,
              trackColor: trackColor,
            ),
            child: Center(
              child: Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _CircularChartPainter extends CustomPainter {
  _CircularChartPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - strokeWidth / 2;
    const startAngle = -math.pi / 2;

    // Track circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    // Progress arc
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_CircularChartPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

// ─────────────────────────────────────────────────────────────────────────────
// Recent updates card
// ─────────────────────────────────────────────────────────────────────────────

class _RecentUpdatesCard extends StatelessWidget {
  const _RecentUpdatesCard({
    required this.alerts,
    required this.onSeeAll,
    required this.theme,
  });

  final List<ParentDashboardAlert> alerts;
  final VoidCallback onSeeAll;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Recent Updates',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                TextButton(onPressed: onSeeAll, child: const Text('See all')),
              ],
            ),
            const SizedBox(height: 4),
            if (alerts.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No recent updates for this child.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              ...alerts.map((alert) => _AlertRow(alert: alert, theme: theme)),
          ],
        ),
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.alert, required this.theme});

  final ParentDashboardAlert alert;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final dateLabel = alert.createdAt == null
        ? ''
        : _formatToday(alert.createdAt!);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: alert.isRead
                ? theme.colorScheme.outlineVariant
                : theme.colorScheme.primary,
            width: 3,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              alert.isRead
                  ? Icons.drafts_outlined
                  : Icons.mark_email_unread_rounded,
              size: 18,
              color: alert.isRead
                  ? theme.colorScheme.onSurfaceVariant
                  : theme.colorScheme.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          alert.title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!alert.isRead)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'New',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (alert.message.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      alert.message,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (dateLabel.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      dateLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// State card (error / empty)
// ─────────────────────────────────────────────────────────────────────────────

class _StateCard extends StatelessWidget {
  const _StateCard({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Loading skeleton
// ─────────────────────────────────────────────────────────────────────────────

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _shimmer(theme, height: 180, radius: 0, topRadius: 0),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _shimmer(theme, height: 180, radius: 20),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _shimmer(theme, height: 90, radius: 16)),
                    const SizedBox(width: 10),
                    Expanded(child: _shimmer(theme, height: 90, radius: 16)),
                    const SizedBox(width: 10),
                    Expanded(child: _shimmer(theme, height: 90, radius: 16)),
                    const SizedBox(width: 10),
                    Expanded(child: _shimmer(theme, height: 90, radius: 16)),
                  ],
                ),
                const SizedBox(height: 14),
                _shimmer(theme, height: 140, radius: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shimmer(
    ThemeData theme, {
    required double height,
    required double radius,
    double? topRadius,
  }) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: topRadius != null
            ? BorderRadius.only(
                topLeft: Radius.circular(topRadius),
                topRight: Radius.circular(topRadius),
                bottomLeft: Radius.circular(radius),
                bottomRight: Radius.circular(radius),
              )
            : BorderRadius.circular(radius),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Date helper
// ─────────────────────────────────────────────────────────────────────────────

String _formatToday(DateTime date) {
  const weekdays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}, ${date.year}';
}
