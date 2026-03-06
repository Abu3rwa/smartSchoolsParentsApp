import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../application/attendance_requests_notifier.dart';
import '../data/attendance_requests_repository.dart' show AttendanceRequestItem;

class AttendanceRequestsPage extends StatefulWidget {
  const AttendanceRequestsPage({super.key});

  @override
  State<AttendanceRequestsPage> createState() => _AttendanceRequestsPageState();
}

class _AttendanceRequestsPageState extends State<AttendanceRequestsPage> {
  final ScrollController _scrollController = ScrollController();

  Widget _wrapContent(Widget child) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.maxContentWidth),
        child: child,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceRequestsNotifier>().load();
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < (position.maxScrollExtent - 180)) return;
    context.read<AttendanceRequestsNotifier>().loadMore();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<AttendanceRequestsNotifier>();
    final pendingCount = notifier.items
        .where((item) => item.status == 'pending')
        .length;
    final approvedCount = notifier.items
        .where((item) => item.status == 'approved')
        .length;
    final rejectedCount = notifier.items
        .where((item) => item.status == 'rejected')
        .length;
    final cancelledCount = notifier.items
        .where((item) => item.status == 'cancelled')
        .length;

    if (notifier.isLoading && notifier.items.isEmpty) {
      return ParentStateView.loading(
        message: context.tr('Loading attendance requests...'),
      );
    }

    if ((notifier.error ?? '').isNotEmpty && notifier.items.isEmpty) {
      return ParentStateView.error(
        title: context.tr('Could not load requests'),
        subtitle: notifier.error!,
        icon: Icons.wifi_off_rounded,
        onRetry: () => context.read<AttendanceRequestsNotifier>().load(force: true),
      );
    }

    if (notifier.items.isEmpty) {
      return _buildEmpty(context);
    }

    return RefreshIndicator(
      onRefresh: () =>
          context.read<AttendanceRequestsNotifier>().load(force: true),
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          100,
        ),
        itemCount:
            notifier.items.length +
            (notifier.isLoadingMore ? 1 : 0) +
            2, // +1 for hero row, +1 for summary row
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _wrapContent(ParentHeroBanner(
              title: pendingCount > 0
                  ? context.tr(
                      '{count} pending requests',
                      args: <String, String>{'count': '$pendingCount'},
                    )
                  : context.tr('Attendance requests'),
              subtitle: context.tr(
                'Track request decisions and keep records updated',
              ),
              icon: Icons.fact_check_outlined,
              trailing: FilledButton.tonalIcon(
                onPressed: () => context.push('/requests/new'),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(context.tr('New')),
                style: FilledButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                ),
              ),
            ));
          }

          // ── Summary row ─────────────────────────────────────────────────
          if (index == 1) {
            return _wrapContent(_SummaryRow(
              pending: pendingCount,
              approved: approvedCount,
              rejected: rejectedCount,
              cancelled: cancelledCount,
              total: notifier.items.length,
            ));
          }

          final normalizedIndex = index - 2;
          if (normalizedIndex >= notifier.items.length) {
            return _wrapContent(const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ));
          }

          final item = notifier.items[normalizedIndex];
          return _wrapContent(_RequestCard(
            item: item,
            onTap: () => context.push('/requests/${item.id}'),
            onCancel: () => _confirmCancel(context, item.id),
          ));
        },
      ),
    );
  }

  // ─── Empty ─────────────────────────────────────────────────────────────────

  Widget _buildEmpty(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () =>
          context.read<AttendanceRequestsNotifier>().load(force: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _wrapContent(
            ParentHeroBanner(
              title: context.tr('Attendance requests'),
              subtitle: context.tr(
                'Submit absence, leave, and time adjustment requests',
              ),
              icon: Icons.fact_check_outlined,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _wrapContent(
            ParentStateView.empty(
              title: context.tr('No attendance requests yet'),
              subtitle: context.tr(
                'Create a request to report absence, leave, or a time adjustment.',
              ),
              icon: Icons.fact_check_outlined,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _wrapContent(
            Center(
              child: FilledButton.icon(
                onPressed: () => context.push('/requests/new'),
                icon: const Icon(Icons.add_rounded),
                label: Text(context.tr('Create Request')),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Cancel dialog ─────────────────────────────────────────────────────────

  Future<void> _confirmCancel(BuildContext context, String requestId) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(context.tr('Cancel request?')),
          content: Text(
            context.tr(
              'This will cancel your pending attendance request. This cannot be undone.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.tr('Keep')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              child: Text(context.tr('Cancel Request')),
            ),
          ],
        );
      },
    );

    if (shouldCancel != true || !mounted) return;

    try {
      await context.read<AttendanceRequestsNotifier>().cancelRequest(
        requestId: requestId,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.tr('Request cancelled'))));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }
}

// ─── Summary row ──────────────────────────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.pending,
    required this.approved,
    required this.rejected,
    required this.cancelled,
    required this.total,
  });

  final int pending;
  final int approved;
  final int rejected;
  final int cancelled;
  final int total;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _SummaryChip(
            label: context.tr('Pending'),
            value: pending,
            color: AppColors.statusPending,
            pulse: pending > 0,
          ),
          const SizedBox(width: 8),
          _SummaryChip(
            label: context.tr('Approved'),
            value: approved,
            color: AppColors.statusApproved,
          ),
          const SizedBox(width: 8),
          _SummaryChip(
            label: context.tr('Rejected'),
            value: rejected,
            color: AppColors.statusRejected,
          ),
          const SizedBox(width: 8),
          _SummaryChip(
            label: context.tr('Cancelled'),
            value: cancelled,
            color: AppColors.statusCancelled,
          ),
          const SizedBox(width: 8),
          _SummaryChip(
            label: context.tr('Total'),
            value: total,
            color: AppColors.quickActionRequests,
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatefulWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
    this.pulse = false,
  });

  final String label;
  final int value;
  final Color color;
  final bool pulse;

  @override
  State<_SummaryChip> createState() => _SummaryChipState();
}

