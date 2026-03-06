import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../features/attendance_requests/presentation/attendance_requests_page.dart';
import '../features/attendance_requests/presentation/attendance_request_detail_page.dart';
import '../features/attendance_requests/presentation/new_attendance_request_page.dart';
import '../features/academics/presentation/parent_academics_page.dart';
import '../features/academics/presentation/subject_academic_detail_page.dart';
import '../features/auth/application/parent_session_controller.dart';
import '../features/auth/presentation/parent_login_page.dart';
import '../features/calendar/presentation/calendar_page.dart';
import '../features/dashboard/application/parent_dashboard_notifier.dart';
import '../features/home/parent_home_page.dart';
import '../features/messages/application/parent_messages_notifier.dart';
import '../features/messages/presentation/message_thread_page.dart';
import '../features/messages/presentation/messages_page.dart';
import '../features/profile/presentation/parent_profile_page.dart';
import '../features/progress/presentation/parent_attendance_summary_page.dart';
import '../features/progress/presentation/parent_child_reports_page.dart';
import '../features/progress/presentation/parent_report_detail_page.dart';
import '../features/progress/presentation/parent_timetable_page.dart';
import '../features/updates/application/updates_notifier.dart';
import '../features/updates/presentation/update_detail_page.dart';
import '../features/updates/presentation/updates_page.dart';
import '../features/shared/presentation/school_logo_badge.dart';
import '../localization/parent_localization.dart';
import '../theme/app_colors.dart';

