import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../features/auth/application/parent_session_controller.dart';
import '../dashboard/application/parent_dashboard_notifier.dart';
import '../dashboard/data/parent_dashboard_repository.dart';
import '../debug/presentation/device_tokens_debug_page.dart';
import '../shared/presentation/parent_page_components.dart';
import '../updates/domain/parent_update.dart';
import '../updates/presentation/widgets/update_list_tile.dart';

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
    final focus = _buildFocusItem(child, summary);

    return RefreshIndicator(
      onRefresh: () =>
          context.read<ParentDashboardNotifier>().load(force: true),
      child: Stack(
        children: [
          const Positioned.fill(child: _DashboardBackground()),
          CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── Hero header ───────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: _HeroHeader(
                  firstName: firstName,
                  schoolName: (session.user?.schoolName ?? '').trim(),
                  dateLabel: _formatToday(DateTime.now()),
                  academicYear: summary?.academicYear ?? '',
                  unreadAlerts: summary?.unreadNotificationsCount ?? 0,
                  pendingRequests: summary?.pendingRequestsCount ?? 0,
                  childrenCount: dashboard.children.length,
                ),
              ),

              SliverToBoxAdapter(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppLayout.maxContentWidth,
                    ),
                    child: Padding(
                      padding: AppSpacing.page.copyWith(bottom: 0),
                      child: Column(
                        children: [
                          _TodayFocusCard(
                            title: focus.title,
                            message: focus.message,
                            actionLabel: focus.actionLabel,
                            icon: focus.icon,
                            accent: focus.accent,
                            onAction: () => context.go(focus.route),
                          ),
                          const SizedBox(height: AppSpacing.md),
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
                            const SizedBox(height: AppSpacing.sm),
                          ],

                          // ── Student card ──────────────────────────────────────────
                          _StudentOverviewCard(
                            child: child,
                            recommendation: _buildRecommendation(child),
                          ),
                          const SizedBox(height: AppSpacing.sm),

                          // ── Quick-action grid ─────────────────────────────────────
                          _QuickActionsGrid(
                            unreadUpdates: summary?.unreadNotificationsCount ?? 0,
                            pendingRequests: summary?.pendingRequestsCount ?? 0,
                            onOpenAcademics: () => context.go(
                              '/academics?childId=${Uri.encodeComponent(child.id)}',
                            ),
                            onOpenCalendar: () => context.go('/calendar'),
                            onOpenUpdates: () => context.go('/updates'),
                            onOpenRequests: () => context.go('/requests'),
                            onOpenMessages: () => context.go('/messages'),
                            onOpenDeviceDebug: kDebugMode
                                ? () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const DeviceTokensDebugPage(),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.sm),

                          // ── Recent updates ────────────────────────────────────────
                          _RecentUpdatesCard(
                            alerts: child.recentAlerts,
                            onSeeAll: () => context.go('/updates'),
                            theme: theme,
                            childName: child.name,
                            childGrade: child.grade,
                            childSection: child.section,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _buildRecommendation(ParentDashboardChild child) {
    if ((child.attendanceRate ?? 0) < 85) {
      return 'Prioritize on-time attendance this week to improve consistency.';
    }
    if (child.pendingRequestsCount > 0) {
      return 'Review pending attendance requests to keep records current.';
    }
    if (child.recentAlerts.isNotEmpty) {
      return 'Open the Updates tab and review this week\'s latest communication.';
    }
    return 'Everything looks steady. Continue checking updates each school day.';
  }

  _DashboardFocus _buildFocusItem(
    ParentDashboardChild child,
    ParentDashboardSummary? summary,
  ) {
    final unread = summary?.unreadNotificationsCount ?? 0;
    final pending = summary?.pendingRequestsCount ?? 0;
    final attendance = child.attendanceRate ?? 0;

    if (unread > 0) {
      return _DashboardFocus(
        title: 'Focus for today',
        message: 'You have $unread unread update${unread == 1 ? '' : 's'}.',
        actionLabel: 'Review updates',
        icon: Icons.mark_email_unread_rounded,
        accent: AppColors.brandBlue,
        route: '/updates',
      );
    }
    if (pending > 0) {
      return _DashboardFocus(
        title: 'Action needed',
        message:
            '$pending attendance request${pending == 1 ? '' : 's'} waiting for review.',
        actionLabel: 'Open requests',
        icon: Icons.fact_check_outlined,
        accent: AppColors.statusPending,
        route: '/requests',
      );
    }
    if (attendance > 0 && attendance < 85) {
      return _DashboardFocus(
        title: 'Attendance alert',
        message:
            '${child.name} is at ${attendance.toStringAsFixed(0)}% attendance. Plan a consistency check this week.',
        actionLabel: 'View attendance',
        icon: Icons.warning_amber_rounded,
        accent: AppColors.attendanceLow,
        route: '/attendance-summary',
      );
    }
    return _DashboardFocus(
      title: 'All clear',
      message: 'No urgent items. Keep up the strong routine this week.',
      actionLabel: 'Open academics',
      icon: Icons.verified_rounded,
      accent: AppColors.attendanceGood,
      route: '/academics?childId=${Uri.encodeComponent(child.id)}',
    );
  }
}

class _DashboardFocus {
  const _DashboardFocus({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.icon,
    required this.accent,
    required this.route,
  });

  final String title;
  final String message;
  final String actionLabel;
  final IconData icon;
  final Color accent;
  final String route;
}

class _DashboardBackground extends StatelessWidget {
  const _DashboardBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.brandBlueLight.withValues(alpha: 0.05),
              Colors.transparent,
              AppColors.typeAttendance.withValues(alpha: 0.04),
            ],
            stops: const [0.0, 0.45, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 170,
              left: -90,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandBlue.withValues(alpha: 0.05),
                ),
              ),
            ),
            Positioned(
              top: 420,
              right: -70,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.typeAnnouncement.withValues(alpha: 0.05),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayFocusCard extends StatelessWidget {
  const _TodayFocusCard({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.icon,
    required this.accent,
    required this.onAction,
  });

  final String title;
  final String message;
  final String actionLabel;
  final IconData icon;
  final Color accent;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.13),
            accent.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    message,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero header
// ─────────────────────────────────────────────────────────────────────────────

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.firstName,
    required this.schoolName,
    required this.dateLabel,
    required this.academicYear,
    required this.unreadAlerts,
    required this.pendingRequests,
    required this.childrenCount,
  });

  final String firstName;
  final String schoolName;
  final String dateLabel;
  final String academicYear;
  final int unreadAlerts;
  final int pendingRequests;
  final int childrenCount;

  String get _greetingEmoji {
    final hour = DateTime.now().hour;
    if (hour < 12) return '🌅';
    if (hour < 18) return '☀️';
    return '🌙';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.brandBlueDark,
            AppColors.brandBlue,
            AppColors.brandBlueLight,
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Decorative circle
          Positioned(
            top: -30,
            right: -30,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting + date
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_greetingEmoji  Good ${_greetOf()}, $firstName',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dateLabel,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                          ),
                          if (schoolName.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.school_outlined,
                                  size: 14,
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    schoolName,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withValues(alpha: 0.88),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (academicYear.trim().isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          academicYear,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                // Stats row — inside header
                Row(
                  children: [
                    _HeroStat(
                      icon: Icons.notifications_outlined,
                      label: 'Unread',
                      value: '$unreadAlerts',
                      accent: unreadAlerts > 0
                          ? Colors.amber.shade300
                          : Colors.white.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 10),
                    _HeroStat(
                      icon: Icons.fact_check_outlined,
                      label: 'Pending',
                      value: '$pendingRequests',
                      accent: pendingRequests > 0
                          ? AppColors.criticalBorder
                          : Colors.white.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 10),
                    _HeroStat(
                      icon: Icons.groups_2_outlined,
                      label: 'Children',
                      value: '$childrenCount',
                      accent: Colors.white.withValues(alpha: 0.7),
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

  String _greetOf() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 18) return 'afternoon';
    return 'evening';
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: accent),
                const SizedBox(width: 6),
                Text(
                  value,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.82),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dashboard Summary Strip (Stats)
// ────────────────────────────────────────────────────────── ───────────────────

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.highlight,
    required this.highlightColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool highlight;
  final Color highlightColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: highlight
                ? highlightColor.withValues(alpha: 0.3)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
            width: highlight ? 1.5 : 1,
          ),
          boxShadow: [
            if (highlight)
              BoxShadow(
                color: highlightColor.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: highlight
                      ? highlightColor
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: highlight
                        ? highlightColor
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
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
// Student overview card with circular attendance arc
// ─────────────────────────────────────────────────────────────────────────────

class _StudentOverviewCard extends StatelessWidget {
  const _StudentOverviewCard({
    required this.child,
    required this.recommendation,
  });

  final ParentDashboardChild child;
  final String recommendation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final attendance = child.attendanceRate;
    final progress = attendance == null
        ? 0.0
        : (attendance / 100).clamp(0.0, 1.0);
    final attendanceColor = attendance == null
        ? theme.colorScheme.onSurfaceVariant
        : AppColors.forAttendanceRate(attendance);

    final classLine = [
      child.grade,
      child.section,
      child.className,
    ].where((part) => part.trim().isNotEmpty).join(' · ');

    final initials = _getInitials(child.name);

    return Card(
      elevation: 0, // flatter look
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      if (classLine.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          classLine,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Attendance Arc (Mini)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: CustomPaint(
                        painter: _ArcPainter(
                          progress: progress,
                          color: attendanceColor,
                          trackColor: theme.colorScheme.surfaceContainerHighest,
                          strokeWidth: 5,
                        ),
                        child: Center(
                          child: Text(
                            attendance?.round().toString() ?? '--',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: attendanceColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Attendance',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Insight / Recommendation
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.4,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.tips_and_updates_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      recommendation,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final nameParts = name
        .trim()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .toList();
    if (nameParts.isEmpty) return '?';
    if (nameParts.length >= 2) {
      return '${nameParts.first[0]}${nameParts.last[0]}'.toUpperCase();
    }
    return nameParts.first[0].toUpperCase();
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    this.strokeWidth = 8.0,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    const startAngle = -math.pi / 2;

    // Track
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      2 * math.pi,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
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
  bool shouldRepaint(_ArcPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}

// ─────────────────────────────────────────────────────────────────────────────
// Quick actions — 2 × 2 icon grid
// ─────────────────────────────────────────────────────────────────────────────

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({
    required this.unreadUpdates,
    required this.pendingRequests,
    required this.onOpenAcademics,
    required this.onOpenCalendar,
    required this.onOpenUpdates,
    required this.onOpenRequests,
    required this.onOpenMessages,
    this.onOpenDeviceDebug,
  });

  final int unreadUpdates;
  final int pendingRequests;
  final VoidCallback onOpenAcademics;
  final VoidCallback onOpenCalendar;
  final VoidCallback onOpenUpdates;
  final VoidCallback onOpenRequests;
  final VoidCallback onOpenMessages;
  final VoidCallback? onOpenDeviceDebug;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = <_QuickActionItem>[
      _QuickActionItem(
        icon: Icons.fact_check_rounded,
        label: 'Requests',
        helper: pendingRequests > 0
            ? '$pendingRequests awaiting review'
            : 'No pending requests',
        badge: pendingRequests > 0 ? '$pendingRequests' : null,
        color: AppColors.quickActionRequests,
        onTap: onOpenRequests,
      ),
      _QuickActionItem(
        icon: Icons.notifications_rounded,
        label: 'Updates',
        helper: unreadUpdates > 0
            ? '$unreadUpdates unread update${unreadUpdates == 1 ? '' : 's'}'
            : 'Latest school notices',
        badge: unreadUpdates > 0 ? '$unreadUpdates' : null,
        color: AppColors.quickActionUpdates,
        onTap: onOpenUpdates,
      ),
      _QuickActionItem(
        icon: Icons.auto_graph_rounded,
        label: 'Academics',
        helper: 'Progress and performance',
        color: AppColors.quickActionAcademics,
        onTap: onOpenAcademics,
      ),
      _QuickActionItem(
        icon: Icons.calendar_month_rounded,
        label: 'Calendar',
        helper: 'School events and holidays',
        color: AppColors.typeReport,
        onTap: onOpenCalendar,
      ),
      _QuickActionItem(
        icon: Icons.chat_bubble_outline_rounded,
        label: 'Messages',
        helper: 'Chat with teachers',
        color: AppColors.quickActionMessages,
        onTap: onOpenMessages,
      ),
      if (kDebugMode && onOpenDeviceDebug != null)
        _QuickActionItem(
          icon: Icons.bug_report_outlined,
          label: 'Push Debug',
          helper: 'Inspect device tokens',
          color: AppColors.quickActionUpdates,
          onTap: onOpenDeviceDebug!,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final tileWidth = (constraints.maxWidth - AppSpacing.sm) / 2;
            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: items
                  .map(
                    (item) => SizedBox(
                      width: tileWidth,
                      child: _ActionTile(
                        icon: item.icon,
                        label: item.label,
                        helper: item.helper,
                        badge: item.badge,
                        color: item.color,
                        onTap: item.onTap,
                      ),
                    ),
                  )
                  .toList(growable: false),
            );
          },
        ),
      ],
    );
  }
}

class _QuickActionItem {
  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.helper,
    required this.color,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final String helper;
  final String? badge;
  final Color color;
  final VoidCallback onTap;
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.helper,
    required this.color,
    this.badge,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String helper;
  final Color color;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDisabled = onTap == null;
    return Material(
      color: isDisabled
          ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
          : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDisabled
                  ? theme.colorScheme.outlineVariant.withValues(alpha: 0.3)
                  : color.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isDisabled
                      ? theme.colorScheme.surfaceContainerHighest
                      : color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isDisabled
                      ? theme.colorScheme.onSurfaceVariant
                      : color,
                ),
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
                            label,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isDisabled
                                  ? theme.colorScheme.onSurfaceVariant
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if ((badge ?? '').isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              badge!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w700,
                                fontSize: 10,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      helper,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        height: 1.2,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Recent updates card
// ─────────────────────────────────────────────────────────────────────────────

class _RecentUpdatesCard extends StatelessWidget {
  const _RecentUpdatesCard({
    required this.alerts,
    required this.onSeeAll,
    required this.theme,
    required this.childName,
    required this.childGrade,
    required this.childSection,
  });

  final List<ParentDashboardAlert> alerts;
  final VoidCallback onSeeAll;
  final ThemeData theme;
  final String childName;
  final String childGrade;
  final String childSection;

  ParentUpdate _toParentUpdate(ParentDashboardAlert alert) {
    final subject = alert.title.trim().isEmpty ? 'Update' : alert.title.trim();
    return ParentUpdate(
      id: alert.id,
      childId: '',
      childName: childName,
      childGrade: childGrade,
      childSection: childSection,
      type: alert.type,
      subject: subject,
      preview: alert.message,
      message: alert.message,
      htmlContent: '',
      hasHtmlContent: false,
      isRead: alert.isRead,
      createdAt: alert.createdAt,
      sentVia: const <String>[],
      deliveryStatus: 'delivered',
    );
  }

  @override
  Widget build(BuildContext context) {
    final sortedAlerts = [...alerts]
      ..sort((left, right) {
        final leftTime = left.createdAt?.millisecondsSinceEpoch ?? 0;
        final rightTime = right.createdAt?.millisecondsSinceEpoch ?? 0;
        return rightTime.compareTo(leftTime);
      });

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
              ...sortedAlerts.take(3).map((alert) {
                final update = _toParentUpdate(alert);
                return UpdateListTile(
                  update: update,
                  onTap: onSeeAll,
                );
              }),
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
                _shimmer(theme, height: 88, radius: 16),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _shimmer(theme, height: 88, radius: 16)),
                    const SizedBox(width: 10),
                    Expanded(child: _shimmer(theme, height: 88, radius: 16)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _shimmer(theme, height: 88, radius: 16)),
                    const SizedBox(width: 10),
                    Expanded(child: _shimmer(theme, height: 88, radius: 16)),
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
// ───────────────────────────────────────────────────────────────st──────────────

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
