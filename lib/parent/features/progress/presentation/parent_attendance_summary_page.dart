import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../dashboard/application/parent_dashboard_notifier.dart';
import '../../dashboard/data/parent_dashboard_repository.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../data/parent_progress_repository.dart';

class ParentAttendanceSummaryPage extends StatefulWidget {
  const ParentAttendanceSummaryPage({super.key, this.initialChildId});

  final String? initialChildId;

  @override
  State<ParentAttendanceSummaryPage> createState() =>
      _ParentAttendanceSummaryPageState();
}

class _ParentAttendanceSummaryPageState
    extends State<ParentAttendanceSummaryPage> {
  String? _selectedChildId;
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedChildId = widget.initialChildId;
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
  }

  String? _resolveChildId(
    List<ParentDashboardChild> children,
    String? fallback,
  ) {
    if (children.isEmpty) return null;
    if (_selectedChildId != null &&
        children.any((item) => item.id == _selectedChildId)) {
      return _selectedChildId;
    }
    if (widget.initialChildId != null &&
        children.any((item) => item.id == widget.initialChildId)) {
      return widget.initialChildId;
    }
    if (fallback != null && children.any((item) => item.id == fallback)) {
      return fallback;
    }
    return children.first.id;
  }

  DateTime get _monthStart =>
      DateTime(_selectedMonth.year, _selectedMonth.month, 1);
  DateTime get _monthEnd =>
      DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);
  bool get _canMoveForward {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month, 1);
    return _selectedMonth.isBefore(currentMonth);
  }

  String _toYyyyMmDd(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<ParentAttendanceSummary> _load(String childId) {
    return context.read<ParentProgressRepository>().getAttendanceSummary(
      childId: childId,
      from: _toYyyyMmDd(_monthStart),
      to: _toYyyyMmDd(_monthEnd),
    );
  }

  void _goToPreviousMonth() {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month - 1,
        1,
      );
    });
  }

  void _goToNextMonth() {
    if (!_canMoveForward) return;
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + 1,
        1,
      );
    });
  }

  Future<void> _refresh() async {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dashboard = context.watch<ParentDashboardNotifier>();
    final children = dashboard.children;

    if (dashboard.isLoading && children.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: theme.colorScheme.primary),
      );
    }

    if ((dashboard.error ?? '').isNotEmpty && children.isEmpty) {
      return ParentStateMessage(
        icon: Icons.cloud_off_rounded,
        title: context.tr('Could not load children'),
        message: dashboard.error!,
      );
    }

    final selectedChildId = _resolveChildId(
      children,
      dashboard.selectedChildId,
    );
    if (children.isEmpty || selectedChildId == null) {
      return ParentStateMessage(
        icon: Icons.school_outlined,
        title: context.tr('No child selected'),
        message: context.tr('Choose a linked child from the dashboard first.'),
      );
    }
    final selectedChild = children.firstWhere(
      (item) => item.id == selectedChildId,
    );

    if (_selectedChildId != selectedChildId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _selectedChildId = selectedChildId;
        });
      });
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppLayout.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ParentHeroBanner(
                    icon: Icons.analytics_outlined,
                    title: context.tr('Attendance Summary'),
                    subtitle: context.tr(
                      'Monthly insights for {name}',
                      args: <String, String>{'name': selectedChild.name},
                    ),
                    trailing: StatusPill(
                      label: _monthLabel(context, _selectedMonth),
                      color: Colors.white,
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.quickActionAttendance,
                        AppColors.typeAttendance,
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (children.length > 1)
                    ParentChildPickerCard(
                      items: children,
                      selectedChildId: selectedChildId,
                      onChanged: (value) {
                        if (value == null || value.isEmpty) return;
                        setState(() {
                          _selectedChildId = value;
                        });
                      },
                    ),
                  if (children.length > 1) const SizedBox(height: AppSpacing.md),
                  _MonthNavigatorCard(
                    childName: selectedChild.name,
                    monthLabel: _monthLabel(context, _selectedMonth),
                    canMoveForward: _canMoveForward,
                    onPrevious: _goToPreviousMonth,
                    onNext: _goToNextMonth,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FutureBuilder<ParentAttendanceSummary>(
                    future: _load(selectedChildId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          snapshot.data == null) {
                        return _buildLoading(theme);
                      }
                      if (snapshot.hasError && snapshot.data == null) {
                        return ParentStateMessage(
                          icon: Icons.cloud_off_rounded,
                          title: context.tr('Could not load attendance'),
                          message: snapshot.error.toString().replaceFirst(
                            'Exception: ',
                            '',
                          ),
                          actionLabel: context.tr('Retry'),
                          onAction: () => setState(() {}),
                          scrollable: false,
                        );
                      }

                      final data = snapshot.data;
                      if (data == null) {
                        return ParentStateMessage(
                          icon: Icons.event_busy_outlined,
                          title: context.tr('No attendance data'),
                          message: context.tr('No records available for this month.'),
                          scrollable: false,
                        );
                      }

                      final status = _attendanceStatus(context, data.attendanceRate);
                      final statusColor = _attendanceColor(data.attendanceRate);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ParentPageSectionHeader(
                            icon: Icons.insights_rounded,
                            title: context.tr('Attendance Overview'),
                            subtitle: context.tr(
                              'Monthly summary for {name}',
                              args: <String, String>{'name': selectedChild.name},
                            ),
                            trailing: StatusPill(
                              label: status,
                              color: statusColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _AttendanceHeroCard(
                            childName: selectedChild.name,
                            monthLabel: _monthLabel(context, _selectedMonth),
                            attendanceRate: data.attendanceRate,
                            statusColor: statusColor,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ParentPageSectionHeader(
                            icon: Icons.stacked_bar_chart_rounded,
                            title: context.tr('Breakdown'),
                            subtitle: context.tr('Present, absent and late totals'),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _ResponsiveMetrics(data: data),
                          const SizedBox(height: AppSpacing.sm),
                          ParentPageSectionHeader(
                            icon: Icons.bolt_rounded,
                            title: context.tr('Quick Access'),
                            subtitle: context.tr('Open related pages for this child'),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _ResponsiveQuickActions(selectedChildId: selectedChildId),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading(ThemeData theme) {
    return Column(
      children: [
        _loadingBlock(theme, 180),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(child: _loadingBlock(theme, 108)),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: _loadingBlock(theme, 108)),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: _loadingBlock(theme, 108)),
          ],
        ),
      ],
    );
  }

  Widget _loadingBlock(ThemeData theme, double height) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

class _MonthNavigatorCard extends StatelessWidget {
  const _MonthNavigatorCard({
    required this.childName,
    required this.monthLabel,
    required this.canMoveForward,
    required this.onPrevious,
    required this.onNext,
  });

  final String childName;
  final String monthLabel;
  final bool canMoveForward;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 460;
            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    childName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    monthLabel,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onPrevious,
                          icon: const Icon(Icons.chevron_left_rounded),
                          label: Text(context.tr('Previous')),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: canMoveForward ? onNext : null,
                          icon: const Icon(Icons.chevron_right_rounded),
                          label: Text(context.tr('Next')),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }

            return Row(
              children: [
                IconButton(
                  tooltip: context.tr('Previous month'),
                  onPressed: onPrevious,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        childName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        monthLabel,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: canMoveForward
                      ? context.tr('Next month')
                      : context.tr('Current month'),
                  onPressed: canMoveForward ? onNext : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AttendanceHeroCard extends StatelessWidget {
  const _AttendanceHeroCard({
    required this.childName,
    required this.monthLabel,
    required this.attendanceRate,
    required this.statusColor,
  });

  final String childName;
  final String monthLabel;
  final double attendanceRate;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            statusColor.withValues(alpha: 0.15),
            theme.colorScheme.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withValues(alpha: 0.25)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 430;
          final scoreCircle = Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: statusColor.withValues(alpha: 0.45),
                width: 3,
              ),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  attendanceRate.toStringAsFixed(1),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                    height: 1,
                  ),
                ),
                Text(
                  '%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  childName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  monthLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  context.tr('Attendance performance'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(alignment: Alignment.centerLeft, child: scoreCircle),
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      childName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      monthLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr('Attendance performance'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              scoreCircle,
            ],
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(124, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label, overflow: TextOverflow.ellipsis),
    );
  }
}

class _ResponsiveMetrics extends StatelessWidget {
  const _ResponsiveMetrics({required this.data});

  final ParentAttendanceSummary data;

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[
      _MetricCard(
        label: context.tr('Present'),
        value: '${data.present}',
        color: AppColors.statusApproved,
        icon: Icons.check_circle_outline_rounded,
      ),
      _MetricCard(
        label: context.tr('Absent'),
        value: '${data.absent}',
        color: AppColors.statusRejected,
        icon: Icons.cancel_outlined,
      ),
      _MetricCard(
        label: context.tr('Late'),
        value: '${data.late}',
        color: AppColors.attendanceWarning,
        icon: Icons.schedule_rounded,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 680) {
          return Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: cards[1]),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: cards[2]),
            ],
          );
        }

        if (constraints.maxWidth < 520) {
          return Column(
            children: [
              cards[0],
              const SizedBox(height: AppSpacing.xs),
              cards[1],
              const SizedBox(height: AppSpacing.xs),
              cards[2],
            ],
          );
        }

        final halfWidth = (constraints.maxWidth - AppSpacing.xs) / 2;
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            SizedBox(width: halfWidth, child: cards[0]),
            SizedBox(width: halfWidth, child: cards[1]),
            SizedBox(width: halfWidth, child: cards[2]),
          ],
        );
      },
    );
  }
}

