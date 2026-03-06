import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_spacing.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../data/parent_academics_repository.dart';

class SubjectAcademicDetailPage extends StatefulWidget {
  const SubjectAcademicDetailPage({
    super.key,
    required this.childId,
    required this.subjectId,
  });

  final String childId;
  final String subjectId;

  @override
  State<SubjectAcademicDetailPage> createState() =>
      _SubjectAcademicDetailPageState();
}

class _SubjectAcademicDetailPageState extends State<SubjectAcademicDetailPage> {
  int _monthsWindow = 6;
  late Future<ParentSubjectAcademicStats> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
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

  Future<ParentSubjectAcademicStats> _load() {
    final range = _activeRange();
    return context.read<ParentAcademicsRepository>().getSubjectAcademicStats(
      childId: widget.childId,
      subjectId: widget.subjectId,
      from: range.from,
      to: range.to,
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<ParentSubjectAcademicStats>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            snapshot.data == null) {
          return ParentStateView.loading(
            message: context.tr('Loading subject details...'),
          );
        }

        if (snapshot.hasError && snapshot.data == null) {
          return ParentStateView.error(
            title: context.tr('Could not load subject details'),
            subtitle: snapshot.error.toString().replaceFirst('Exception: ', ''),
            icon: Icons.cloud_off_rounded,
            onRetry: _refresh,
          );
        }

        final data = snapshot.data;
        if (data == null || data.subjectId.trim().isEmpty) {
          return ParentStateView.empty(
            title: context.tr('No subject data'),
            subtitle: context.tr('No assessments were found for this subject.'),
            icon: Icons.menu_book_outlined,
          );
        }

        return RefreshIndicator(
          onRefresh: _refresh,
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
              Card(
                clipBehavior: Clip.antiAlias,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withValues(alpha: 0.75),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            ),
                            child: const Icon(
                              Icons.menu_book_rounded,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data.subjectName,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                if (data.subjectCode.trim().isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    data.subjectCode,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _formatPercent(data.overallAverage),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr(
                          'Overall score • {count} assessments',
                          args: <String, String>{'count': '${data.assessments}'},
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          context.tr(
                            'Method: Average percentage • Breakdown: Month • Last {months} months',
                            args: <String, String>{'months': '$_monthsWindow'},
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: context.tr('Average'),
                      value: _formatPercent(data.overallAverage),
                      icon: Icons.insights_rounded,
                      tone: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      label: context.tr('Assessments'),
                      value: '${data.assessments}',
                      icon: Icons.assignment_rounded,
                      tone: theme.colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      label: context.tr('Window'),
                      value: '${_monthsWindow}M',
                      icon: Icons.schedule_rounded,
                      tone: theme.colorScheme.tertiary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [3, 6, 12]
                    .map(
                      (months) => ChoiceChip(
                        label: Text(
                          context.tr(
                            'Last {months}M',
                            args: <String, String>{'months': '$months'},
                          ),
                        ),
                        selected: _monthsWindow == months,
                        onSelected: (selected) {
                          if (!selected || _monthsWindow == months) return;
                          setState(() {
                            _monthsWindow = months;
                            _future = _load();
                          });
                        },
                      ),
                    )
                    .toList(growable: false),
              ),
              const SizedBox(height: 12),
              ParentPageSectionHeader(
                title: context.tr('Assessment Categories'),
                subtitle: context.tr('Category-wise performance'),
                icon: Icons.category_rounded,
              ),
              const SizedBox(height: 8),
              if (data.categories.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      context.tr('No category scores available.'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                ...data.categories.map(
                  (category) => Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primary.withValues(
                          alpha: 0.12,
                        ),
                        child: Text(
                          _subjectAvatar(category.category),
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      title: Text(_titleCase(category.category)),
                      subtitle: Text(
                        context.tr(
                          '{count} assessments',
                          args: <String, String>{
                            'count': '${category.assessments}',
                          },
                        ),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formatPercent(category.averagePercentage),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: 72,
                            child: _PercentBar(
                              value: category.averagePercentage,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              ParentPageSectionHeader(
                title: context.tr('Monthly Breakdown'),
                subtitle: context.tr('Progress by month'),
                icon: Icons.timeline_rounded,
              ),
              const SizedBox(height: 8),
              if (data.monthlyBreakdown.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      context.tr('No monthly data available.'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                ...data.monthlyBreakdown.map(
                  (month) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  month.monthLabel,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                _formatPercent(month.averagePercentage),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _PercentBar(
                            value: month.averagePercentage,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr(
                              '{count} assessments',
                              args: <String, String>{
                                'count': '${month.assessments}',
                              },
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (month.categories.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: month.categories
                                  .map(
                                    (category) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme
                                            .colorScheme
                                            .surfaceContainerHighest
                                            .withValues(alpha: 0.55),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        '${_titleCase(category.category)} ${_formatPercent(category.averagePercentage)}',
                                        style: theme.textTheme.labelMedium,
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.tone,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: tone),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PercentBar extends StatelessWidget {
  const _PercentBar({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: (value / 100).clamp(0.0, 1.0),
        minHeight: 6,
        backgroundColor: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.6,
        ),
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

String _titleCase(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty) return 'Other';
  return normalized[0].toUpperCase() + normalized.substring(1).toLowerCase();
}

String _subjectAvatar(String subjectName) {
  final normalized = subjectName.trim();
  if (normalized.isEmpty) return '?';
  return normalized.substring(0, 1).toUpperCase();
}

String _formatPercent(double value) => '${value.toStringAsFixed(1)}%';
