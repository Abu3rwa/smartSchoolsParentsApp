import 'package:flutter/material.dart';

import '../../../../localization/parent_localization.dart';

class UpdateFilterBar extends StatelessWidget {
  const UpdateFilterBar({
    super.key,
    required this.children,
    required this.selectedChildId,
    required this.onChildSelected,
    required this.typeOptions,
    required this.selectedType,
    required this.onTypeSelected,
    required this.unreadOnly,
    required this.onUnreadOnlyChanged,
  });

  final List<UpdateChildOption> children;
  final String? selectedChildId;
  final ValueChanged<String?> onChildSelected;
  final List<UpdateTypeOption> typeOptions;
  final String? selectedType;
  final ValueChanged<String?> onTypeSelected;
  final bool unreadOnly;
  final ValueChanged<bool> onUnreadOnlyChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasChildren = children.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Child filter row ──────────────────────────────────────────────
        if (hasChildren) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _ChildChip(
                  label: context.tr('All'),
                  icon: Icons.people_outline,
                  selected: selectedChildId == null,
                  onTap: () => onChildSelected(null),
                  theme: theme,
                ),
                const SizedBox(width: 8),
                ...children.asMap().entries.map((entry) {
                  final child = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _ChildChip(
                      label: child.label,
                      icon: Icons.child_care_outlined,
                      selected: selectedChildId == child.id,
                      onTap: () => onChildSelected(child.id),
                      theme: theme,
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        // ── Type + Unread row ─────────────────────────────────────────────
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // Unread toggle chip
              _FilterToggleChip(
                label: context.tr('Unread only'),
                icon: Icons.mark_email_unread_outlined,
                selected: unreadOnly,
                onTap: () => onUnreadOnlyChanged(!unreadOnly),
                theme: theme,
              ),
              const SizedBox(width: 8),
              // All types chip
              _TypeChip(
                label: context.tr('All types'),
                icon: Icons.filter_list_rounded,
                selected: selectedType == null,
                onTap: () => onTypeSelected(null),
                theme: theme,
              ),
              const SizedBox(width: 8),
              ...typeOptions.map((option) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _TypeChip(
                      label: option.label,
                      icon: option.icon,
                      selected: selectedType == option.value,
                      onTap: () => onTypeSelected(option.value),
                      theme: theme,
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Child chip ───────────────────────────────────────────────────────────────

class _ChildChip extends StatelessWidget {
  const _ChildChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.theme,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.22),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? Colors.white : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Type chip ────────────────────────────────────────────────────────────────

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.theme,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.secondaryContainer
              : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? theme.colorScheme.secondary.withValues(alpha: 0.6)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected
                  ? theme.colorScheme.onSecondaryContainer
                  : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? theme.colorScheme.onSecondaryContainer
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Unread toggle chip ───────────────────────────────────────────────────────

class _FilterToggleChip extends StatelessWidget {
  const _FilterToggleChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.theme,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.tertiaryContainer
              : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? theme.colorScheme.tertiary.withValues(alpha: 0.6)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected
                  ? theme.colorScheme.onTertiaryContainer
                  : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? theme.colorScheme.onTertiaryContainer
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Data classes ─────────────────────────────────────────────────────────────

class UpdateChildOption {
  const UpdateChildOption({
    required this.id,
    required this.label,
  });

  final String id;
  final String label;
}

class UpdateTypeOption {
  const UpdateTypeOption({
    required this.value,
    required this.label,
    this.icon = Icons.label_outline,
  });

  final String value;
  final String label;
  final IconData icon;
}
