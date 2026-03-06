import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../localization/parent_localization.dart';
import '../../auth/application/parent_session_controller.dart';
import '../../dashboard/application/parent_dashboard_notifier.dart';
import '../../dashboard/data/parent_dashboard_repository.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../../../theme/app_spacing.dart';

class ParentProfilePage extends StatefulWidget {
  const ParentProfilePage({super.key});

  @override
  State<ParentProfilePage> createState() => _ParentProfilePageState();
}

class _ParentProfilePageState extends State<ParentProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final dashboard = context.read<ParentDashboardNotifier>();
      if (!dashboard.isLoading && dashboard.summary == null) {
        dashboard.load();
      }
    });
  }

  Future<void> _refresh() {
    return context.read<ParentDashboardNotifier>().load(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = context.watch<ParentSessionController>();
    final dashboard = context.watch<ParentDashboardNotifier>();
    final user = session.user;

    if (user == null) {
      return ParentStateView.empty(
        title: context.tr('Profile unavailable'),
        subtitle: context.tr('Sign in again to view your profile information.'),
      );
    }

    final children = dashboard.children;
    final fullName = user.fullName.trim().isEmpty
        ? context.tr('Parent')
        : user.fullName;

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
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppLayout.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ParentHeroBanner(
                    icon: Icons.person_rounded,
                    title: fullName,
                    subtitle: user.schoolName.trim().isEmpty
                        ? context.tr('Parent profile')
                        : user.schoolName,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ParentSectionHeader(
                            title: context.tr('Parent Information'),
                            subtitle: context.tr('Your account details'),
                            icon: Icons.badge_outlined,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _ProfileInfoRow(
                            label: context.tr('Full Name'),
                            value: fullName,
                            icon: Icons.person_outline_rounded,
                          ),
                          _ProfileInfoRow(
                            label: context.tr('Email'),
                            value: user.email,
                            icon: Icons.alternate_email_rounded,
                          ),
                          _ProfileInfoRow(
                            label: context.tr('School'),
                            value: user.schoolName.trim().isEmpty
                                ? context.tr('Not available')
                                : user.schoolName,
                            icon: Icons.school_outlined,
                          ),
                          _ProfileInfoRow(
                            label: context.tr('Role'),
                            value: user.role.trim().isEmpty
                                ? context.tr('Parent')
                                : user.role,
                            icon: Icons.verified_user_outlined,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ParentSectionHeader(
                    title: context.tr('Children'),
                    subtitle: context.tr('Basic student information'),
                    icon: Icons.child_care_rounded,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (dashboard.isLoading && children.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    )
                  else if ((dashboard.error ?? '').isNotEmpty &&
                      children.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('Could not load child information.'),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              dashboard.error!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            FilledButton.icon(
                              onPressed: _refresh,
                              icon: const Icon(Icons.refresh_rounded),
                              label: Text(context.tr('Retry')),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (children.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Text(
                          context.tr(
                            'No linked children found for this account.',
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    _ChildrenInfoTable(children: children),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          context.read<ParentSessionController>().logout(),
                      icon: const Icon(Icons.logout_rounded),
                      label: Text(context.tr('Logout')),
                    ),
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

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.label,
    required this.value,
    required this.icon,
    this.isLast = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.45,
                  ),
                ),
              ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              value.trim().isEmpty ? context.tr('Not available') : value.trim(),
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChildrenInfoTable extends StatelessWidget {
  const _ChildrenInfoTable({required this.children});

  final List<ParentDashboardChild> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: children
          .map(
            (child) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _StudentDetailsTable(child: child),
            ),
          )
          .toList(growable: false),
    );
  }
}

class _StudentDetailsTable extends StatelessWidget {
  const _StudentDetailsTable({required this.child});

  final ParentDashboardChild child;

  @override
  Widget build(BuildContext context) {
    final name = child.name.trim().isEmpty
        ? context.tr('Student')
        : child.name.trim();
    final studentId = child.studentId.trim().isEmpty
        ? '--'
        : child.studentId.trim();
    final grade = child.grade.trim().isEmpty ? '--' : child.grade.trim();
    final section = child.section.trim().isEmpty ? '--' : child.section.trim();
    final classLabel = _classLabelForChild(child);
    final attendance = child.attendanceRate == null
        ? '--'
        : '${child.attendanceRate!.toStringAsFixed(1)}%';
    final pending = '${child.pendingRequestsCount}';
    final recentUpdates = '${child.recentAlerts.length}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Table(
          columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth()},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            _detailRow(
              context: context,
              label: context.tr('Name'),
              value: name,
              highlighted: true,
            ),
            _detailRow(
              context: context,
              label: context.tr('Student ID'),
              value: studentId,
            ),
            _detailRow(
              context: context,
              label: context.tr('Grade'),
              value: grade,
            ),
            _detailRow(
              context: context,
              label: context.tr('Section'),
              value: section,
            ),
            _detailRow(
              context: context,
              label: context.tr('Class'),
              value: classLabel,
            ),
            _detailRow(
              context: context,
              label: context.tr('Attendance'),
              value: attendance,
            ),
            _detailRow(
              context: context,
              label: context.tr('Pending Requests'),
              value: pending,
            ),
            _detailRow(
              context: context,
              label: context.tr('Recent Updates'),
              value: recentUpdates,
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }

  TableRow _detailRow({
    required BuildContext context,
    required String label,
    required String value,
    bool isLast = false,
    bool highlighted = false,
  }) {
    final theme = Theme.of(context);
    final rowBackground = highlighted
        ? theme.colorScheme.primary.withValues(alpha: 0.12)
        : Colors.transparent;
    final labelColor = highlighted
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    final valueColor = highlighted
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface;
    return TableRow(
      decoration: BoxDecoration(
        color: rowBackground,
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.4,
                  ),
                ),
              ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 10, 10, 10),
          child: Text(
            '$label:',
            style: theme.textTheme.bodySmall?.copyWith(
              color: labelColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
          child: Text(
            value.trim().isEmpty ? '--' : value.trim(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

String _classLabelForChild(ParentDashboardChild child) {
  final fromClassName = child.className.trim();
  if (fromClassName.isNotEmpty) return fromClassName;
  final grade = child.grade.trim();
  final section = child.section.trim();
  if (grade.isEmpty && section.isEmpty) return '--';
  if (grade.isNotEmpty && section.isNotEmpty) {
    return '$grade · $section';
  }
  return grade.isNotEmpty ? grade : section;
}
