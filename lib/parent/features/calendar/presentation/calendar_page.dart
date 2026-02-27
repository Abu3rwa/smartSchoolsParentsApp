import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../application/calendar_notifier.dart';
import '../domain/calendar_event.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  static const _filters = <Map<String, String>>[
    {'label': 'All', 'value': 'ALL'},
    {'label': 'Events', 'value': 'EVENT'},
    {'label': 'Holidays', 'value': 'HOLIDAY'},
    {'label': 'Meetings', 'value': 'MEETING'},
    {'label': 'Exams', 'value': 'EXAM'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = context.read<CalendarNotifier>();
      if (!notifier.hasLoaded) {
        notifier.bootstrap();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notifier = context.watch<CalendarNotifier>();
    final events = notifier.monthEvents;
    final upcomingEvents = notifier.upcomingEvents;

    if (notifier.isMonthLoading && !notifier.hasLoaded && events.isEmpty) {
      return const ParentStateView.loading(message: 'Loading calendar...');
    }
    if ((notifier.error ?? '').isNotEmpty && events.isEmpty && !notifier.isMonthLoading) {
      return ParentStateView.error(
        title: 'Could not load calendar',
        subtitle: notifier.error ?? 'Unknown error',
        onRetry: notifier.refresh,
      );
    }

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: ParentPageScaffold(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            ParentHeroBanner(
              title: 'School Calendar',
              subtitle: 'Track monthly activities and upcoming events',
              icon: Icons.calendar_month_rounded,
              trailing: IconButton(
                tooltip: 'Refresh',
                onPressed: notifier.refresh,
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ParentSectionHeader(
                      title: 'Notifications',
                      subtitle: 'Enable or mute calendar alerts',
                      icon: Icons.notifications_active_outlined,
                      action: Switch(
                        value: notifier.preferences?.enabled ?? true,
                        onChanged: notifier.isPreferencesLoading
                            ? null
                            : (value) => notifier.setNotificationsEnabled(value),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _filters.map((item) {
                        final value = item['value'] ?? 'ALL';
                        final selected = notifier.category == value;
                        return ChoiceChip(
                          selected: selected,
                          label: Text(item['label'] ?? value),
                          onSelected: (_) => notifier.setCategory(value),
                        );
                      }).toList(growable: false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left_rounded),
                          onPressed: notifier.previousMonth,
                        ),
                        Expanded(
                          child: Text(
                            _monthLabel(notifier.currentMonth),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right_rounded),
                          onPressed: notifier.nextMonth,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _MonthGrid(
                      month: notifier.currentMonth,
                      selectedDate: notifier.selectedDate,
                      onSelectDate: notifier.selectDate,
                      events: events,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${notifier.selectedDateEvents.length} events on ${_shortDate(notifier.selectedDate)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (notifier.selectedDateEvents.isEmpty)
                      Text(
                        'No events on this date.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      ...notifier.selectedDateEvents.take(3).map((event) {
                        final tone = _categoryTone(event.category);
                        return Container(
                          margin: const EdgeInsets.only(top: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: tone.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: tone.withValues(alpha: 0.22)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.circle, size: 8, color: tone),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      event.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _eventDateLabel(event),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ParentSectionHeader(
                      title: 'Upcoming Events',
                      subtitle: 'Next ${upcomingEvents.length} scheduled items',
                      icon: Icons.schedule_rounded,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    if (notifier.isUpcomingLoading && upcomingEvents.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(18),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (upcomingEvents.isEmpty)
                      Text(
                        'No upcoming events right now.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      ...upcomingEvents.map((event) => _UpcomingEventCard(
                            event: event,
                            notificationsEnabled: notifier.preferences?.isEventEnabled(event.id) ?? true,
                            onToggleNotification: () => notifier.toggleEventNotification(event.id),
                            onTap: () => _showEventDetails(context, event),
                          )),
                    if (upcomingEvents.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: notifier.isUpcomingLoading ? null : notifier.loadMoreUpcoming,
                          icon: const Icon(Icons.expand_more_rounded),
                          label: Text(
                            notifier.isUpcomingLoading ? 'Loading...' : 'Load more',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Future<void> _showEventDetails(BuildContext context, CalendarEventItem event) async {
    final theme = Theme.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final color = _categoryTone(event.category);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        _categoryLabel(event.category),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (event.isCancelled)
                      const StatusPill(label: 'Cancelled', color: AppColors.statusPending),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  event.title,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (event.description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    event.description,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 12),
                _DetailRow(
                  icon: Icons.schedule_rounded,
                  text: _eventDateLabel(event),
                ),
                if (event.location.isNotEmpty)
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    text: event.location,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selectedDate,
    required this.onSelectDate,
    required this.events,
  });

  final DateTime month;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;
  final List<CalendarEventItem> events;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final monthStart = DateTime(month.year, month.month, 1);
    final monthEnd = DateTime(month.year, month.month + 1, 0);
    final startOffset = monthStart.weekday % 7;
    final endOffset = (7 - (monthEnd.weekday % 7)) % 7;
    final gridStart = monthStart.subtract(Duration(days: startOffset));
    final gridEnd = monthEnd.add(Duration(days: endOffset));
    final days = <DateTime>[];
    var cursor = gridStart;
    while (!cursor.isAfter(gridEnd)) {
      days.add(cursor);
      cursor = cursor.add(const Duration(days: 1));
    }

    return Column(
      children: [
        Row(
          children: const [
            _WeekdayLabel('Sun'),
            _WeekdayLabel('Mon'),
            _WeekdayLabel('Tue'),
            _WeekdayLabel('Wed'),
            _WeekdayLabel('Thu'),
            _WeekdayLabel('Fri'),
            _WeekdayLabel('Sat'),
          ],
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: days.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            childAspectRatio: 1.05,
          ),
          itemBuilder: (context, index) {
            final day = days[index];
            final inCurrentMonth = day.month == month.month;
            final isSelected = _isSameDate(day, selectedDate);
            final isToday = _isSameDate(day, DateTime.now());
            final rangeDecoration = _rangeDecorationForDay(day, events);

            Color? backgroundColor;
            if (rangeDecoration != null) {
              final rangeOpacity = rangeDecoration.isRange ? 0.18 : 0.12;
              final monthOpacity = inCurrentMonth ? rangeOpacity : rangeOpacity * 0.55;
              backgroundColor = rangeDecoration.color.withValues(alpha: monthOpacity);
            }
            if (isSelected) {
              backgroundColor = Color.alphaBlend(
                theme.colorScheme.primary.withValues(alpha: 0.16),
                backgroundColor ?? theme.colorScheme.primary.withValues(alpha: 0.08),
              );
            }

            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => onSelectDate(day),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : rangeDecoration != null
                            ? rangeDecoration.color.withValues(alpha: 0.42)
                        : isToday
                            ? theme.colorScheme.primary.withValues(alpha: 0.55)
                            : theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                  color: backgroundColor,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${day.day}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: inCurrentMonth
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _RangeDecoration {
  const _RangeDecoration({
    required this.color,
    required this.isRange,
  });

  final Color color;
  final bool isRange;
}

_RangeDecoration? _rangeDecorationForDay(DateTime day, List<CalendarEventItem> events) {
  CalendarEventItem? selectedEvent;
  for (final event in events) {
    if (event.isCancelled) {
      continue;
    }
    if (_containsDate(event.startAt, event.endAt, day)) {
      if (selectedEvent == null || event.startAt.isBefore(selectedEvent.startAt)) {
        selectedEvent = event;
      }
    }
  }

  if (selectedEvent == null) {
    return null;
  }

  return _RangeDecoration(
    color: _categoryTone(selectedEvent.category),
    isRange: !_isSameDate(selectedEvent.startAt, selectedEvent.endAt),
  );
}

bool _containsDate(DateTime start, DateTime end, DateTime day) {
  final startDate = DateTime(start.year, start.month, start.day);
  final endDate = DateTime(end.year, end.month, end.day);
  final target = DateTime(day.year, day.month, day.day);
  return !target.isBefore(startDate) && !target.isAfter(endDate);
}

class _WeekdayLabel extends StatelessWidget {
  const _WeekdayLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _UpcomingEventCard extends StatelessWidget {
  const _UpcomingEventCard({
    required this.event,
    required this.notificationsEnabled,
    required this.onToggleNotification,
    required this.onTap,
  });

  final CalendarEventItem event;
  final bool notificationsEnabled;
  final VoidCallback onToggleNotification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _categoryTone(event.category);
    return Card(
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _categoryLabel(event.category),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: onToggleNotification,
                    icon: Icon(
                      notificationsEnabled ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
                      size: 20,
                    ),
                  ),
                ],
              ),
              Text(
                event.title,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (event.description.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  event.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              _MetaLine(icon: Icons.schedule_rounded, text: _eventDateLabel(event)),
              if (event.location.isNotEmpty)
                _MetaLine(icon: Icons.location_on_outlined, text: event.location),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

bool _isSameDate(DateTime left, DateTime right) {
  return left.year == right.year && left.month == right.month && left.day == right.day;
}

String _monthLabel(DateTime value) {
  const monthLabels = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${monthLabels[value.month - 1]} ${value.year}';
}

String _shortDate(DateTime value) {
  const monthLabels = <String>[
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
  return '${monthLabels[value.month - 1]} ${value.day}';
}

String _eventDateLabel(CalendarEventItem event) {
  final start = event.startAt;
  final end = event.endAt;
  if (event.allDay) {
    if (_isSameDate(start, end)) {
      return '${_shortDate(start)}, ${start.year}';
    }
    return '${_shortDate(start)} - ${_shortDate(end)}, ${end.year}';
  }
  final startPeriod = start.hour >= 12 ? 'PM' : 'AM';
  final endPeriod = end.hour >= 12 ? 'PM' : 'AM';
  final startHour = start.hour % 12 == 0 ? 12 : start.hour % 12;
  final endHour = end.hour % 12 == 0 ? 12 : end.hour % 12;
  final startMinute = start.minute.toString().padLeft(2, '0');
  final endMinute = end.minute.toString().padLeft(2, '0');
  if (_isSameDate(start, end)) {
    return '${_shortDate(start)}, ${start.year} $startHour:$startMinute $startPeriod - $endHour:$endMinute $endPeriod';
  }
  return '${_shortDate(start)} $startHour:$startMinute $startPeriod - ${_shortDate(end)} $endHour:$endMinute $endPeriod';
}

String _categoryLabel(String category) {
  switch (category.toUpperCase()) {
    case 'HOLIDAY':
      return 'Holiday';
    case 'MEETING':
      return 'Meeting';
    case 'EXAM':
      return 'Exam';
    default:
      return 'Event';
  }
}

Color _categoryTone(String category) {
  switch (category.toUpperCase()) {
    case 'HOLIDAY':
      return AppColors.attendanceWarning;
    case 'MEETING':
      return AppColors.typeAttendance;
    case 'EXAM':
      return AppColors.brandBlueDark;
    default:
      return AppColors.typeAnnouncement;
  }
}
