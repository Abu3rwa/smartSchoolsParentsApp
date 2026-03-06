import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../dashboard/application/parent_dashboard_notifier.dart';
import '../../dashboard/data/parent_dashboard_repository.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../data/parent_academics_repository.dart';

class ParentAcademicsPage extends StatefulWidget {
  const ParentAcademicsPage({super.key, this.initialChildId});

  final String? initialChildId;

  @override
  State<ParentAcademicsPage> createState() => _ParentAcademicsPageState();
}

class _ParentAcademicsPageState extends State<ParentAcademicsPage> {
  String? _selectedChildId;
  int _monthsWindow = 6;
  final Map<String, Future<ParentAcademicStatsSummary>> _statsFutures = {};

  @override
  void initState() {
    super.initState();
    _selectedChildId = widget.initialChildId;
  }

  String _toYyyyMmDd(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  ({String from, String to}) _activeRange() {
    final now = DateTime.now();
    final currentMonthStart = DateTime(now.year, now.month, 1);
    final from = DateTime(now.year, now.month - (_monthsWindow - 1), 1);
    final to = DateTime(currentMonthStart.year, currentMonthStart.month + 1, 0);
    return (from: _toYyyyMmDd(from), to: _toYyyyMmDd(to));
  }

  String _cacheKeyForChild(String childId) => '$childId:$_monthsWindow';

  Future<ParentAcademicStatsSummary> _futureForChild(String childId) {
    final repository = context.read<ParentAcademicsRepository>();
    final range = _activeRange();
    final cacheKey = _cacheKeyForChild(childId);
    return _statsFutures.putIfAbsent(
      cacheKey,
      () => repository.getAcademicStats(
        childId: childId,
        from: range.from,
        to: range.to,
      ),
    );
  }

  String? _resolveChildId(
    List<ParentDashboardChild> children, {
    String? fallbackChildId,
  }) {
    if (children.isEmpty) return null;
    if (_selectedChildId != null &&
        children.any((item) => item.id == _selectedChildId)) {
      return _selectedChildId;
    }
    if (widget.initialChildId != null &&
        children.any((item) => item.id == widget.initialChildId)) {
      return widget.initialChildId;
    }
    if (fallbackChildId != null &&
        children.any((item) => item.id == fallbackChildId)) {
      return fallbackChildId;
    }
    return children.first.id;
  }

  Future<void> _refresh(String childId) async {
    setState(() {
      _statsFutures.remove(_cacheKeyForChild(childId));
    });
    await _futureForChild(childId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dashboard = context.watch<ParentDashboardNotifier>();
    final children = dashboard.children;

    if (dashboard.isLoading && children.isEmpty) {
      return ParentStateView.loading(message: context.tr('Loading children...'));
    }

    if ((dashboard.error ?? '').isNotEmpty && children.isEmpty) {
      return ParentStateView.error(
        title: context.tr('Could not load children'),
        subtitle: dashboard.error!,
        icon: Icons.cloud_off_rounded,
      );
    }

    final selectedChildId = _resolveChildId(
      children,
      fallbackChildId: dashboard.selectedChildId,
    );

    if (selectedChildId != null && _selectedChildId != selectedChildId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _selectedChildId = selectedChildId;
        });
      });
    }

    if (children.isEmpty || selectedChildId == null) {
      return ParentStateView.empty(
        icon: Icons.school_outlined,
        title: context.tr('No child selected'),
        subtitle: context.tr('Choose a linked child from the dashboard first.'),
      );
    }

    final selectedChild = children.firstWhere(
      (item) => item.id == selectedChildId,
    );

    return RefreshIndicator(
      onRefresh: () => _refresh(selectedChildId),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.maxContentWidth),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            children: [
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
              if (children.length > 1) const SizedBox(height: AppSpacing.sm),
              FutureBuilder<ParentAcademicStatsSummary>(
                future: _futureForChild(selectedChildId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      snapshot.data == null) {
                    return _buildLoading(theme);
                  }

                  if (snapshot.hasError && snapshot.data == null) {
                    return ParentStateMessage(
                      icon: Icons.cloud_off_rounded,
                      title: context.tr('Could not load academics'),
                      message: snapshot.error.toString().replaceFirst(
                        'Exception: ',
                        '',
                      ),
                      actionLabel: context.tr('Retry'),
                      onAction: () {
                        _refresh(selectedChildId);
                      },
                    );
                  }

                  final data = snapshot.data;
                  if (data == null || data.subjects.isEmpty) {
                    return ParentStateMessage(
                      icon: Icons.bar_chart_outlined,
                      title: context.tr('No academic scores yet'),
                      message: context.tr(
                        'Assessments will appear here once teachers publish grades.',
                      ),
                    );
                  }

                  final bestSubject = data.subjects.reduce(
                    (current, next) => next.overallAverage > current.overallAverage
                        ? next
                        : current,
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SummaryHeroCard(
                        childName: selectedChild.name,
                        averagePercent: data.overallAverage,
                        subjectsCount: data.subjects.length,
                        bestSubject: bestSubject.subjectName,
                        monthsWindow: _monthsWindow,
                      ),
                      const SizedBox(height: 14),
                      ParentPageSectionHeader(
                        icon: Icons.bolt_rounded,
                        title: context.tr('Quick Access'),
                        subtitle: context.tr(
                          'Jump to attendance, timetable and reports',
                        ),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildQuickActionButton(
                              context: context,
                              label: context.tr('Attendance'),
                              icon: Icons.fact_check_outlined,
                              backgroundColor: AppColors.quickActionAttendance,
                              onPressed: () => context.push(
                                '/attendance-summary?childId=${Uri.encodeComponent(selectedChildId)}',
                              ),
                            ),
                            const SizedBox(width: 6),
                            _buildQuickActionButton(
                              context: context,
                              label: context.tr('Timetable'),
                              icon: Icons.calendar_month_outlined,
                              backgroundColor: AppColors.quickActionTimetable,
                              onPressed: () => context.push(
                                '/timetable?childId=${Uri.encodeComponent(selectedChildId)}',
                              ),
                            ),
                            const SizedBox(width: 6),
                            _buildQuickActionButton(
                              context: context,
                              label: context.tr('Reports'),
                              icon: Icons.description_outlined,
                              backgroundColor: AppColors.quickActionReports,
                              onPressed: () => context.push(
                                '/child-reports?childId=${Uri.encodeComponent(selectedChildId)}',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      ParentPageSectionHeader(
                        icon: Icons.date_range_outlined,
                        title: context.tr('Date Range'),
                        subtitle: context.tr('Monthly average percentage window'),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [3, 6, 12]
                            .map(
                              (months) => _RangeChip(
                                label: context.tr(
                                  'Last {months}M',
                                  args: <String, String>{'months': '$months'},
                                ),
                                selected: _monthsWindow == months,
                                onTap: () {
                                  if (_monthsWindow == months) return;
                                  setState(() {
                                    _monthsWindow = months;
                                  });
                                },
                              ),
                            )
                            .toList(growable: false),
                      ),
                      const SizedBox(height: 16),
                      ParentPageSectionHeader(
                        icon: Icons.menu_book_rounded,
                        title: context.tr('Subjects'),
                        subtitle: context.tr(
                          'Tap a subject to open category breakdowns',
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...data.subjects.map(
                        (subject) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _SubjectCard(
                            subject: subject,
                            onTap: () => context.push(
                              '/academics/$selectedChildId/${subject.subjectId}',
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoading(ThemeData theme) {
    return Column(
      children: [
        _loadingBlock(theme, 140),
        const SizedBox(height: 12),
        _loadingBlock(theme, 88),
        const SizedBox(height: 10),
        _loadingBlock(theme, 88),
        const SizedBox(height: 10),
        _loadingBlock(theme, 88),
      ],
    );
  }

  Widget _buildQuickActionButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color backgroundColor,
    required VoidCallback onPressed,
  }) {
    final theme = Theme.of(context);
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        minimumSize: const Size(120, 40),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        textStyle: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
      ),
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

class _SummaryHeroCard extends StatelessWidget {
  const _SummaryHeroCard({
    required this.childName,
    required this.averagePercent,
    required this.subjectsCount,
    required this.bestSubject,
    required this.monthsWindow,
  });

  final String childName;
  final double averagePercent;
  final int subjectsCount;
  final String bestSubject;
  final int monthsWindow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = _scoreColor(averagePercent);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent.withValues(alpha: 0.16), theme.colorScheme.surface],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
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
                const SizedBox(height: 6),
                Text(
                  context.tr('Overall Academic Average'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _HeroMetaPill(
                      icon: Icons.menu_book_rounded,
                      label: context.tr(
                        '{count} subjects',
                        args: <String, String>{'count': '$subjectsCount'},
                      ),
                      color: accent,
                    ),
                    _HeroMetaPill(
                      icon: Icons.star_rounded,
                      label: bestSubject,
                      color: accent,
                    ),
                    _HeroMetaPill(
                      icon: Icons.date_range_outlined,
                      label: context.tr(
                        'Last {months}M',
                        args: <String, String>{'months': '$monthsWindow'},
                      ),
                      color: accent,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  context.tr('Method: Average percentage • Period: Month'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: accent.withValues(alpha: 0.45),
                width: 3,
              ),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  averagePercent.toStringAsFixed(1),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: accent,
                    height: 1,
                  ),
                ),
                Text(
                  '%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetaPill extends StatelessWidget {
  const _HeroMetaPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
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

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: theme.colorScheme.primary.withValues(alpha: 0.15),
      backgroundColor: theme.colorScheme.surface,
      side: BorderSide(
        color: selected
            ? theme.colorScheme.primary
            : theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
      ),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: selected
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurface,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({required this.subject, required this.onTap});

  final ParentAcademicSubjectSummary subject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _scoreColor(subject.overallAverage);
    final band = _scoreBand(context, subject.overallAverage);
    final normalized = (subject.overallAverage / 100).clamp(0.0, 1.0);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: 0.25)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.14),
                    child: Text(
                      _subjectAvatar(subject.subjectName),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subject.subjectName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr(
                            '{count} assessments',
                            args: <String, String>{
                              'count': '${subject.assessments}',
                            },
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      band,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: normalized,
                        minHeight: 7,
                        color: color,
                        backgroundColor: color.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _formatPercent(subject.overallAverage),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _scoreBand(BuildContext context, double value) {
  if (value >= 90) return context.tr('Excellent');
  if (value >= 80) return context.tr('Good');
  return context.tr('Needs Focus');
}

Color _scoreColor(double value) {
  return AppColors.forScoreRate(value);
}

String _subjectAvatar(String subjectName) {
  final normalized = subjectName.trim();
  if (normalized.isEmpty) return '?';
  return normalized.substring(0, 1).toUpperCase();
}

String _formatPercent(double value) => '${value.toStringAsFixed(1)}%';
