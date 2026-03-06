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

class ParentChildReportsPage extends StatefulWidget {
  const ParentChildReportsPage({super.key, this.initialChildId});

  final String? initialChildId;

  @override
  State<ParentChildReportsPage> createState() => _ParentChildReportsPageState();
}

class _ParentChildReportsPageState extends State<ParentChildReportsPage> {
  String? _selectedChildId;
  String _type = '';
  static const _typeOptions = <_ReportTypeOption>[
    _ReportTypeOption(
      value: '',
      icon: Icons.dashboard_outlined,
    ),
    _ReportTypeOption(
      value: 'daily',
      icon: Icons.today_rounded,
    ),
    _ReportTypeOption(
      value: 'monthly',
      icon: Icons.calendar_month_rounded,
    ),
    _ReportTypeOption(
      value: 'ai',
      icon: Icons.auto_awesome_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedChildId = widget.initialChildId;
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

  Future<ParentChildReportsSummary> _load(String childId) {
    return context.read<ParentProgressRepository>().getReports(
      childId: childId,
      type: _type.isEmpty ? null : _type,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dashboard = context.watch<ParentDashboardNotifier>();
    final children = dashboard.children;
    final selectedChildId = _resolveChildId(
      children,
      dashboard.selectedChildId,
    );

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
                    icon: Icons.description_outlined,
                    title: context.tr('Child Reports'),
                    subtitle: context.tr(
                      'View daily, monthly and AI summaries for {name}.',
                      args: <String, String>{'name': selectedChild.name},
                    ),
                    trailing: StatusPill(
                      label: _typeLabel(context, _type),
                      color: _colorForType(_type),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        theme.colorScheme.primary,
                        AppColors.typeReport,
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
                  _ReportTypeSelectorCard(
                    selectedType: _type,
                    options: _typeOptions,
                    onSelected: (value) {
                      if (_type == value) return;
                      setState(() {
                        _type = value;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FutureBuilder<ParentChildReportsSummary>(
                    future: _load(selectedChildId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          snapshot.data == null) {
                        return const _ReportsLoadingState();
                      }
                      if (snapshot.hasError && snapshot.data == null) {
                        return ParentStateMessage(
                          icon: Icons.cloud_off_rounded,
                          title: context.tr('Could not load reports'),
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
                      if (data == null || data.reports.isEmpty) {
                        return ParentStateMessage(
                          icon: Icons.description_outlined,
                          title: context.tr('No reports found'),
                          message: context.tr('No reports available for this filter.'),
                          scrollable: false,
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ParentPageSectionHeader(
                            icon: Icons.folder_copy_outlined,
                            title: context.tr('Available Reports'),
                            subtitle: data.reports.length == 1
                                ? context.tr(
                                    '{count} report found',
                                    args: <String, String>{
                                      'count': '${data.reports.length}',
                                    },
                                  )
                                : context.tr(
                                    '{count} reports found',
                                    args: <String, String>{
                                      'count': '${data.reports.length}',
                                    },
                                  ),
                            trailing: Text(
                              _typeLabel(context, _type),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          for (var i = 0; i < data.reports.length; i++) ...[
                            _ReportListCard(
                              item: data.reports[i],
                              onTap: () => context.push('/reports/${data.reports[i].id}'),
                            ),
                            if (i != data.reports.length - 1)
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

class _ReportTypeSelectorCard extends StatelessWidget {
  const _ReportTypeSelectorCard({
    required this.selectedType,
    required this.options,
    required this.onSelected,
  });

  final String selectedType;
  final List<_ReportTypeOption> options;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ParentPageSectionHeader(
              icon: Icons.filter_list_rounded,
              title: context.tr('Report Type'),
              subtitle: context.tr('Filter by report category'),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: options
                  .map(
                    (option) => ChoiceChip(
                      selected: selectedType == option.value,
                      onSelected: (_) => onSelected(option.value),
                      label: Text(_typeLabel(context, option.value)),
                      avatar: Icon(option.icon, size: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      selectedColor: _colorForType(option.value).withValues(
                        alpha: 0.16,
                      ),
                      side: BorderSide(
                        color: _colorForType(option.value).withValues(
                          alpha: selectedType == option.value ? 0.45 : 0.24,
                        ),
                      ),
                      labelStyle: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: selectedType == option.value
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: selectedType == option.value
                            ? _colorForType(option.value)
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportsLoadingState extends StatelessWidget {
  const _ReportsLoadingState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        _loadingBlock(theme, 88),
        const SizedBox(height: AppSpacing.sm),
        _loadingBlock(theme, 112),
        const SizedBox(height: AppSpacing.sm),
        _loadingBlock(theme, 112),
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

class _ReportListCard extends StatelessWidget {
  const _ReportListCard({
    required this.item,
    required this.onTap,
  });

  final ParentChildReportItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = _colorForType(item.type);
    final preview = item.preview.trim().isEmpty
        ? context.tr(
            'Open to view this {type} report.',
            args: <String, String>{
              'type': _typeLabel(context, item.type).toLowerCase(),
            },
          )
        : item.preview.trim();
    final isUnread = !item.isRead;
    final dateLabel = _friendlyDateLabel(context, item.createdAt);
    final title = item.title.trim().isEmpty ? context.tr('Report') : item.title.trim();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: isUnread
                ? accent.withValues(alpha: 0.07)
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isUnread
                  ? accent.withValues(alpha: 0.32)
                  : theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_iconForType(item.type), color: accent, size: 20),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: isUnread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                              height: 1.3,
                            ),
                          ),
                        ),
                        if (isUnread) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      preview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusPill(label: _typeLabel(context, item.type), color: accent),
                        if (isUnread)
                          StatusPill(label: context.tr('New'), color: accent),
                        if (item.hasHtmlContent)
                          StatusPill(
                            label: context.tr('HTML'),
                            color: theme.colorScheme.primary,
                          ),
                        if (dateLabel.isNotEmpty)
                          StatusPill(
                            label: dateLabel,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportTypeOption {
  const _ReportTypeOption({
    required this.value,
    required this.icon,
  });

  final String value;
  final IconData icon;
}

IconData _iconForType(String type) {
  switch (type) {
    case 'daily':
      return Icons.today_rounded;
    case 'monthly':
      return Icons.calendar_month_rounded;
    case 'ai':
      return Icons.auto_awesome_rounded;
    default:
      return Icons.description_outlined;
  }
}

Color _colorForType(String type) {
  return AppColors.forReportType(type);
}

String _typeLabel(BuildContext context, String type) {
  if (type.trim().isEmpty) {
    return context.tr('All');
  }
  switch (type) {
    case 'daily':
      return context.tr('Daily');
    case 'monthly':
      return context.tr('Monthly');
    case 'ai':
      return context.tr('AI');
    default:
      return context.tr('Report');
  }
}

String _dateLabel(BuildContext context, DateTime date) {
  return context.formatYyyyMmDd(date);
}

String _friendlyDateLabel(BuildContext context, DateTime? date) {
  if (date == null) return '';
  final local = date.toLocal();
  final today = DateTime.now();
  final currentDay = DateTime(today.year, today.month, today.day);
  final selectedDay = DateTime(local.year, local.month, local.day);

  if (selectedDay == currentDay) return context.tr('Today');
  if (selectedDay == currentDay.subtract(const Duration(days: 1))) {
    return context.tr('Yesterday');
  }
  return _dateLabel(context, local);
}
