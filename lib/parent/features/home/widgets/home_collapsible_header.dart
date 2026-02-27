import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';

class HomeCollapsibleHeaderDelegate extends SliverPersistentHeaderDelegate {
  HomeCollapsibleHeaderDelegate({
    required this.firstName,
    required this.dateLabel,
    this.maxHeaderExtent = 168,
    this.minHeaderExtent = 92,
  });

  final String firstName;
  final String dateLabel;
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
    final horizontalPadding = lerpDouble(18, 16, t) ?? 16;
    final verticalPadding = lerpDouble(16, 10, t) ?? 10;
    final titleScale = lerpDouble(1.0, 0.86, t) ?? 1.0;
    final subtitleOpacity = (1.0 - (t * 0.85)).clamp(0.0, 1.0);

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Transform.scale(
                  scale: titleScale,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Good ${_greetOf()}, $firstName',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 6),
                Opacity(
                  opacity: subtitleOpacity,
                  child: Text(
                    dateLabel,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _greetOf() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 18) return 'afternoon';
    return 'evening';
  }

  @override
  bool shouldRebuild(covariant HomeCollapsibleHeaderDelegate oldDelegate) {
    return oldDelegate.firstName != firstName ||
        oldDelegate.dateLabel != dateLabel ||
        oldDelegate.maxHeaderExtent != maxHeaderExtent ||
        oldDelegate.minHeaderExtent != minHeaderExtent;
  }
}
