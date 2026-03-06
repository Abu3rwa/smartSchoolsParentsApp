import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../features/attendance_requests/application/attendance_requests_notifier.dart';
import '../../features/attendance_requests/data/attendance_requests_repository.dart';
import '../../features/academics/data/parent_academics_repository.dart';
import '../../features/auth/application/parent_session_controller.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/calendar/application/calendar_notifier.dart';
import '../../features/calendar/data/calendar_repository.dart';
import '../../features/dashboard/application/parent_dashboard_notifier.dart';
import '../../features/dashboard/data/parent_dashboard_repository.dart';
import '../../features/messages/application/parent_messages_notifier.dart';
import '../../features/messages/data/parent_messages_repository.dart';
import '../../features/messages/data/parent_messages_realtime_service.dart';
import '../../features/notifications/application/parent_device_token_controller.dart';
import '../../features/notifications/data/parent_device_registration_repository.dart';
import '../../features/progress/data/parent_progress_repository.dart';
import '../../features/settings/data/parent_settings_repository.dart';
import '../../features/updates/application/updates_notifier.dart';
import '../../features/updates/data/updates_repository.dart';
import '../../localization/parent_localization.dart';
import '../network/api_client.dart';
import '../storage/token_store.dart';

List<SingleChildWidget> buildParentCoreProviders() {
  return [
    Provider<TokenStore>(
      create: (_) => TokenStore(),
    ),
    ChangeNotifierProvider<ParentLocaleController>(
      create: (_) => ParentLocaleController(),
    ),
    Provider<ApiClient>(
      create: (_) => ApiClient(),
    ),
    ProxyProvider<ApiClient, AuthRepository>(
      update: (_, apiClient, __) => AuthRepository(apiClient),
    ),
    ProxyProvider<ApiClient, AttendanceRequestsRepository>(
      update: (_, apiClient, __) => AttendanceRequestsRepository(apiClient),
    ),
    ProxyProvider<ApiClient, ParentDashboardRepository>(
      update: (_, apiClient, __) => ParentDashboardRepository(apiClient),
    ),
    ProxyProvider<ApiClient, ParentAcademicsRepository>(
      update: (_, apiClient, __) => ParentAcademicsRepository(apiClient),
    ),
    ProxyProvider<ApiClient, UpdatesRepository>(
      update: (_, apiClient, __) => UpdatesRepository(apiClient),
    ),
    ProxyProvider<ApiClient, ParentMessagesRepository>(
      update: (_, apiClient, __) => ParentMessagesRepository(apiClient),
    ),
    Provider<ParentMessagesRealtimeService>(
      create: (_) => ParentMessagesRealtimeService(),
    ),
    ProxyProvider<ApiClient, ParentDeviceRegistrationRepository>(
      update: (_, apiClient, __) => ParentDeviceRegistrationRepository(apiClient),
    ),
    ProxyProvider<ApiClient, ParentProgressRepository>(
      update: (_, apiClient, __) => ParentProgressRepository(apiClient),
    ),
    ProxyProvider<ApiClient, ParentSettingsRepository>(
      update: (_, apiClient, __) => ParentSettingsRepository(apiClient),
    ),
    ProxyProvider<ApiClient, CalendarRepository>(
      update: (_, apiClient, __) => CalendarRepository(apiClient),
    ),
    ProxyProvider<ParentDeviceRegistrationRepository, ParentDeviceTokenController>(
      update: (_, repository, previous) {
        final controller =
            previous ?? ParentDeviceTokenController(repository: repository);
        controller.updateRepository(repository);
        return controller;
      },
    ),
    ChangeNotifierProxyProvider3<ApiClient, TokenStore, AuthRepository, ParentSessionController>(
      create: (context) => ParentSessionController(
        apiClient: context.read<ApiClient>(),
        tokenStore: context.read<TokenStore>(),
        authRepository: context.read<AuthRepository>(),
        deviceTokenController: context.read<ParentDeviceTokenController>(),
      )..bootstrapIfNeeded(),
      update: (context, apiClient, tokenStore, authRepository, previous) {
        final controller = previous ??
            ParentSessionController(
              apiClient: apiClient,
              tokenStore: tokenStore,
              authRepository: authRepository,
              deviceTokenController: context.read<ParentDeviceTokenController>(),
            );
        controller.updateDependencies(
          apiClient: apiClient,
          tokenStore: tokenStore,
          authRepository: authRepository,
          deviceTokenController: context.read<ParentDeviceTokenController>(),
        );
        controller.bootstrapIfNeeded();
        return controller;
      },
    ),
    ChangeNotifierProxyProvider<AttendanceRequestsRepository, AttendanceRequestsNotifier>(
      create: (context) => AttendanceRequestsNotifier(
        repository: context.read<AttendanceRequestsRepository>(),
      ),
      update: (_, repository, notifier) {
        final resolvedNotifier = notifier ?? AttendanceRequestsNotifier(repository: repository);
        resolvedNotifier.updateRepository(repository);
        return resolvedNotifier;
      },
    ),
    ChangeNotifierProxyProvider<ParentDashboardRepository, ParentDashboardNotifier>(
      create: (context) => ParentDashboardNotifier(
        repository: context.read<ParentDashboardRepository>(),
      ),
      update: (_, repository, notifier) {
        final resolvedNotifier = notifier ?? ParentDashboardNotifier(repository: repository);
        resolvedNotifier.updateRepository(repository);
        return resolvedNotifier;
      },
    ),
    ChangeNotifierProxyProvider<UpdatesRepository, UpdatesNotifier>(
      create: (context) => UpdatesNotifier(
        repository: context.read<UpdatesRepository>(),
      ),
      update: (_, repository, notifier) {
        final resolvedNotifier = notifier ?? UpdatesNotifier(repository: repository);
        resolvedNotifier.updateRepository(repository);
        return resolvedNotifier;
      },
    ),
    ChangeNotifierProxyProvider<CalendarRepository, CalendarNotifier>(
      create: (context) => CalendarNotifier(
        repository: context.read<CalendarRepository>(),
      ),
      update: (_, repository, notifier) {
        final resolvedNotifier = notifier ?? CalendarNotifier(repository: repository);
        resolvedNotifier.updateRepository(repository);
        return resolvedNotifier;
      },
    ),
    ChangeNotifierProxyProvider2<ParentMessagesRepository, ParentMessagesRealtimeService, ParentMessagesNotifier>(
      create: (context) => ParentMessagesNotifier(
        repository: context.read<ParentMessagesRepository>(),
        realtimeService: context.read<ParentMessagesRealtimeService>(),
      ),
      update: (_, repository, realtimeService, notifier) {
        final resolvedNotifier = notifier ?? ParentMessagesNotifier(
          repository: repository,
          realtimeService: realtimeService,
        );
        resolvedNotifier.updateRepository(repository);
        resolvedNotifier.updateRealtimeService(realtimeService);
        return resolvedNotifier;
      },
    ),
  ];
}
