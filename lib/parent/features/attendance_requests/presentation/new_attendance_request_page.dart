import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/application/parent_session_controller.dart';
import '../../../localization/parent_localization.dart';
import '../../shared/presentation/school_logo_badge.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../application/attendance_requests_notifier.dart';
import '../data/attendance_requests_repository.dart';

class NewAttendanceRequestPage extends StatefulWidget {
  const NewAttendanceRequestPage({super.key});

  @override
  State<NewAttendanceRequestPage> createState() =>
      _NewAttendanceRequestPageState();
}

class _NewAttendanceRequestPageState extends State<NewAttendanceRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  String? _selectedTypeId;
  String? _selectedStudentId;
  DateTime? _selectedDate;
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;
  TimeOfDay? _selectedFromTime;
  TimeOfDay? _selectedToTime;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceRequestsNotifier>().loadRequestTypes();
      context.read<AttendanceRequestsNotifier>().loadEligibleStudents();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // FIXED: Proper null safety with explicit null checks
    if (!_formKey.currentState!.validate()) return;
    final notifier = context.read<AttendanceRequestsNotifier>();
    final selectedType = _resolveSelectedType(notifier);

    // FIXED: Add explicit null check for selectedType
    if (selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Please select a request type'))),
      );
      return;
    }

    final useDateRange = selectedType.useDateRange == true;

    // FIXED: Ensure proper null checks for date range scenario
    if (useDateRange) {
      if (_selectedStartDate == null || _selectedEndDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Please select a start and end date')),
          ),
        );
        return;
      }
      // Use null-asserted values only after confirmed non-null
      final startDate = _selectedStartDate!;
      final endDate = _selectedEndDate!;
      if (endDate.isBefore(startDate)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('End date must be after start date')),
          ),
        );
        return;
      }
    } else if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Please select a date'))),
      );
      return;
    } else if (_selectedFromTime == null || _selectedToTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Please select from and to time'))),
      );
      return;
    } else {
      // Use null-asserted values only after confirmed non-null
      final fromTime = _selectedFromTime!;
      final toTime = _selectedToTime!;
      if (_toMinutes(toTime) <= _toMinutes(fromTime)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('To time must be later than from time')),
          ),
        );
        return;
      }
    }

    // FIXED: Validate required fields before using values
    if (_selectedTypeId == null || _selectedTypeId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Please select a request type'))),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // FIXED: Use null-coalescing operator for safe fallback
      final requestDate = useDateRange
          ? (_selectedStartDate ?? DateTime.now())
          : (_selectedDate ?? DateTime.now());

      await notifier.createRequest(
        // FIXED: Use null-coalescing to provide a valid fallback
        requestTypeId: _selectedTypeId!,
        useDateRange: useDateRange,
        requestDate: requestDate,
        startDate: _selectedStartDate,
        endDate: _selectedEndDate,
        fromTime: _formatTime(_selectedFromTime),
        toTime: _formatTime(_selectedToTime),
        studentId: _selectedStudentId,
        notes: _notesController.text.trim(),
      );
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Request submitted successfully'))),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now.subtract(const Duration(days: 60)),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedStartDate ?? now,
      firstDate: now.subtract(const Duration(days: 60)),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _selectedStartDate = picked);
    }
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedEndDate ?? _selectedStartDate ?? now,
      firstDate: now.subtract(const Duration(days: 60)),
      lastDate: now.add(const Duration(days: 120)),
    );
    if (picked != null) {
      setState(() => _selectedEndDate = picked);
    }
  }

  Future<void> _pickFromTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedFromTime ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null) {
      setState(() => _selectedFromTime = picked);
    }
  }

  Future<void> _pickToTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedToTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      setState(() => _selectedToTime = picked);
    }
  }

  AttendanceRequestTypeItem? _resolveSelectedType(
    AttendanceRequestsNotifier notifier,
  ) {
    final id = _selectedTypeId;
    if (id == null) return null;
    for (final type in notifier.requestTypes) {
      if (type.id == id) return type;
    }
    return null;
  }

  int _toMinutes(TimeOfDay value) => value.hour * 60 + value.minute;

  String? _formatTime(TimeOfDay? value) {
    if (value == null) return null;
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notifier = context.watch<AttendanceRequestsNotifier>();
    final session = context.watch<ParentSessionController>();
    final selectedType = _resolveSelectedType(notifier);
    final useDateRange = selectedType?.useDateRange == true;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: theme.textTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
        flexibleSpace: Container(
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
        ),
        title: Row(
          children: [
            SchoolLogoBadge(logoUrl: session.user?.schoolLogoUrl),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.tr('New Attendance Request'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            100,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppLayout.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Step indicator ────────────────────────────────────────────
                  _StepIndicator(currentStep: _currentStep()),
                  const SizedBox(height: 20),

                  // ── P0 info card ──────────────────────────────────────────────
                  _InfoCard(
                    icon: Icons.info_outline_rounded,
                    text: context.tr(
                      'Requests are reviewed by your school administrator. You can cancel a pending request before it is processed.',
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Step 1: Type ──────────────────────────────────────────────
                  _SectionLabel(
                    theme: theme,
                    label: context.tr('1. Request Type'),
                  ),
                  const SizedBox(height: 8),
                  if (notifier.isLoadingTypes)
                    const Center(child: CircularProgressIndicator())
                  else if ((notifier.typesError ?? '').isNotEmpty)
                    _InlineError(
                      message: notifier.typesError!,
                      onRetry: notifier.loadRequestTypes,
                    )
                  else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
                        child: DropdownButtonFormField<String>(
                          value: _selectedTypeId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.category_outlined),
                            hintText: context.tr('Choose a request type'),
                            labelText: context.tr('Request Type'),
                            fillColor: Colors.transparent,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: notifier.requestTypes
                              .map(
                                (type) => DropdownMenuItem<String>(
                                  value: type.id,
                                  child: Text(type.label),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (value) => setState(() {
                            _selectedTypeId = value;
                            _selectedDate = null;
                            _selectedStartDate = null;
                            _selectedEndDate = null;
                            _selectedFromTime = null;
                            _selectedToTime = null;
                          }),
                          validator: (value) => (value == null || value.isEmpty)
                              ? context.tr('Please select a request type')
                              : null,
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // ── Step 1: Student ───────────────────────────────────────────
                  _SectionLabel(theme: theme, label: context.tr('2. Student')),
                  const SizedBox(height: 8),
                  if (notifier.isLoadingStudents)
                    const Center(child: CircularProgressIndicator())
                  else if ((notifier.studentsError ?? '').isNotEmpty)
                    _InlineError(
                      message: notifier.studentsError!,
                      onRetry: notifier.loadEligibleStudents,
                    )
                  else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
                        child: DropdownButtonFormField<String>(
                          value: _selectedStudentId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.child_friendly_outlined,
                            ),
                            hintText: context.tr('Select student'),
                            labelText: context.tr('Student'),
                            fillColor: Colors.transparent,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: notifier.eligibleStudents
                              .map(
                                (student) => DropdownMenuItem<String>(
                                  value: student.id,
                                  child: Text(student.name),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (value) =>
                              setState(() => _selectedStudentId = value),
                          validator: (value) => (value == null || value.isEmpty)
                              ? context.tr('Please select a student')
                              : null,
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // ── Step 2: Date ──────────────────────────────────────────────
                  _SectionLabel(
                    theme: theme,
                    label: useDateRange
                        ? context.tr('3. Date Range')
                        : context.tr('3. Date'),
                  ),
                  const SizedBox(height: 8),
                  if (useDateRange)
                    Column(
                      children: [
                        _DatePickerCard(
                          label: context.tr('Start date'),
                          selectedDate: _selectedStartDate,
                          onTap: _pickStartDate,
                        ),
                        const SizedBox(height: 12),
                        _DatePickerCard(
                          label: context.tr('End date'),
                          selectedDate: _selectedEndDate,
                          onTap: _pickEndDate,
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _DatePickerCard(
                          selectedDate: _selectedDate,
                          onTap: _pickDate,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _TimePickerCard(
                                label: context.tr('From time'),
                                selectedTime: _selectedFromTime,
                                onTap: _pickFromTime,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _TimePickerCard(
                                label: context.tr('To time'),
                                selectedTime: _selectedToTime,
                                onTap: _pickToTime,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),

                  // ── Step 2: Notes ─────────────────────────────────────────────
                  _SectionLabel(
                    theme: theme,
                    label: context.tr('4. Notes (optional)'),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
                      child: TextFormField(
                        controller: _notesController,
                        maxLines: 4,
                        minLines: 3,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: context.tr(
                            'Describe the reason for this request (optional)…',
                          ),
                          alignLabelWithHint: true,
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(bottom: 52),
                            child: Icon(Icons.edit_note_rounded),
                          ),
                          fillColor: Colors.transparent,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── Submit button ─────────────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isSubmitting ? null : _submit,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded),
                      label: Text(
                        _isSubmitting
                            ? context.tr('Submitting…')
                            : context.tr('Submit Request'),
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

  int _currentStep() {
    if ((_selectedStartDate != null && _selectedEndDate != null) ||
        (_selectedDate != null &&
            _selectedFromTime != null &&
            _selectedToTime != null)) {
      return 2;
    }
    if (_selectedTypeId != null && _selectedStudentId != null) return 1;
    return 0;
  }
}

// ─── Step indicator ────────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final steps = <String>[
      context.tr('Type & Student'),
      context.tr('Date & Notes'),
      context.tr('Review'),
    ];

    return Row(
      children: steps
          .asMap()
          .entries
          .map((entry) {
            final i = entry.key;
            final label = entry.value;
            final isDone = currentStep > i;
            final isActive = currentStep == i;
            final color = isDone || isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant;

            return Expanded(
              child: Row(
                children: [
                  if (i > 0)
                    Expanded(
                      child: Container(
                        height: 2,
                        color: isDone
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant.withValues(
                                alpha: 0.5,
                              ),
                      ),
                    ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isDone
                              ? theme.colorScheme.primary
                              : isActive
                              ? theme.colorScheme.primary.withValues(
                                  alpha: 0.15,
                                )
                              : theme.colorScheme.surfaceContainerHighest,
                          shape: BoxShape.circle,
                          border: Border.all(color: color, width: 1.5),
                        ),
                        child: Center(
                          child: isDone
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: Colors.white,
                                )
                              : Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    color: isActive
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isActive || isDone
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: isActive
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ],
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

// ─── Section label ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.theme, required this.label});

  final ThemeData theme;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        letterSpacing: 0.2,
      ),
    );
  }
}

// ─── Date picker card ─────────────────────────────────────────────────────────

class _DatePickerCard extends StatelessWidget {
  const _DatePickerCard({
    required this.selectedDate,
    required this.onTap,
    this.label,
  });

  final DateTime? selectedDate;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDate = selectedDate != null;
    final displayText = hasDate
        ? context.formatLongDate(selectedDate!)
        : context.tr('Tap to select a date');
    final headerText =
        label ??
        (hasDate ? context.tr('Selected Date') : context.tr('Request Date'));

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: hasDate
                      ? theme.colorScheme.primary.withValues(alpha: 0.1)
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: hasDate
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headerText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayText,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: hasDate
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.edit_calendar_rounded,
                color: theme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimePickerCard extends StatelessWidget {
  const _TimePickerCard({
    required this.label,
    required this.selectedTime,
    required this.onTap,
  });

  final String label;
  final TimeOfDay? selectedTime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasTime = selectedTime != null;
    final displayText = hasTime
        ? MaterialLocalizations.of(
            context,
          ).formatTimeOfDay(selectedTime!, alwaysUse24HourFormat: true)
        : context.tr('Select time');

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: hasTime
                      ? theme.colorScheme.primary.withValues(alpha: 0.1)
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.schedule_rounded,
                  size: 18,
                  color: hasTime
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      displayText,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: hasTime
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
            TextButton(onPressed: onRetry, child: Text(context.tr('Retry'))),
          ],
        ),
      ),
    );
  }
}

// ─── Info card ────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
