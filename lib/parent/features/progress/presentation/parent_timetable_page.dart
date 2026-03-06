import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../dashboard/application/parent_dashboard_notifier.dart';
import '../../dashboard/data/parent_dashboard_repository.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../data/parent_progress_repository.dart';

class ParentTimetablePage extends StatefulWidget {
  const ParentTimetablePage({super.key, this.initialChildId});

  final String? initialChildId;

  @override
  State<ParentTimetablePage> createState() => _ParentTimetablePageState();
}

class _ParentTimetablePageState extends State<ParentTimetablePage> {
  String? _selectedChildId;
  DateTime _referenceDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _selectedChildId = widget.initialChildId;
  }

  String? _resolveChildId(List<ParentDashboardChild> children, String? fallback) {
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

  String _toYyyyMmDd(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<ParentTimetableSummary> _load(String childId) {
    return context.read<ParentProgressRepository>().getTimetable(
      childId: childId,
      date: _toYyyyMmDd(_referenceDate),
    );
  }

  void _goToPreviousWeek() {
    setState(() {
      _referenceDate = _referenceDate.subtract(const Duration(days: 7));
    });
  }

  void _goToNextWeek() {
    setState(() {
      _referenceDate = _referenceDate.add(const Duration(days: 7));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dashboard = context.watch<ParentDashboardNotifier>();
    final children = dashboard.children;
    final selectedChildId = _resolveChildId(children, dashboard.selectedChildId);

    if (children.isEmpty || selectedChildId == null) {
      return ParentStateMessage(
        icon: Icons.school_outlined,
        title: context.tr('No child selected'),
        message: context.tr('Choose a linked child from dashboard first.'),
      );
    }
    final selectedChild = children.firstWhere((item) => item.id == selectedChildId);

    if (_selectedChildId != selectedChildId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _selectedChildId = selectedChildId;
        });
      });
    }

    return RefreshIndicator(
      onRefresh: () async {
        setState(() {});
      },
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
                    title: context.tr('Weekly Timetable'),
                    subtitle: context.tr(
                      'Class schedule for {name}',
                      args: <String, String>{'name': selectedChild.name},
                    ),
                    icon: Icons.calendar_month_rounded,
                    trailing: StatusPill(
                      label: context.tr(
                        'Week of {date}',
                        args: <String, String>{
                          'date': context.formatYyyyMmDd(_referenceDate),
                        },
                      ),
                      color: Colors.white,
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.quickActionTimetable,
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
                  _WeekNavigatorCard(
                    childName: selectedChild.name,
                    weekLabel: context.formatYyyyMmDd(_referenceDate),
                    onPrevious: _goToPreviousWeek,
                    onNext: _goToNextWeek,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FutureBuilder<ParentTimetableSummary>(
                    future: _load(selectedChildId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          snapshot.data == null) {
                        return const _TimetableLoadingState();
                      }
                      if (snapshot.hasError && snapshot.data == null) {
                        return ParentStateMessage(
                          icon: Icons.cloud_off_rounded,
                          title: context.tr('Could not load timetable'),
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
                      if (data == null || data.entries.isEmpty) {
                        return ParentStateMessage(
                          icon: Icons.calendar_month_outlined,
                          title: context.tr('No timetable entries'),
                          message: context.tr('No class periods found for this week.'),
                          scrollable: false,
                        );
                      }

                      final grouped = <int, List<ParentTimetableEntry>>{};
                      for (final item in data.entries) {
                        grouped
                            .putIfAbsent(item.dayOfWeek, () => <ParentTimetableEntry>[])
                            .add(item);
                      }
                      final orderedDays = grouped.keys.toList()..sort();
                      final classInfo = data.classInfo;
                      final classLabel = classInfo == null
                          ? context.tr('Class details unavailable')
                          : '${classInfo.name} (${classInfo.grade} ${classInfo.section})';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ParentPageSectionHeader(
                            icon: Icons.insights_rounded,
                            title: context.tr('Week Overview'),
                            subtitle: _weekRangeLabel(
                              context: context,
                              start: data.weekStart,
                              end: data.weekEnd,
                              fallbackDate: _referenceDate,
                            ),
                            trailing: Text(
                              context.tr(
                                '{count} periods',
                                args: <String, String>{
                                  'count': '${data.entries.length}',
                                },
                              ),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _OverviewCards(
                            days: orderedDays.length,
                            periods: data.entries.length,
                            classLabel: classLabel,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ParentPageSectionHeader(
                            icon: Icons.view_week_outlined,
                            title: context.tr('Daily Schedule'),
                            subtitle: context.tr('Class periods grouped by day'),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          for (var i = 0; i < orderedDays.length; i++) ...[
                            _DayScheduleCard(
                              day: orderedDays[i],
                              items: grouped[orderedDays[i]] ?? const <ParentTimetableEntry>[],
                            ),
                            if (i != orderedDays.length - 1)
                              const SizedBox(height: AppSpacing.sm),
                          ],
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
}

class _WeekNavigatorCard extends StatelessWidget {
  const _WeekNavigatorCard({
    required this.childName,
    required this.weekLabel,
    required this.onPrevious,
    required this.onNext,
  });

  final String childName;
  final String weekLabel;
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
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr(
                      'Week of {date}',
                      args: <String, String>{'date': weekLabel},
                    ),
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
                          onPressed: onNext,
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
                  tooltip: context.tr('Previous week'),
                  onPressed: onPrevious,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        childName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr(
                          'Week of {date}',
                          args: <String, String>{'date': weekLabel},
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: context.tr('Next week'),
                  onPressed: onNext,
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

class _OverviewCards extends StatelessWidget {
  const _OverviewCards({
    required this.days,
    required this.periods,
    required this.classLabel,
  });

  final int days;
  final int periods;
  final String classLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: MetricCard(
                label: context.tr('Teaching Days'),
                value: '$days',
                color: AppColors.typeAttendance,
                icon: Icons.calendar_view_week_rounded,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: MetricCard(
                label: context.tr('Total Periods'),
                value: '$periods',
                color: AppColors.typeReport,
                icon: Icons.access_time_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.class_outlined,
                color: theme.colorScheme.primary,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  classLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayScheduleCard extends StatelessWidget {
  const _DayScheduleCard({
    required this.day,
    required this.items,
  });

  final int day;
  final List<ParentTimetableEntry> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dayLabel = items.isEmpty ? _dayLabel(context, day) : items.first.dayLabel;
    final accent = _dayAccent(day);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.today_rounded, color: accent, size: 18),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    dayLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  context.tr(
                    '{count} periods',
                    args: <String, String>{'count': '${items.length}'},
                  ),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < items.length; i++) ...[
              _TimetableEntryCard(entry: items[i], accent: accent),
              if (i != items.length - 1) const SizedBox(height: AppSpacing.xs),
            ],
          ],
        ),
      ),
    );
  }
}

class _TimetableEntryCard extends StatelessWidget {
  const _TimetableEntryCard({
    required this.entry,
    required this.accent,
  });

  final ParentTimetableEntry entry;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subjectName = entry.subject?.name.trim().isNotEmpty == true
        ? entry.subject!.name
        : context.tr('Subject');
    final teacherName = entry.teacher?.name.trim().isNotEmpty == true
        ? entry.teacher!.name
        : context.tr('Teacher');
    final periodName = entry.period?.name.trim().isNotEmpty == true
        ? entry.period!.name
        : context.tr('Period');
    final roomName = entry.room?.name.trim().isNotEmpty == true
        ? entry.room!.name
        : '';
    final hasTime = (entry.period?.startTime ?? '').isNotEmpty &&
        (entry.period?.endTime ?? '').isNotEmpty;
    final timeLabel = hasTime
        ? '${entry.period!.startTime} - ${entry.period!.endTime}'
        : '';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.36),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withValues(alpha: 0.2),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 430;
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subjectName,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  teacherName,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusPill(label: periodName, color: accent),
                    if (timeLabel.isNotEmpty)
                      StatusPill(
                        label: timeLabel,
                        color: theme.colorScheme.primary,
                      ),
                    if (roomName.isNotEmpty)
                      StatusPill(
                        label: roomName,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                  ],
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subjectName,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      teacherName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (roomName.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        roomName,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusPill(label: periodName, color: accent),
                  if (timeLabel.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      timeLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TimetableLoadingState extends StatelessWidget {
  const _TimetableLoadingState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        _block(theme, 90),
        const SizedBox(height: AppSpacing.sm),
        _block(theme, 120),
        const SizedBox(height: AppSpacing.sm),
        _block(theme, 140),
      ],
    );
  }

  Widget _block(ThemeData theme, double height) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

String _weekRangeLabel({
  required BuildContext context,
  required DateTime? start,
  required DateTime? end,
  required DateTime fallbackDate,
}) {
  final weekStart = start ?? fallbackDate;
  final weekEnd = end ?? fallbackDate.add(const Duration(days: 6));
  return '${context.formatMonthDay(weekStart)} - ${context.formatMonthDay(weekEnd)}';
}

String _dayLabel(BuildContext context, int day) {
  if (day >= 1 && day <= 7) {
    return context.formatWeekday(day);
  }
  return context.tr('Day {day}', args: <String, String>{'day': '$day'});
}

Color _dayAccent(int day) {
  switch (day) {
    case 1:
      return AppColors.typeReport;
    case 2:
      return AppColors.typeAttendance;
    case 3:
      return AppColors.brandBlue;
    case 4:
      return AppColors.quickActionMessages;
    case 5:
      return AppColors.attendanceWarning;
    case 6:
      return AppColors.typeAnnouncement;
    case 7:
      return AppColors.typeDefault;
    default:
      return AppColors.brandBlue;
  }
}
