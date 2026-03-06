import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_colors.dart';

class HomeCollapsibleHeaderDelegate extends SliverPersistentHeaderDelegate {
  HomeCollapsibleHeaderDelegate({
    required this.firstName,
    required this.dateLabel,
    this.academicYear = '',
    this.unreadAlerts = 0,
    this.pendingRequests = 0,
    this.childrenCount = 0,
    this.maxHeaderExtent = 150,
    this.minHeaderExtent = 92,
  });

  final String firstName;
  final String dateLabel;
  final String academicYear;
  final int unreadAlerts;
  final int pendingRequests;
  final int childrenCount;
  final double maxHeaderExtent;
  final double minHeaderExtent;

  @override
  double get maxExtent => maxHeaderExtent;

  @override
  double get minExtent => minHeaderExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final theme = Theme.of(context);
    final t = ((shrinkOffset / (maxExtent - minExtent)).clamp(
      0.0,
      1.0,
    )).toDouble();
    final topPadding = MediaQuery.paddingOf(context).top;
    final horizontalPadding = lerpDouble(20, 16, t) ?? 16;
    final verticalPadding = lerpDouble(16, 10, t) ?? 10;
    final titleScale = lerpDouble(1.0, 0.86, t) ?? 1.0;
    final subtitleOpacity = (1.0 - (t * 0.85)).clamp(0.0, 1.0);
    final bottomSectionOpacity = (1.0 - (t * 1.0)).clamp(0.0, 1.0);
    final showBottomSection = t < 0.35;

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
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -28,
            right: -22,
            child: IgnorePointer(
              child: Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.09),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              topPadding + verticalPadding,
              horizontalPadding,
              12,
            ),
            child: ClipRect(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform.scale(
                              scale: titleScale,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '$_greetingEmoji  ${context.tr(
                                  'Good {greet}, {name}',
                                  args: <String, String>{
                                    'greet': context.tr(_greetOf()),
                                    'name': firstName,
                                  },
                                )}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (showBottomSection) ...[
                              const SizedBox(height: 4),
                              Opacity(
                                opacity: subtitleOpacity,
                                child: Text(
                                  dateLabel,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.82),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (showBottomSection && academicYear.trim().isNotEmpty)
                        Opacity(
                          opacity: bottomSectionOpacity,
                          child: Container(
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
                        ),
                    ],
                  ),
                  if (showBottomSection) ...[
                    const SizedBox(height: 18),
                    Opacity(
                      opacity: bottomSectionOpacity,
                      child: Row(
                        children: [
                          _HeaderStat(
                            icon: Icons.notifications_outlined,
                            label: context.tr('Unread'),
                            value: unreadAlerts,
                            accent: unreadAlerts > 0,
                            accentColor: Colors.amber.shade300,
                          ),
                          const SizedBox(width: 10),
                          _HeaderStat(
                            icon: Icons.fact_check_outlined,
                            label: context.tr('Pending'),
                            value: pendingRequests,
                            accent: pendingRequests > 0,
                            accentColor: const Color(0xFFFCA5A5),
                          ),
                          const SizedBox(width: 10),
                          _HeaderStat(
                            icon: Icons.groups_2_outlined,
                            label: context.tr('Children'),
                            value: childrenCount,
                            accent: false,
                            accentColor: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _greetOf() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 18) return 'Afternoon';
    return 'Evening';
  }

  String get _greetingEmoji {
    final hour = DateTime.now().hour;
    if (hour < 12) return '🌅';
    if (hour < 18) return '☀️';
    return '🌙';
  }

  @override
  bool shouldRebuild(covariant HomeCollapsibleHeaderDelegate oldDelegate) {
    return oldDelegate.firstName != firstName ||
        oldDelegate.dateLabel != dateLabel ||
        oldDelegate.academicYear != academicYear ||
        oldDelegate.unreadAlerts != unreadAlerts ||
        oldDelegate.pendingRequests != pendingRequests ||
        oldDelegate.childrenCount != childrenCount ||
        oldDelegate.maxHeaderExtent != maxHeaderExtent ||
        oldDelegate.minHeaderExtent != minHeaderExtent;
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.accentColor,
  });

  final IconData icon;
  final String label;
  final int value;
  final bool accent;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final color = accent ? accentColor : Colors.white.withValues(alpha: 0.7);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(
          '$value',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
