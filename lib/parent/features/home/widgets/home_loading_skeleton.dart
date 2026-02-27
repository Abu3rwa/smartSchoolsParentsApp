import 'package:flutter/material.dart';

class HomeLoadingSkeleton extends StatelessWidget {
  const HomeLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        _block(
          theme,
          height: 164,
          radius: const BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _block(theme, height: 88, radius: BorderRadius.circular(16)),
              const SizedBox(height: 12),
              _block(theme, height: 44, radius: BorderRadius.circular(12)),
              const SizedBox(height: 12),
              _block(theme, height: 184, radius: BorderRadius.circular(20)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _block(theme, height: 76, radius: BorderRadius.circular(14)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _block(theme, height: 76, radius: BorderRadius.circular(14)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _block(theme, height: 76, radius: BorderRadius.circular(14)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _block(theme, height: 76, radius: BorderRadius.circular(14)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _block(theme, height: 180, radius: BorderRadius.circular(20)),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _block(
    ThemeData theme, {
    required double height,
    required BorderRadius radius,
  }) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.56),
        borderRadius: radius,
      ),
    );
  }
}
