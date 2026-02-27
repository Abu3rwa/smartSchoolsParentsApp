import 'package:flutter/material.dart';

import '../../dashboard/data/parent_dashboard_repository.dart';

class HomeChildSwitcher extends StatelessWidget {
  const HomeChildSwitcher({
    super.key,
    required this.children,
    required this.selectedChildId,
    required this.onChanged,
  });

  final List<ParentDashboardChild> children;
  final String? selectedChildId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Child',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: children.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final child = children[index];
              final isSelected = child.id == selectedChildId;
              return ChoiceChip(
                label: Text(
                  child.name.trim().isEmpty ? 'Student ${index + 1}' : child.name,
                  overflow: TextOverflow.ellipsis,
                ),
                selected: isSelected,
                onSelected: (_) => onChanged(child.id),
                selectedColor: theme.colorScheme.primary.withValues(alpha: 0.15),
                labelStyle: theme.textTheme.labelLarge?.copyWith(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected
                        ? theme.colorScheme.primary.withValues(alpha: 0.35)
                        : theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              );
            },
          ),
        ),
      ],
    );
  }
}