class _SummaryChipState extends State<_SummaryChip>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.pulse && widget.value > 0) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900),
        lowerBound: 0.45,
        upperBound: 1.0,
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _SummaryChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldPulse = widget.pulse && widget.value > 0;
    final wasPulsing = oldWidget.pulse && oldWidget.value > 0;

    if (shouldPulse == wasPulsing) return;

    _controller?.dispose();
    _controller = null;

    if (shouldPulse) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900),
        lowerBound: 0.45,
        upperBound: 1.0,
      )..repeat(reverse: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: widget.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${widget.value}',
            style: theme.textTheme.titleMedium?.copyWith(
              color: widget.color,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            widget.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: widget.color.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    if (_controller != null) {
      return FadeTransition(opacity: _controller!, child: chip);
    }
    return chip;
  }
}

// ─── Request card ─────────────────────────────────────────────────────────────

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.item,
    required this.onTap,
    required this.onCancel,
  });

  final AttendanceRequestItem item;
  final VoidCallback onTap;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = AppColors.forRequestStatus(item.status);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
            // Colored left accent border
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Colored left bar
                  Container(width: 4, color: statusColor),

                  // Card content
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  item.typeLabel,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _StatusBadge(
                                status: item.status,
                                color: statusColor,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 14,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                item.dateText,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          if (item.reviewNote.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                item.reviewNote,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                          if (item.status == 'pending') ...[
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: onCancel,
                                icon: const Icon(
                                  Icons.cancel_outlined,
                                  size: 16,
                                ),
                                label: Text(context.tr('Cancel')),
                                style: TextButton.styleFrom(
                                  foregroundColor: theme.colorScheme.error,
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Chevron
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.color});

  final String status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        _statusLabel(context, status),
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

String _statusLabel(BuildContext context, String status) {
  switch (status.trim().toLowerCase()) {
    case 'pending':
      return context.tr('Pending');
    case 'approved':
      return context.tr('Approved');
    case 'rejected':
      return context.tr('Rejected');
    case 'cancelled':
      return context.tr('Cancelled');
    default:
      return status.toUpperCase();
  }
}
