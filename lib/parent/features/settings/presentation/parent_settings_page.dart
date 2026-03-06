import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_spacing.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../data/parent_settings_repository.dart';

class ParentSettingsPage extends StatefulWidget {
  const ParentSettingsPage({super.key});

  @override
  State<ParentSettingsPage> createState() => _ParentSettingsPageState();
}

class _ParentSettingsPageState extends State<ParentSettingsPage> {
  ParentSettings? _settings;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await context.read<ParentSettingsRepository>().getSettings();
      if (!mounted) return;
      context.read<ParentLocaleController>().setLocaleCode(data.language);
      setState(() {
        _settings = data;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    final current = _settings;
    if (current == null || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final next =
          await context.read<ParentSettingsRepository>().updateSettings(current);
      if (!mounted) return;
      setState(() {
        _settings = next;
      });
      context.read<ParentLocaleController>().setLocaleCode(next.language);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Settings saved'))),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading && _settings == null) {
      return ParentStateView.loading(message: context.tr('Loading settings...'));
    }

    if ((_error ?? '').isNotEmpty && _settings == null) {
      return ParentStateView.error(
        title: context.tr('Could not load settings'),
        subtitle: _error!,
        onRetry: _load,
      );
    }

    final settings = _settings;
    if (settings == null) {
      return const SizedBox.shrink();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.maxContentWidth),
            child: Column(
              children: [
                ParentHeroBanner(
                  title: context.tr('Preferences'),
                  subtitle: context.tr(
                    'Control notifications and language settings',
                  ),
                  icon: Icons.tune_rounded,
                  trailing: FilledButton.tonal(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                    ),
                    child: Text(
                      _saving ? context.tr('Saving...') : context.tr('Save'),
                    ),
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
                          title: context.tr('Language'),
                          subtitle: context.tr('Choose your preferred app language'),
                          icon: Icons.translate_rounded,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<String>(
                          value: settings.language,
                          items: [
                            DropdownMenuItem(
                              value: 'en',
                              child: Text(context.tr('English')),
                            ),
                            DropdownMenuItem(
                              value: 'ar',
                              child: Text(context.tr('Arabic')),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null || value.trim().isEmpty) return;
                            context.read<ParentLocaleController>().setLocaleCode(
                              value,
                            );
                            setState(() {
                              _settings = settings.copyWith(language: value);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: Column(
                      children: [
                        _SettingTile(
                          label: context.tr('Push notifications'),
                          value: settings.push,
                          onChanged: (value) {
                            setState(() {
                              _settings = settings.copyWith(push: value);
                            });
                          },
                        ),
                        _SettingTile(
                          label: context.tr('Email notifications'),
                          value: settings.email,
                          onChanged: (value) {
                            setState(() {
                              _settings = settings.copyWith(email: value);
                            });
                          },
                        ),
                        _SettingTile(
                          label: context.tr('Attendance alerts'),
                          value: settings.attendance,
                          onChanged: (value) {
                            setState(() {
                              _settings = settings.copyWith(attendance: value);
                            });
                          },
                        ),
                        _SettingTile(
                          label: context.tr('Grades alerts'),
                          value: settings.grades,
                          onChanged: (value) {
                            setState(() {
                              _settings = settings.copyWith(grades: value);
                            });
                          },
                        ),
                        _SettingTile(
                          label: context.tr('Homework alerts'),
                          value: settings.homework,
                          onChanged: (value) {
                            setState(() {
                              _settings = settings.copyWith(homework: value);
                            });
                          },
                        ),
                        _SettingTile(
                          label: context.tr('Reports alerts'),
                          value: settings.reports,
                          onChanged: (value) {
                            setState(() {
                              _settings = settings.copyWith(reports: value);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                if ((_error ?? '').isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      _saving
                          ? context.tr('Saving...')
                          : context.tr('Save Settings'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      title: Text(label),
      value: value,
      onChanged: onChanged,
    );
  }
}
