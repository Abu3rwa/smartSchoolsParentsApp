import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../theme/app_spacing.dart';

class DeviceTokensDebugPage extends StatefulWidget {
  const DeviceTokensDebugPage({super.key});

  @override
  State<DeviceTokensDebugPage> createState() => _DeviceTokensDebugPageState();
}

class _DeviceTokensDebugPageState extends State<DeviceTokensDebugPage> {
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _payload;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiClient>();
      final response = await api.getJson(
        '/api/devices/me',
        query: const {'includeInactive': 'true'},
      );
      final data = response['data'];
      setState(() {
        _payload = data is Map<String, dynamic> ? data : <String, dynamic>{};
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Map<String, dynamic> get _summary {
    final map = _payload?['summary'];
    return map is Map<String, dynamic> ? map : const <String, dynamic>{};
  }

  List<Map<String, dynamic>> get _tokens {
    final list = _payload?['tokens'];
    if (list is! List) return const <Map<String, dynamic>>[];
    return list.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading && _payload == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if ((_error ?? '').isNotEmpty && _payload == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 28,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Device Tokens Debug',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Refresh',
                onPressed: _loading ? null : _load,
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if ((_error ?? '').isNotEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Summary',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Total: ${_summary['total'] ?? 0}'),
                  Text('Active: ${_summary['active'] ?? 0}'),
                  Text('Inactive: ${_summary['inactive'] ?? 0}'),
                  Text('Has active token: ${_summary['hasActiveToken'] ?? false}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Tokens (${_tokens.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (_tokens.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  'No token records found for this user.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else
            ..._tokens.map((row) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${row['platform'] ?? 'unknown'} • ${row['active'] == true ? 'active' : 'inactive'}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text('Token: ${row['tokenPreview'] ?? ''}'),
                      Text('Last seen: ${row['lastSeen'] ?? '-'}'),
                      Text('Updated: ${row['updatedAt'] ?? '-'}'),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