class _ResponsiveQuickActions extends StatelessWidget {
  const _ResponsiveQuickActions({required this.selectedChildId});

  final String selectedChildId;

  @override
  Widget build(BuildContext context) {
    final actions = <_QuickActionData>[
      _QuickActionData(
        label: context.tr('Academics'),
        icon: Icons.auto_graph_rounded,
        color: AppColors.quickActionAcademics,
        route: '/academics?childId=${Uri.encodeComponent(selectedChildId)}',
      ),
      _QuickActionData(
        label: context.tr('Timetable'),
        icon: Icons.calendar_month_outlined,
        color: AppColors.quickActionTimetable,
        route: '/timetable?childId=${Uri.encodeComponent(selectedChildId)}',
      ),
      _QuickActionData(
        label: context.tr('Reports'),
        icon: Icons.description_outlined,
        color: AppColors.quickActionReports,
        route: '/child-reports?childId=${Uri.encodeComponent(selectedChildId)}',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        Widget buildButton(_QuickActionData action) {
          return _QuickActionButton(
            label: action.label,
            icon: action.icon,
            color: action.color,
            onPressed: () => context.push(action.route),
          );
        }

        if (constraints.maxWidth >= 860) {
          return Row(
            children: [
              Expanded(child: buildButton(actions[0])),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: buildButton(actions[1])),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: buildButton(actions[2])),
            ],
          );
        }

        if (constraints.maxWidth >= 560) {
          final halfWidth = (constraints.maxWidth - AppSpacing.xs) / 2;
          return Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: actions
                .map((action) => SizedBox(width: halfWidth, child: buildButton(action)))
                .toList(growable: false),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              buildButton(actions[0]),
              const SizedBox(width: AppSpacing.xs),
              buildButton(actions[1]),
              const SizedBox(width: AppSpacing.xs),
              buildButton(actions[2]),
            ],
          ),
        );
      },
    );
  }
}

class _QuickActionData {
  const _QuickActionData({
    required this.label,
    required this.icon,
    required this.color,
    required this.route,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String route;
}

String _attendanceStatus(BuildContext context, double rate) {
  if (rate >= 90) return context.tr('Excellent');
  if (rate >= 80) return context.tr('On Track');
  return context.tr('Needs Focus');
}

Color _attendanceColor(double rate) {
  return AppColors.forAttendanceRate(rate);
}

String _monthLabel(BuildContext context, DateTime month) {
  return context.formatMonthYear(month);
}
