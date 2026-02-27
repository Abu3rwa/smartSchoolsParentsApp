import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../dashboard/application/parent_dashboard_notifier.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../application/updates_notifier.dart';
import '../domain/parent_update.dart';

class UpdateDetailPage extends StatefulWidget {
  const UpdateDetailPage({super.key, required this.updateId});

  final String updateId;

  @override
  State<UpdateDetailPage> createState() => _UpdateDetailPageState();
}

class _UpdateDetailPageState extends State<UpdateDetailPage> {
  ParentUpdate? _update;
  bool _loading = true;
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

    final updatesNotifier = context.read<UpdatesNotifier>();
    final loaded = await updatesNotifier.loadUpdateById(widget.updateId);
    if (!mounted) return;

    if (loaded == null) {
      setState(() {
        _loading = false;
        _error = 'Could not load this update.';
      });
      return;
    }

    var next = loaded;
    if (!loaded.isRead) {
      try {
        final marked = await updatesNotifier.markAsRead(loaded.id);
        if (marked) {
          next = loaded.copyWith(isRead: true);
          updatesNotifier.upsertUpdate(next);
          if (mounted) {
            await context.read<ParentDashboardNotifier>().load(force: true);
          }
        }
      } catch (_) {
        // Keep details page resilient if read-status sync fails.
      }
    }

