import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';

import '../core/providers/core_providers.dart';
import '../features/auth/application/parent_session_controller.dart';
import '../features/messages/application/parent_messages_notifier.dart';
import '../features/notifications/application/parent_push_bootstrap_service.dart';
import '../features/updates/application/updates_notifier.dart';
import '../localization/parent_localization.dart';
import '../theme/parent_theme.dart';
import 'router.dart';

class ParentApp extends StatelessWidget {
  const ParentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: buildParentCoreProviders(),
      child: const _ParentRouterApp(),
    );
  }
}

class _ParentRouterApp extends StatefulWidget {
  const _ParentRouterApp();

  @override
  State<_ParentRouterApp> createState() => _ParentRouterAppState();
}

class _ParentRouterAppState extends State<_ParentRouterApp> {
  GoRouter? _router;
  ParentSessionController? _sessionController;
  bool _didHydratePushToken = false;
  bool _didInitializePushService = false;
  final ParentPushBootstrapService _pushBootstrapService =
      ParentPushBootstrapService();
  static const _bootstrapPushToken = String.fromEnvironment(
    'PARENT_PUSH_DEVICE_TOKEN',
  );

  @override
  void dispose() {
    unawaited(_pushBootstrapService.dispose());
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextSessionController = context.read<ParentSessionController>();
    if (!identical(nextSessionController, _sessionController) ||
        _router == null) {
      _sessionController = nextSessionController;
      _router = buildParentRouter(nextSessionController);
    }
    if (!_didHydratePushToken && _bootstrapPushToken.trim().isNotEmpty) {
      _didHydratePushToken = true;
      unawaited(
        nextSessionController.updatePushDeviceToken(_bootstrapPushToken),
      );
    }
    if (!_didInitializePushService) {
      _didInitializePushService = true;
      unawaited(
        _pushBootstrapService.initialize(
          sessionController: nextSessionController,
          messagesNotifier: context.read<ParentMessagesNotifier>(),
          updatesNotifier: context.read<UpdatesNotifier>(),
          router: _router,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_router == null) {
      return const SizedBox.shrink();
    }
    final locale = context.watch<ParentLocaleController>().locale;
    return MaterialApp.router(
      title: context.tr('NextGen School'),
      debugShowCheckedModeBanner: false,
      theme: buildParentTheme(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: _router,
    );
  }
}