GoRouter buildParentRouter(ParentSessionController sessionController) {
  return GoRouter(
    initialLocation: '/dashboard',
    refreshListenable: sessionController,
    redirect: (context, state) {
      final currentUri = state.uri;
      final location = state.matchedLocation;
      final isAuthRoute = location.startsWith('/auth');
      final isSplashRoute = location == '/splash';
      if (sessionController.isBootstrapping) {
        return isSplashRoute ? null : '/splash';
      }
      if (!sessionController.isAuthenticated) {
        if (isAuthRoute) return null;
        final next = Uri.encodeQueryComponent(currentUri.toString());
        return '/auth/login?next=$next';
      }
      if (isAuthRoute || isSplashRoute) {
        final nextRaw = currentUri.queryParameters['next'] ?? '';
        final next = Uri.decodeQueryComponent(nextRaw).trim();
        if (next.startsWith('/') && !next.startsWith('/auth')) {
          return next;
        }
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const _SplashPage(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const ParentLoginPage(),
      ),
      GoRoute(
        path: '/open',
        redirect: (context, state) => _resolveOpenPathFromQuery(state),
      ),
      GoRoute(
        path: '/open/update/:id',
        redirect: (context, state) {
          final id = (state.pathParameters['id'] ?? '').trim();
          if (id.isEmpty) return '/updates';
          return '/updates/$id';
        },
      ),
      GoRoute(
        path: '/open/message/:threadId',
        redirect: (context, state) {
          final threadId = (state.pathParameters['threadId'] ?? '').trim();
          if (threadId.isEmpty) return '/messages';
          return '/messages/$threadId';
        },
      ),
      GoRoute(
        path: '/open/report/:id',
        redirect: (context, state) {
          final id = (state.pathParameters['id'] ?? '').trim();
          if (id.isEmpty) return '/child-reports';
          return '/reports/$id';
        },
      ),
      ShellRoute(
        builder: (context, state, child) => _ParentShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const ParentHomePage(),
          ),
          GoRoute(
            path: '/academics',
            builder: (context, state) => ParentAcademicsPage(
              initialChildId: state.uri.queryParameters['childId'],
            ),
            routes: [
              GoRoute(
                path: ':childId/:subjectId',
                builder: (context, state) => SubjectAcademicDetailPage(
                  childId: state.pathParameters['childId'] ?? '',
                  subjectId: state.pathParameters['subjectId'] ?? '',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/attendance-summary',
            builder: (context, state) => ParentAttendanceSummaryPage(
              initialChildId: state.uri.queryParameters['childId'],
            ),
          ),
          GoRoute(
            path: '/timetable',
            builder: (context, state) => ParentTimetablePage(
              initialChildId: state.uri.queryParameters['childId'],
            ),
          ),
          GoRoute(
            path: '/child-reports',
            builder: (context, state) => ParentChildReportsPage(
              initialChildId: state.uri.queryParameters['childId'],
            ),
          ),
          GoRoute(
            path: '/reports/:id',
            builder: (context, state) => ParentReportDetailPage(
              reportId: state.pathParameters['id'] ?? '',
            ),
          ),
          GoRoute(
            path: '/requests',
            builder: (context, state) => const AttendanceRequestsPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const NewAttendanceRequestPage(),
              ),
              GoRoute(
                path: ':requestId',
                builder: (context, state) => AttendanceRequestDetailPage(
                  requestId: state.pathParameters['requestId'] ?? '',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ParentProfilePage(),
          ),
          GoRoute(path: '/settings', redirect: (context, state) => '/profile'),
          GoRoute(
            path: '/messages',
            builder: (context, state) => const MessagesPage(),
            routes: [
              GoRoute(
                path: ':threadId',
                builder: (context, state) => MessageThreadPage(
                  threadId: state.pathParameters['threadId'] ?? '',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/updates',
            builder: (context, state) => const UpdatesPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => UpdateDetailPage(
                  updateId: state.pathParameters['id'] ?? '',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/calendar',
            builder: (context, state) => const CalendarPage(),
          ),
        ],
      ),
    ],
  );
}

class _SplashPage extends StatelessWidget {
  const _SplashPage();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.splashGradientStart,
              AppColors.splashGradientEnd,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  Icons.school_outlined,
                  color: theme.colorScheme.primary,
                  size: 32,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.tr('Loading NextGen School'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ParentShell extends StatefulWidget {
  const _ParentShell({required this.child});

  final Widget child;

  @override
  State<_ParentShell> createState() => _ParentShellState();
}

class _ParentShellState extends State<_ParentShell>
    with WidgetsBindingObserver {
  bool _resumeRefreshInProgress = false;
  bool? _lastAuthState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ParentDashboardNotifier>().load();
      context.read<ParentMessagesNotifier>().load();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshOnResume();
    }
  }

  Future<void> _refreshOnResume() async {
    if (!mounted || _resumeRefreshInProgress) return;
    _resumeRefreshInProgress = true;
    try {
      final session = context.read<ParentSessionController>();
      final messages = context.read<ParentMessagesNotifier>();
      await messages.syncAuthState(isAuthenticated: session.isAuthenticated);
      if (!session.isAuthenticated) return;

      final updates = context.read<UpdatesNotifier>();
      await session.syncPushDeviceRegistration();
      await Future.wait<void>([
        context.read<ParentDashboardNotifier>().load(force: true),
        messages.refresh(),
        if (updates.hasLoaded) updates.refresh(),
      ]);
    } finally {
      _resumeRefreshInProgress = false;
    }
  }

  int _indexFromLocation(String location) {
    if (location.startsWith('/academics')) return 0;
    if (location.startsWith('/requests')) return 1;
    if (location.startsWith('/updates')) return 2;
    if (location.startsWith('/messages')) return 3;
    if (location.startsWith('/profile') || location.startsWith('/settings')) {
      return 4;
    }
    return 0;
  }

  String _titleFromLocation(
    BuildContext context,
    String location,
    ParentSessionController session,
  ) {
    if (location.startsWith('/academics')) {
      return location == '/academics'
          ? context.tr('Academic Stats')
          : context.tr('Subject Details');
    }
    if (location.startsWith('/attendance-summary')) {
      return context.tr('Attendance Summary');
    }
    if (location.startsWith('/timetable')) return context.tr('Timetable');
    if (location.startsWith('/child-reports'))
      return context.tr('Child Reports');
    if (location.startsWith('/reports')) return context.tr('Report');
    if (location.startsWith('/requests'))
      return context.tr('Attendance Requests');
    if (location.startsWith('/updates')) {
      return location == '/updates'
          ? context.tr('Updates')
          : context.tr('Update');
    }
    if (location.startsWith('/calendar')) return context.tr('School Calendar');
    if (location.startsWith('/messages')) {
      return location == '/messages'
          ? context.tr('Messages')
          : context.tr('Conversation');
    }
    if (location.startsWith('/profile') || location.startsWith('/settings')) {
      return context.tr('Profile');
    }

    final schoolName = session.user?.schoolName ?? '';
    return schoolName.isNotEmpty ? schoolName : context.tr('Parent Dashboard');
  }

  void _navigateFromIndex(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        return;
      case 1:
        context.go('/requests');
        return;
      case 2:
        context.go('/updates');
        return;
      case 3:
        context.go('/messages');
        return;
      case 4:
        context.go('/profile');
        return;
      default:
        context.go('/dashboard');
        return;
    }
  }

  String _badgeLabelForCount(int value) {
    if (value <= 0) return '';
    if (value > 99) return '99+';
    return '$value';
  }

  void _toggleLanguage(BuildContext context) {
    final localeController = context.read<ParentLocaleController>();
    final activeLanguageCode =
        (localeController.locale ?? Localizations.localeOf(context))
            .languageCode
            .toLowerCase();
    final nextLanguageCode = activeLanguageCode == 'ar' ? 'en' : 'ar';
    localeController.setLocaleCode(nextLanguageCode);
  }

  Widget _badgeIcon({required int count, required Widget icon}) {
    final label = _badgeLabelForCount(count);
    if (label.isEmpty) return icon;
    return Badge(label: Text(label), offset: const Offset(4, -4), child: icon);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = GoRouterState.of(context);
    final location = state.matchedLocation;
    final isFullscreenRoute = location == '/requests/new';
    if (isFullscreenRoute) {
      return widget.child;
    }
    final index = _indexFromLocation(location);
    final session = context.watch<ParentSessionController>();
    final title = _titleFromLocation(context, location, session);
    final dashboard = context.watch<ParentDashboardNotifier>();
    final updates = context.watch<UpdatesNotifier>();
    final messages = context.watch<ParentMessagesNotifier>();

    if (_lastAuthState != session.isAuthenticated) {
      _lastAuthState = session.isAuthenticated;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<ParentMessagesNotifier>().syncAuthState(
          isAuthenticated: session.isAuthenticated,
        );
      });
    }
    final unreadAlerts = updates.hasLoaded
        ? updates.unreadCount
        : (dashboard.summary?.unreadNotificationsCount ?? 0);
    final unreadMessages = messages.unreadCount;
    final localeController = context.watch<ParentLocaleController>();
    final activeLanguageCode =
        (localeController.locale ?? Localizations.localeOf(context))
            .languageCode
            .toLowerCase();
    final languageToggleLabel = activeLanguageCode == 'ar' ? 'EN' : 'AR';

    return Scaffold(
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
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: Colors.white.withValues(alpha: 0.28),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => _toggleLanguage(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              textStyle: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            child: Text(languageToggleLabel),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.shellGradientTop, AppColors.shellGradientBottom],
          ),
        ),
        child: SafeArea(child: widget.child),
      ),
      floatingActionButton: location == '/requests'
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/requests/new'),
              icon: const Icon(Icons.add),
              label: Text(context.tr('New Request')),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.brandBlueDark, AppColors.brandBlue],
            stops: [0.0, 1.0],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandBlueDark.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBarTheme(
          data: NavigationBarTheme.of(
            context,
          ).copyWith(backgroundColor: Colors.transparent, elevation: 0),
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (selectedIndex) {
              HapticFeedback.selectionClick();
              if (selectedIndex == index) return;
              _navigateFromIndex(context, selectedIndex);
            },
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: context.tr('Dashboard'),
                tooltip: context.tr('Dashboard'),
              ),
              NavigationDestination(
                icon: Icon(Icons.fact_check_outlined),
                selectedIcon: Icon(Icons.fact_check),
                label: context.tr('Requests'),
                tooltip: context.tr('Attendance Requests'),
              ),
              NavigationDestination(
                icon: _badgeIcon(
                  count: unreadAlerts,
                  icon: const Icon(Icons.notifications_outlined),
                ),
                selectedIcon: _badgeIcon(
                  count: unreadAlerts,
                  icon: const Icon(Icons.notifications),
                ),
                label: context.tr('Updates'),
                tooltip: context.tr('Updates'),
              ),
              NavigationDestination(
                icon: _badgeIcon(
                  count: unreadMessages,
                  icon: const Icon(Icons.chat_bubble_outline_rounded),
                ),
                selectedIcon: _badgeIcon(
                  count: unreadMessages,
                  icon: const Icon(Icons.chat_bubble_rounded),
                ),
                label: context.tr('Messages'),
                tooltip: context.tr('Messages'),
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: context.tr('Profile'),
                tooltip: context.tr('Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _resolveOpenPathFromQuery(GoRouterState state) {
  final query = state.uri.queryParameters;
  final target = (query['target'] ?? query['type'] ?? query['screen'] ?? '')
      .trim()
      .toLowerCase();

  if (target.isEmpty) {
    final directPath = (query['path'] ?? '').trim();
    if (_isAllowedOpenPath(directPath)) {
      return directPath;
    }
    return '/dashboard';
  }

  switch (target) {
    case 'update':
    case 'updates':
      final id = (query['id'] ?? query['updateId'] ?? '').trim();
      if (id.isEmpty) return '/updates';
      return '/updates/$id';
    case 'message':
    case 'messages':
    case 'thread':
      final threadId = (query['threadId'] ?? query['id'] ?? '').trim();
      if (threadId.isEmpty) return '/messages';
      return '/messages/$threadId';
    case 'report':
    case 'reports':
      final reportId = (query['reportId'] ?? query['id'] ?? '').trim();
      if (reportId.isNotEmpty) return '/reports/$reportId';
      final childId = (query['childId'] ?? '').trim();
      if (childId.isEmpty) return '/child-reports';
      final encodedChildId = Uri.encodeQueryComponent(childId);
      return '/child-reports?childId=$encodedChildId';
    case 'attendance':
      final childId = (query['childId'] ?? '').trim();
      if (childId.isEmpty) return '/attendance-summary';
      final encodedChildId = Uri.encodeQueryComponent(childId);
      return '/attendance-summary?childId=$encodedChildId';
    case 'profile':
    case 'account':
      return '/profile';
    case 'dashboard':
    case 'home':
    default:
      return '/dashboard';
  }
}

bool _isAllowedOpenPath(String path) {
  if (!path.startsWith('/')) return false;
  if (path.startsWith('/open')) return false;
  const allowedPrefixes = <String>[
    '/dashboard',
    '/updates',
    '/messages',
    '/child-reports',
    '/reports',
    '/attendance-summary',
    '/calendar',
    '/timetable',
    '/academics',
    '/requests',
    '/profile',
    '/settings',
  ];
  return allowedPrefixes.any((prefix) => path.startsWith(prefix));
}
