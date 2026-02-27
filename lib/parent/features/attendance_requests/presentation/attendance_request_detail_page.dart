import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../data/attendance_requests_repository.dart';

class AttendanceRequestDetailPage extends StatefulWidget {
  const AttendanceRequestDetailPage({super.key, required this.requestId});

  final String requestId;

  @override
  State<AttendanceRequestDetailPage> createState() =>
      _AttendanceRequestDetailPageState();
}

class _AttendanceRequestDetailPageState extends State<AttendanceRequestDetailPage> {
  late Future<AttendanceRequestDetail> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AttendanceRequestsRepository>().getRequestById(
      widget.requestId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<AttendanceRequestDetail>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            snapshot.data == null) {
          return const ParentStateView.loading(
            message: 'Loading request details...',
          );
        }
        if (snapshot.hasError && snapshot.data == null) {
          return ParentStateView.error(
            title: 'Could not load request',
            subtitle: snapshot.error.toString().replaceFirst('Exception: ', ''),
            onRetry: () {
              setState(() {
                _future = context.read<AttendanceRequestsRepository>().getRequestById(
                  widget.requestId,
                );
              });
            },
          );
        }
        final detail = snapshot.data;
        if (detail == null) {
          return const ParentStateView.empty(
            title: 'Request not found',
            subtitle: 'This request may have been removed.',
          );
        }

        final statusColor = AppColors.forRequestStatus(detail.status);
        final submittedDate = _date(detail.createdAt) ?? _iso(detail.requestDate);
        final reviewedDate = _date(detail.reviewedAt);

        return SingleChildScrollView(
          padding: AppSpacing.page,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppLayout.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ParentHeroBanner(
                    title: detail.typeLabel,
                    subtitle: 'Attendance Request Details',
                    icon: Icons.fact_check_outlined,
                    trailing: StatusPill(
                      label: detail.status.toUpperCase(),
                      color: statusColor,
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
                            icon: Icons.timeline_rounded,
                            title: 'Timeline',
                            subtitle: 'Submission and review history',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _timelineRow(
                            theme: theme,
                            title: 'Submitted',
                            value: submittedDate,
                            color: theme.colorScheme.primary,
                          ),
                          _timelineRow(
                            theme: theme,
                            title: detail.status == 'pending'
                                ? 'Pending review'
                                : 'Reviewed',
                            value: reviewedDate ??
                                (detail.status == 'pending'
                                    ? 'Awaiting review'
                                    : '-'),
                            color: detail.status == 'pending'
                                ? AppColors.statusPending
                                : statusColor,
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
                          ParentSectionHeader(
                            icon: Icons.info_outline_rounded,
                            title: 'Request Information',
                            subtitle: 'Type, date and notes',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _infoRow('Request date', _iso(detail.requestDate)),
                          if (detail.startDate.trim().isNotEmpty)
                            _infoRow('Start date', _iso(detail.startDate)),
                          if (detail.endDate.trim().isNotEmpty)
                            _infoRow('End date', _iso(detail.endDate)),
                          if (detail.fromTime.trim().isNotEmpty ||
                              detail.toTime.trim().isNotEmpty)
                            _infoRow(
                              'Time',
                              '${detail.fromTime} - ${detail.toTime}'.trim(),
                            ),
                          if (detail.notes.trim().isNotEmpty)
                            _infoRow('Notes', detail.notes),
                          if (detail.reviewNote.trim().isNotEmpty)
                            _infoRow('Review note', detail.reviewNote),
                          if (detail.requesterName.trim().isNotEmpty)
                            _infoRow('Requester', detail.requesterName),
                          if (detail.reviewedByName.trim().isNotEmpty)
                            _infoRow('Reviewed by', detail.reviewedByName),
                        ],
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

  Widget _timelineRow({
    required ThemeData theme,
    required String title,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _iso(String value) {
    if (value.trim().isEmpty) return '-';
    return value.split('T').first;
  }

  String? _date(DateTime? value) {
    if (value == null) return null;
    final y = value.year.toString().padLeft(4, '0');
    final m = value.month.toString().padLeft(2, '0');
    final d = value.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