    if (!mounted) return;
    setState(() {
      _update = next;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) {
      return const ParentStateView.loading(message: 'Loading update...');
    }

    if ((_error ?? '').isNotEmpty) {
      return ParentStateView.error(
        title: 'Could not load update',
        subtitle: _error!,
        onRetry: _load,
      );
    }

    final update = _update;
    if (update == null) {
      return const ParentStateView.empty(
        title: 'No update found',
        subtitle: 'This update is unavailable right now.',
      );
    }

    final htmlContent = update.htmlContent.trim();
    final fallbackText = update.message.trim().isNotEmpty
        ? update.message
        : update.preview;
    final typeColor = AppColors.forUpdateType(update.type);

    return ColoredBox(
      color: Colors.white,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          0,
          0,
          0,
          0,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppLayout.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: _UpdateHeaderCard(update: update, typeColor: typeColor),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ContentCard(
                    htmlContent: _sanitizeHtmlForRender(htmlContent),
                    fallbackText: fallbackText,
                    theme: theme,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _sanitizeHtmlForRender(String value) {
    if (value.trim().isEmpty) return '';

    final strippedScripts = value.replaceAll(
      RegExp(r'<script[^>]*>.*?</script>', caseSensitive: false, dotAll: true),
      '',
    );
    final strippedInlineHandlers = strippedScripts.replaceAll(
      RegExp(
        r'''\son[a-z]+\s*=\s*(".*?"|'.*?'|[^\s>]+)''',
        caseSensitive: false,
        dotAll: true,
      ),
      '',
    );
    final strippedJavascriptUrls = strippedInlineHandlers.replaceAll(
      RegExp(
        r'''(href|src)\s*=\s*(['"])\s*javascript:[^'"]*\2''',
        caseSensitive: false,
      ),
      r'$1="#"',
    );
    final strippedDangerousTags = strippedJavascriptUrls.replaceAll(
      RegExp(
        r'</?(iframe|object|embed|form|input|button|textarea|select)\b[^>]*>',
        caseSensitive: false,
        dotAll: true,
      ),
      '',
    );

    const viewportMeta =
        '<meta name="viewport" content="width=device-width, initial-scale=1.0, minimum-scale=1.0, viewport-fit=cover" />';
    const mobileCss = '''
<style id="parent-mobile-email-css">
  html, body {
    margin: 0 !important;
    padding: 12px !important;
    width: 100% !important;
    max-width: 100% !important;
    overflow-x: hidden !important;
    background: #ffffff !important;
    -webkit-text-size-adjust: 100%;
    text-size-adjust: 100%;
  }
  *, *::before, *::after {
    box-sizing: border-box !important;
    max-width: 100% !important;
    box-shadow: none !important;
    text-shadow: none !important;
    filter: none !important;
  }
  img, video, iframe {
    max-width: 100% !important;
    height: auto !important;
  }
  table {
    width: 100% !important;
    max-width: 100% !important;
    table-layout: fixed !important;
    border-collapse: collapse !important;
  }
  td, th {
    word-break: break-word !important;
    overflow-wrap: anywhere !important;
  }
  [style*="max-width"] {
    max-width: 100% !important;
  }
  [style*="min-width"] {
    min-width: 0 !important;
  }
  [style*="margin: 0 auto"], [style*="margin:0 auto"] {
    margin-left: 0 !important;
    margin-right: 0 !important;
  }
</style>
''';

    final hasHtmlTag = RegExp(
      r'<html[\s>]',
      caseSensitive: false,
    ).hasMatch(strippedDangerousTags);
    if (!hasHtmlTag) {
      return '''
<!doctype html>
<html>
  <head>
    $viewportMeta
    $mobileCss
  </head>
  <body>
    $strippedDangerousTags
  </body>
</html>
''';
    }

    var html = strippedDangerousTags;
    final hasViewport = RegExp(
      r"""<meta[^>]*name=["']viewport["']""",
      caseSensitive: false,
    ).hasMatch(html);
    if (!hasViewport) {
      html = _injectIntoHead(html, viewportMeta);
    }

    if (!html.contains('parent-mobile-email-css')) {
      html = _injectIntoHead(html, mobileCss);
    }
    return html;
  }

  String _injectIntoHead(String html, String chunk) {
    final headClose = RegExp(r'</head>', caseSensitive: false).firstMatch(html);
    if (headClose != null) {
      return html.replaceRange(headClose.start, headClose.start, '$chunk\n');
    }

    final headOpen = RegExp(
      r'<head[^>]*>',
      caseSensitive: false,
    ).firstMatch(html);
    if (headOpen != null) {
      return html.replaceRange(headOpen.end, headOpen.end, '\n$chunk\n');
    }

    return '''
<head>
$chunk
</head>
$html
''';
  }
}

class _UpdateHeaderCard extends StatelessWidget {
  const _UpdateHeaderCard({
    required this.update,
    required this.typeColor,
  });

  final ParentUpdate update;
  final Color typeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final childName = update.childName.trim().isEmpty
        ? 'Student'
        : update.childName.trim();
    final childLabel = [
      childName,
      if (update.childGrade.trim().isNotEmpty) update.childGrade.trim(),
      if (update.childSection.trim().isNotEmpty) update.childSection.trim(),
    ].join(' · ');
    final subject = update.subject.trim().isEmpty
        ? _updateTypeLabel(update.type)
        : update.subject.trim();
    final createdAtLabel = _friendlyDateLabel(update.createdAt);
    final normalizedDeliveryStatus = update.deliveryStatus.trim().toLowerCase();
    final deliveryStatus = normalizedDeliveryStatus.isEmpty
        ? 'Delivered'
        : _titleCase(update.deliveryStatus);
    final deliveryColor = normalizedDeliveryStatus == 'failed'
        ? theme.colorScheme.error
        : theme.colorScheme.primary;
    final showDeliveryStatusPill = !(update.isRead && normalizedDeliveryStatus == 'read');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      margin: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            typeColor.withValues(alpha: 0.18),
            theme.colorScheme.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: typeColor.withValues(alpha: 0.24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
         
           Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: theme.colorScheme.onSurface,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  childLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                   
                    StatusPill(
                      label: update.isRead ? 'Read' : 'New',
                      color: update.isRead ? theme.colorScheme.primary : typeColor,
                    ),
                    if (showDeliveryStatusPill)
                      StatusPill(label: deliveryStatus, color: deliveryColor),
                    if (createdAtLabel.isNotEmpty)
                      StatusPill(
                        label: createdAtLabel,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  const _ContentCard({
    required this.htmlContent,
    required this.fallbackText,
    required this.theme,
  });

  final String htmlContent;
  final String fallbackText;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: htmlContent.isNotEmpty
          ? EdgeInsets.zero
          : const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: htmlContent.isNotEmpty
          ? _HtmlEmailWebView(htmlContent: htmlContent, theme: theme)
          : SelectionArea(
              child: Text(
                fallbackText.trim().isEmpty
                    ? 'No content available for this update.'
                    : fallbackText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.6,
                  color: fallbackText.trim().isEmpty
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.colorScheme.onSurface,
                ),
              ),
            ),
    );
  }
}

String _updateTypeLabel(String type) {
  switch (type) {
    case 'grade_update':
      return 'Grade Update';
    case 'attendance':
      return 'Attendance';
    case 'announcement':
      return 'Announcement';
    case 'daily_report':
      return 'Daily Report';
    case 'monthly_report':
      return 'Monthly Report';
    case 'ai_report':
      return 'AI Report';
    case 'daily_classwork_update':
      return 'Classwork';
    case 'homework_posted':
    case 'assignment_posted':
      return 'Homework Posted';
    case 'homework_due_reminder':
      return 'Homework Due';
    case 'homework_graded':
    case 'assignment_graded':
      return 'Homework Graded';
    case 'attendance_request':
      return 'Request Update';
    case 'attendance_request_status':
      return 'Request Status';
    default:
      return 'School Update';
  }
}

IconData _updateTypeIcon(String type) {
  switch (type) {
    case 'grade_update':
      return Icons.grade_outlined;
    case 'attendance':
      return Icons.how_to_reg_outlined;
    case 'announcement':
      return Icons.campaign_outlined;
    case 'daily_report':
      return Icons.today_outlined;
    case 'monthly_report':
      return Icons.calendar_month_outlined;
    case 'ai_report':
      return Icons.auto_awesome_outlined;
    case 'daily_classwork_update':
      return Icons.assignment_outlined;
    case 'homework_posted':
    case 'assignment_posted':
      return Icons.assignment_rounded;
    case 'homework_due_reminder':
      return Icons.event_note_outlined;
    case 'homework_graded':
    case 'assignment_graded':
      return Icons.assignment_turned_in_outlined;
    case 'attendance_request':
    case 'attendance_request_status':
      return Icons.fact_check_outlined;
    default:
      return Icons.notifications_outlined;
  }
}

String _friendlyDateLabel(DateTime? date) {
  if (date == null) return '';
  final local = date.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final selected = DateTime(local.year, local.month, local.day);
  final timeLabel =
      '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';

  if (selected == today) return 'Today $timeLabel';
  if (selected == today.subtract(const Duration(days: 1))) {
    return 'Yesterday $timeLabel';
  }
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d $timeLabel';
}

String _titleCase(String value) {
  if (value.trim().isEmpty) return value;
  final normalized = value.trim().replaceAll('_', ' ');
  return normalized
      .split(' ')
      .where((part) => part.isNotEmpty)
      .map((part) {
        if (part.length == 1) return part.toUpperCase();
        return '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}';
      })
      .join(' ');
}

class _HtmlEmailWebView extends StatefulWidget {
  const _HtmlEmailWebView({required this.htmlContent, required this.theme});

  final String htmlContent;
  final ThemeData theme;

  @override
  State<_HtmlEmailWebView> createState() => _HtmlEmailWebViewState();
}

class _HtmlEmailWebViewState extends State<_HtmlEmailWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;
  double _contentHeight = 420;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (request.url.startsWith('about:blank') ||
                request.url.startsWith('data:text/html')) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
          onPageFinished: (_) async {
            await _updateContentHeight();
            if (!mounted) return;
            setState(() => _isLoading = false);
          },
          onWebResourceError: (_) {
            if (!mounted) return;
            setState(() {
              _hasError = true;
              _isLoading = false;
            });
          },
        ),
      )
      ..loadHtmlString(widget.htmlContent);
  }

  Future<void> _updateContentHeight() async {
    try {
      final jsResult = await _controller.runJavaScriptReturningResult(
        'Math.max(document.body.scrollHeight || 0, document.documentElement.scrollHeight || 0).toString();',
      );
      final parsedHeight = _parseJsNumber(jsResult);
      if (parsedHeight == null || !mounted) return;
      setState(() {
        _contentHeight = parsedHeight.clamp(260.0, 2800.0);
      });
    } catch (_) {
      // Keep the default height if JS height probing fails.
    }
  }

  double? _parseJsNumber(Object value) {
    final normalized = value.toString().replaceAll('"', '').trim();
    return double.tryParse(normalized);
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Text(
        'Could not render HTML content.',
        style: widget.theme.textTheme.bodyMedium?.copyWith(
          color: widget.theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      height: _contentHeight,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: WebViewWidget(controller: _controller),
          ),
          if (_isLoading)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.white,
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: widget.theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
