import 'package:flutter/material.dart';

import '../../domain/parent_message.dart';

class TeacherListTile extends StatelessWidget {
  const TeacherListTile({
    super.key,
    required this.teacher,
    required this.onTap,
    this.enabled = true,
    this.isLoading = false,
  });

  final ParentMessageTeacherOption teacher;
  final VoidCallback onTap;
  final bool enabled;
  final bool isLoading;

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initials = _getInitials(teacher.displayName);
    final subjectLabels = teacher.classLabels.take(3).toList(growable: false);
    final hasSubjects = subjectLabels.isNotEmpty;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      isThreeLine: hasSubjects,
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Text(
          initials,
          style: TextStyle(
            color: theme.colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      title: Text(
        teacher.displayName,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: hasSubjects
          ? Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: subjectLabels
                    .map(
                      (subject) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          subject,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
            )
          : null,
      trailing: Icon(
        isLoading ? Icons.hourglass_top_rounded : Icons.chevron_right,
        color: isLoading ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
      ),
      onTap: enabled ? onTap : null,
    );
  }
}
