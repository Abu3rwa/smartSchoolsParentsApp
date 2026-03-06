import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../localization/parent_localization.dart';
import '../../application/parent_messages_notifier.dart';
import '../../domain/parent_message.dart';
import 'teacher_list_tile.dart';

class ComposeTeacherMessageSheet extends StatefulWidget {
  const ComposeTeacherMessageSheet({super.key});

  @override
  State<ComposeTeacherMessageSheet> createState() => _ComposeTeacherMessageSheetState();
}

class _ComposeTeacherMessageSheetState extends State<ComposeTeacherMessageSheet> {
  bool _loadingTeachers = true;
  String _teacherLoadError = '';
  List<ParentMessageTeacherOption> _teachers = const [];
  String? _openingTeacherId;

  @override
  void initState() {
    super.initState();
    _loadTeachers();
  }

  Future<void> _loadTeachers() async {
    setState(() {
      _loadingTeachers = true;
      _teacherLoadError = '';
    });
    try {
      final items = await context.read<ParentMessagesNotifier>().getTeacherOptions(limit: 80);
      if (!mounted) return;
      setState(() {
        _teachers = items;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _teacherLoadError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingTeachers = false;
        });
      }
    }
  }

  Future<void> _openConversation(ParentMessageTeacherOption teacher) async {
    if (_openingTeacherId != null) return;
    setState(() {
      _openingTeacherId = teacher.id;
    });

    try {
      final threadId = await context.read<ParentMessagesNotifier>().startThreadWithTeacher(
        teacherUserId: teacher.id,
        body: 'Hi',
        subject: '',
      );

      if (!mounted) return;
      Navigator.of(context).pop(threadId);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'Could not open conversation: {error}',
              args: <String, String>{
                'error': e.toString().replaceFirst('Exception: ', ''),
              },
            ),
          ),
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _openingTeacherId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(0, 18, 0, bottomInset + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.tr('New Conversation'),
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const Divider(),
            if (_loadingTeachers)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_teacherLoadError.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _teacherLoadError,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _loadTeachers,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(context.tr('Retry')),
                    ),
                  ],
                ),
              )
            else if (_teachers.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  context.tr('No teachers available to message right now.'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _teachers.length,
                  itemBuilder: (context, index) {
                    final teacher = _teachers[index];
                    final isOpening = _openingTeacherId == teacher.id;
                    return TeacherListTile(
                      teacher: teacher,
                      enabled: _openingTeacherId == null,
                      isLoading: isOpening,
                      onTap: () => _openConversation(teacher),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
