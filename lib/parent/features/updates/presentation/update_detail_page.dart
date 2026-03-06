import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../localization/parent_localization.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../dashboard/application/parent_dashboard_notifier.dart';
import '../../shared/presentation/parent_page_components.dart';
import '../application/updates_notifier.dart';
import '../domain/parent_update.dart';
import 'widgets/update_details_header_card.dart';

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
        _error = context.tr('Could not load this update.');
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
      return ParentStateView.loading(message: context.tr('Loading update...'));
    }

    if ((_error ?? '').isNotEmpty) {
      return ParentStateView.error(
        title: context.tr('Could not load update'),
        subtitle: _error!,
        onRetry: _load,
      );
    }

    final update = _update;
    if (update == null) {
      return ParentStateView.empty(
        title: context.tr('No update found'),
        subtitle: context.tr('This update is unavailable right now.'),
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
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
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
                    child: UpdateDetailsHeaderCard(
                      update: update,
                      typeColor: typeColor,
                    ),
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
    padding: 0 !important;
    width: 100% !important;
    max-width: 100% !important;
    overflow-x: hidden !important;
    -webkit-text-size-adjust: 100%;
    text-size-adjust: 100%;
  
  }
  *, *::before, *::after {
    box-sizing: border-box !important;
    max-width: 100% !important;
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
                    ? context.tr('No content available for this update.')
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
        context.tr('Could not render HTML content.'),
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
