# Parent App — Real-World Enhancement Plan

**Document version:** 1.0  
**Last updated:** 2026-02-20  
**Scope:** Flutter mobile app (`mobile/`) + Node.js backend (`server/`)  
**Audience:** Engineering, Product, QA, DevOps

---

## 1. Executive Summary

The current codebase is a well-structured MVP with a solid foundation:

- Flutter app with feature-first folder layout
- Auth (login + session persistence via `flutter_secure_storage`)
- Attendance request submit + list
- Central `ApiClient` with token injection
- Backend with multi-tenant isolation, RBAC, and rich school workflows

**What is missing to make this production-ready:**

| Gap | Risk |
|---|---|
| No state management library (raw `ChangeNotifier` + `setState`) | Scales poorly; hard to test |
| No navigation library (`go_router`) | No deep links, no guarded routes |
| No push notifications | Parents miss critical updates |
| No offline support / local cache | App is unusable without network |
| No error boundary / crash reporting | Silent failures in production |
| No multi-child support | Most parents have more than one child |
| No student progress / grades view | Core parent need unmet |
| No in-app messaging | Parents must use email |
| No biometric / auto-lock | Security gap for shared devices |
| No localization (i18n) | Arabic-speaking parents excluded |
| No accessibility audit | Fails WCAG 2.1 AA |
| No CI/CD for mobile | Manual builds, no quality gates |
| Backend: no parent-specific dashboard endpoint | App must stitch data from multiple calls |
| Backend: no FCM/APNs push endpoint | Push notifications not wired |
| Backend: no refresh token strategy | Sessions expire silently |

---

## 2. Current Code Audit

### 2.1 Mobile — What Is Good

- `lib/parent/` feature-first structure is correct and scalable.
- `ApiClient` centralizes HTTP with auth header injection.
- `TokenStore` uses `flutter_secure_storage` — correct for sensitive data.
- `ParentSessionController` bootstraps session on app start.
- `AttendanceRequestsRepository` cleanly separates data from UI.
- `buildParentTheme()` uses Material 3 with a consistent seed color.
- `--dart-define` for `API_BASE_URL` is the right pattern.

### 2.2 Mobile — Critical Gaps

1. **State management**: `ChangeNotifier` + `setState` is mixed inconsistently.
   - `ParentApp` uses `AnimatedBuilder` on a `ChangeNotifier` — correct.
   - Feature pages use raw `setState` — no separation of UI state from domain state.
   - **Fix**: Adopt `flutter_riverpod` app-wide. Replace `ChangeNotifier` controllers with `AsyncNotifier` / `Notifier` providers.

2. **Navigation**: `Navigator.push` is used directly in widgets.
   - No deep link support.
   - No route guards (any widget can push any page).
   - **Fix**: Introduce `go_router` with a `redirect` guard based on auth state.

3. **Error handling**: Errors are shown as `SnackBar` text only.
   - No retry affordance on list pages.
   - Network timeout is not configured on `ApiClient`.
   - **Fix**: Add `timeout` to all HTTP calls; add retry button on error states; integrate `firebase_crashlytics`.

4. **No refresh token**: `TokenStore` stores a single JWT. When it expires, the user is silently logged out.
   - **Fix**: Backend must issue refresh tokens; `ApiClient` must intercept 401 and attempt token refresh before failing.

5. **No image/file upload in mobile**: `AttendanceRequestsRepository.createRequest` sends JSON only. The backend `uploadAttendanceRequestFile` middleware accepts file attachments.
   - **Fix**: Add `http.MultipartRequest` support to `ApiClient`; add image picker to the new request form.

6. **No pagination**: `getMyRequests()` fetches all records. With many requests this will be slow.
   - **Fix**: Add `page` / `limit` query params; implement infinite scroll in the list page.

7. **`pubspec.yaml` is minimal**: Only `http` and `flutter_secure_storage`. Missing:
   - `flutter_riverpod` / `riverpod_annotation`
   - `go_router`
   - `firebase_core` + `firebase_messaging` + `firebase_crashlytics`
   - `cached_network_image`
   - `image_picker`
   - `intl` (localization)
   - `hive_flutter` or `isar` (local cache)
   - `flutter_local_notifications`

### 2.3 Backend — What Is Good

- Multi-tenant isolation middleware (`requireSchoolContext`).
- RBAC with `protect` + `authorize`.
- Attendance request routes support `parent` role.
- `forgotPassword` / `resetPassword` with rate limiting.
- Rich notification service (`notificationService.js`).
- Email service with retry patterns.

### 2.4 Backend — Critical Gaps for Parent App

1. **No parent dashboard endpoint**: The app must call multiple endpoints to build the home screen. A single `GET /api/parent/dashboard` would return child summary, recent requests, and unread notification count in one round-trip.

2. **No push notification device token registration**: There is no endpoint to register an FCM/APNs device token for a parent user. Without this, push notifications cannot be delivered.

3. **No refresh token endpoint**: `POST /api/auth/refresh` is missing. The mobile app cannot silently renew sessions.

4. **No parent-children endpoint**: `GET /api/parent/children` is missing. The app cannot list which students are linked to the logged-in parent.

5. **No in-app messaging**: `GET/POST /api/parent-messages` routes do not exist yet.

6. **No read receipt for notifications**: The notification model exists but there is no `PATCH /api/notifications/:id/read` endpoint for the mobile app.

---

## 3. Enhanced Architecture

### 3.1 Flutter App Architecture (Target)

```
lib/
  main.dart                        ← ProviderScope + app bootstrap
  parent/
    app/
      parent_app.dart              ← MaterialApp.router + GoRouter
      router.dart                  ← GoRouter definition + auth redirect
    core/
      config/
        api_config.dart            ← dart-define env vars
        app_config.dart            ← feature flags, timeouts
      network/
        api_client.dart            ← http + multipart + 401 interceptor
        api_exception.dart         ← typed error model
        token_refresh_service.dart ← silent refresh logic
      storage/
        token_store.dart           ← secure storage (access + refresh tokens)
        cache_store.dart           ← hive/isar local cache
      auth/
        auth_provider.dart         ← Riverpod AsyncNotifier for session
      error/
        app_error.dart             ← domain error types
        error_handler.dart         ← Crashlytics + logging
      widgets/
        async_value_widget.dart    ← generic loading/error/data widget
        status_chip.dart           ← reusable status badge
        empty_state.dart           ← reusable empty list widget
      theme/
        parent_theme.dart          ← Material 3 theme
        app_colors.dart            ← semantic color tokens
    features/
      auth/
        domain/parent_user.dart
        data/auth_repository.dart
        application/auth_notifier.dart   ← Riverpod AsyncNotifier
        presentation/
          login_page.dart
          forgot_password_page.dart
          session_expired_page.dart
      dashboard/
        domain/dashboard_summary.dart
        data/dashboard_repository.dart
        application/dashboard_notifier.dart
        presentation/
          dashboard_page.dart
          child_selector_widget.dart
          attendance_snapshot_widget.dart
          recent_alerts_widget.dart
      attendance_requests/
        domain/attendance_request.dart
        domain/attendance_request_type.dart
        data/attendance_requests_repository.dart
        application/attendance_requests_notifier.dart
        presentation/
          attendance_requests_page.dart
          new_attendance_request_page.dart
          request_detail_page.dart
      notifications/
        domain/notification_item.dart
        data/notifications_repository.dart
        application/notifications_notifier.dart
        presentation/
          notifications_page.dart
          notification_detail_page.dart
      messages/
        domain/message_thread.dart
        domain/message.dart
        data/messages_repository.dart
        application/messages_notifier.dart
        presentation/
          threads_page.dart
          thread_detail_page.dart
          compose_page.dart
      settings/
        presentation/
          settings_page.dart
          notification_prefs_page.dart
          language_page.dart
          profile_page.dart
          change_password_page.dart
```

### 3.2 State Management (Riverpod)

Replace all `ChangeNotifier` + `setState` with Riverpod providers:

```dart
// Example: auth provider
@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<ParentUser?> build() async => ref.read(authRepositoryProvider).bootstrap();

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).login(email: email, password: password),
    );
  }

  Future<void> logout() async { ... }
}
```

Benefits:
- Automatic loading/error/data states.
- Testable without `BuildContext`.
- `ref.invalidate()` for pull-to-refresh.
- `ref.listen()` for side effects (navigation on auth change).

### 3.3 Navigation (go_router)

```dart
final router = GoRouter(
  refreshListenable: authNotifier,
  redirect: (context, state) {
    final isLoggedIn = ref.read(authNotifierProvider).valueOrNull != null;
    final isOnAuth = state.matchedLocation.startsWith('/auth');
    if (!isLoggedIn && !isOnAuth) return '/auth/login';
    if (isLoggedIn && isOnAuth) return '/dashboard';
    return null;
  },
  routes: [
    GoRoute(path: '/auth/login', builder: ...),
    GoRoute(path: '/auth/forgot-password', builder: ...),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/dashboard', builder: ...),
        GoRoute(path: '/requests', builder: ...),
        GoRoute(path: '/requests/new', builder: ...),
        GoRoute(path: '/requests/:id', builder: ...),
        GoRoute(path: '/messages', builder: ...),
        GoRoute(path: '/messages/:threadId', builder: ...),
        GoRoute(path: '/notifications', builder: ...),
        GoRoute(path: '/settings', builder: ...),
      ],
    ),
  ],
);
```

### 3.4 API Client Enhancements

```dart
class ApiClient {
  // Add timeout
  static const _timeout = Duration(seconds: 20);

  // Add 401 interceptor with token refresh
  Future<Map<String, dynamic>> _executeWithRefresh(Future<http.Response> Function() call) async {
    var response = await call().timeout(_timeout);
    if (response.statusCode == 401) {
      final refreshed = await _tokenRefreshService.refresh();
      if (refreshed) {
        response = await call().timeout(_timeout);
      } else {
        _onSessionExpired();
        throw ApiException.sessionExpired();
      }
    }
    return _decode(response);
  }

  // Add multipart support for file uploads
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    List<http.MultipartFile> files = const [],
  }) async { ... }
}
```

### 3.5 Offline Support

- Use `hive_flutter` for local cache.
- Cache dashboard snapshot, request list, and notification inbox.
- On network failure, serve cached data with a "last updated" banner.
- Queue non-critical writes (e.g., mark notification as read) for retry.

```dart
class CacheStore {
  Future<void> saveDashboard(DashboardSummary data) async { ... }
  Future<DashboardSummary?> loadDashboard() async { ... }
  Future<void> saveRequests(List<AttendanceRequest> items) async { ... }
  Future<List<AttendanceRequest>> loadRequests() async { ... }
}
```

---

## 4. Backend Enhancements Required

### 4.1 New Endpoints

#### `GET /api/parent/dashboard`
Returns a single aggregated payload for the parent home screen.

```json
{
  "success": true,
  "data": {
    "children": [
      {
        "id": "...",
        "name": "Ahmed Ali",
        "grade": "Grade 5",
        "attendanceRate": 94.2,
        "pendingRequestsCount": 1,
        "recentAlerts": []
      }
    ],
    "unreadNotificationsCount": 3,
    "pendingRequestsCount": 1
  }
}
```

#### `GET /api/parent/children`
Returns all students linked to the authenticated parent.

```json
{
  "success": true,
  "data": [
    { "id": "...", "name": "Ahmed Ali", "class": "5A", "grade": "Grade 5" }
  ]
}
```

#### `POST /api/auth/refresh`
Accepts a refresh token, returns a new access token.

```json
// Request
{ "refreshToken": "..." }

// Response
{ "success": true, "data": { "token": "...", "refreshToken": "..." } }
```

#### `POST /api/devices/register`
Registers an FCM/APNs device token for push notifications.

```json
// Request
{ "deviceToken": "...", "platform": "android" | "ios" }
```

#### `PATCH /api/notifications/:id/read`
Marks a notification as read.

#### `GET /api/parent-messages`
Lists message threads for the authenticated parent.

#### `POST /api/parent-messages`
Creates a new message thread to a teacher/admin.

#### `POST /api/parent-messages/:threadId/reply`
Adds a reply to an existing thread.

### 4.2 Refresh Token Strategy

```javascript
// In authenticationController.js — login response
const accessToken = jwt.sign({ id: user._id, role: user.role, schoolId: user.school },
  process.env.JWT_SECRET, { expiresIn: '15m' });

const refreshToken = jwt.sign({ id: user._id },
  process.env.JWT_REFRESH_SECRET, { expiresIn: '30d' });

// Store refreshToken hash in DB (User model)
user.refreshTokenHash = await bcrypt.hash(refreshToken, 10);
await user.save();

res.json({ success: true, data: { token: accessToken, refreshToken, user: ... } });
```

### 4.3 Push Notification Integration (Firebase Cloud Messaging)

```javascript
// New model: DeviceToken
const DeviceTokenSchema = new Schema({
  user: { type: ObjectId, ref: 'User', required: true },
  school: { type: ObjectId, ref: 'School', required: true },
  token: { type: String, required: true },
  platform: { type: String, enum: ['android', 'ios', 'web'] },
  active: { type: Boolean, default: true },
  lastSeen: Date,
}, { timestamps: true });

// In notificationService.js — extend to send push
async function sendPushToUser(userId, { title, body, data }) {
  const tokens = await DeviceToken.find({ user: userId, active: true });
  if (!tokens.length) return;
  await admin.messaging().sendEachForMulticast({
    tokens: tokens.map(t => t.token),
    notification: { title, body },
    data,
  });
}
```

### 4.4 Parent Dashboard Aggregation Service

```javascript
// New service: parentDashboardService.js
export async function getParentDashboard(parentUserId, schoolId) {
  const children = await Student.find({ parentUsers: parentUserId, school: schoolId })
    .populate('class', 'name grade');

  const childSummaries = await Promise.all(children.map(async (child) => {
    const [attendanceRate, pendingRequests, recentAlerts] = await Promise.all([
      computeAttendanceRate(child._id, schoolId),
      AttendanceRequest.countDocuments({ student: child._id, status: 'pending' }),
      Notification.find({ student: child._id, school: schoolId }).sort('-createdAt').limit(3),
    ]);
    return { id: child._id, name: child.fullName, attendanceRate, pendingRequests, recentAlerts };
  }));

  const unreadNotificationsCount = await Notification.countDocuments({
    recipient: parentUserId, school: schoolId, readAt: null,
  });

  return { children: childSummaries, unreadNotificationsCount };
}
```

---

## 5. Security Hardening

### 5.1 Mobile

| Item | Action |
|---|---|
| Biometric lock | Add `local_auth` package; prompt on app resume after 5 min background |
| Certificate pinning | Add `http_certificate_pinning` for production builds |
| Jailbreak/root detection | Add `flutter_jailbreak_detection` |
| Screenshot prevention | Set `FLAG_SECURE` on Android; `allowScreenshots: false` on iOS |
| Token storage | Already using `flutter_secure_storage` — correct |
| Sensitive data in logs | Ensure no PII in debug logs; strip in release builds |

### 5.2 Backend

| Item | Action |
|---|---|
| Refresh token rotation | Invalidate old refresh token on each use |
| Device token ownership | Verify device token belongs to authenticated user before push |
| Parent-child relationship | All parent endpoints must verify `student.parentUsers.includes(req.user.id)` |
| Rate limiting on mobile auth | Add stricter rate limit for `/api/auth/login` from mobile clients |
| Audit log | Log all parent request submissions, reviews, and message sends |

---

## 6. UX Enhancements

### 6.1 Bottom Navigation Shell

Replace the current card-based home page with a persistent bottom navigation bar:

```
[ Dashboard ] [ Requests ] [ Messages ] [ Notifications ] [ Settings ]
```

Each tab maintains its own navigation stack (using `ShellRoute` in `go_router`).

### 6.2 Dashboard Page (Real Data)

```
┌─────────────────────────────────────┐
│  Good morning, Sara 👋              │
│  Thursday, 20 Feb 2026              │
├─────────────────────────────────────┤
│  [Child Selector: Ahmed ▼]          │
├─────────────────────────────────────┤
│  Attendance   │  Pending Requests   │
│  94.2%        │  1                  │
├─────────────────────────────────────┤
│  Recent Alerts                      │
│  • Grade posted: Math — 87%         │
│  • Attendance marked: Present       │
└─────────────────────────────────────┘
```

### 6.3 Attendance Request Detail Page

Add a timeline view showing status transitions:

```
Submitted → Under Review → Approved ✓
[Date]       [Date]         [Date]
                            Note: "Approved by admin"
```

### 6.4 Notifications Page

- Unread badge on bottom nav tab.
- Swipe-to-dismiss to mark as read.
- Filter by type (grade, attendance, message, system).

### 6.5 Localization (Arabic + English)

```dart
// pubspec.yaml
flutter:
  generate: true

// l10n.yaml
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart

// lib/l10n/app_en.arb
{
  "loginTitle": "Parent Login",
  "loginSubtitle": "Sign in with your parent account."
}

// lib/l10n/app_ar.arb
{
  "loginTitle": "تسجيل دخول ولي الأمر",
  "loginSubtitle": "سجّل الدخول بحساب ولي الأمر."
}
```

Add RTL support:
```dart
MaterialApp.router(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: const [Locale('en'), Locale('ar')],
  ...
)
```

---

## 7. Testing Strategy

### 7.1 Mobile Tests

| Layer | Tool | Coverage Target |
|---|---|---|
| Unit — repositories | `flutter_test` + `mocktail` | 80% of repository methods |
| Unit — notifiers | `flutter_riverpod` test utilities | All state transitions |
| Widget — key screens | `flutter_test` | Login, Dashboard, Request form |
| Integration — E2E | `integration_test` package | Login → submit request → view status |

Example unit test for `AuthRepository`:

```dart
test('login returns user and token on success', () async {
  final mockClient = MockApiClient();
  when(() => mockClient.postJson('/api/auth/login', body: any(named: 'body')))
    .thenAnswer((_) async => {
      'success': true,
      'data': { 'token': 'abc', 'user': { '_id': '1', 'email': 'a@b.com', 'role': 'parent', ... } }
    });
  final repo = AuthRepository(mockClient);
  final (token, user) = await repo.login(email: 'a@b.com', password: 'pass');
  expect(token, 'abc');
  expect(user.role, 'parent');
});
```

### 7.2 Backend Tests (Parent-Specific)

```javascript
// test/parent/dashboard.test.js
describe('GET /api/parent/dashboard', () => {
  it('returns 401 without token', async () => { ... });
  it('returns 403 for non-parent role', async () => { ... });
  it('returns only children linked to authenticated parent', async () => { ... });
  it('does not leak data from other schools', async () => { ... });
});
```

---

## 8. CI/CD Pipeline (Mobile)

### 8.1 GitHub Actions Workflow

```yaml
# .github/workflows/mobile.yml
name: Mobile CI

on:
  push:
    paths: ['mobile/**']
  pull_request:
    paths: ['mobile/**']

jobs:
  analyze-and-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.x'
          channel: 'stable'
      - run: flutter pub get
        working-directory: mobile
      - run: flutter analyze
        working-directory: mobile
      - run: flutter test
        working-directory: mobile

  build-android:
    needs: analyze-and-test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter build apk --dart-define=API_BASE_URL=${{ secrets.API_BASE_URL }}
        working-directory: mobile

  build-ios:
    needs: analyze-and-test
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter build ios --no-codesign --dart-define=API_BASE_URL=${{ secrets.API_BASE_URL }}
        working-directory: mobile
```

### 8.2 Release Process

1. Semantic versioning: `MAJOR.MINOR.PATCH+BUILD`
2. `CHANGELOG.md` updated per release.
3. Firebase App Distribution for internal testing.
4. Google Play Internal Track → Closed Testing → Production.
5. TestFlight → App Store Review → Production.

---

## 9. Observability

### 9.1 Crash Reporting

```dart
// main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
  runApp(const ProviderScope(child: ParentApp()));
}
```

### 9.2 Analytics Events

Track key user actions with Firebase Analytics:

| Event | Trigger |
|---|---|
| `login_success` | Successful login |
| `login_failure` | Failed login attempt |
| `request_submitted` | New attendance request submitted |
| `request_viewed` | Request detail opened |
| `notification_opened` | Notification tapped |
| `message_sent` | Message composed and sent |
| `child_switched` | Child selector changed |

### 9.3 Performance Monitoring

- Firebase Performance: automatic HTTP trace for all API calls.
- Custom traces for dashboard load time.
- Alert if p95 dashboard load > 3 seconds.

---

## 10. Revised Dependency List (`pubspec.yaml`)

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  # Networking
  http: ^1.2.2

  # State management
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.6.1

  # Navigation
  go_router: ^14.6.2

  # Storage
  flutter_secure_storage: ^9.2.2
  hive_flutter: ^1.1.0

  # Firebase
  firebase_core: ^3.8.0
  firebase_messaging: ^15.1.5
  firebase_crashlytics: ^4.1.5
  firebase_analytics: ^11.3.5
  firebase_performance: ^0.10.0+5

  # UI
  cached_network_image: ^3.4.1
  flutter_local_notifications: ^18.0.1
  shimmer: ^3.0.0

  # Media
  image_picker: ^1.1.2
  file_picker: ^8.1.4

  # Localization
  intl: ^0.19.0
  flutter_localizations:
    sdk: flutter

  # Security
  local_auth: ^2.3.0

  # Utils
  equatable: ^2.0.7
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  riverpod_generator: ^2.6.1
  build_runner: ^2.4.13
  freezed: ^2.5.7
  json_serializable: ^6.8.0
  mocktail: ^1.0.4
  integration_test:
    sdk: flutter
```

---

## 11. Phased Delivery Plan

### Phase 1 — Foundation (Weeks 1–3)

**Goal:** Replace fragile patterns with production-grade infrastructure.

- [ ] Add `flutter_riverpod` and migrate `ParentSessionController` to `AuthNotifier`
- [ ] Add `go_router` with auth redirect guard
- [ ] Add timeout + 401 interceptor to `ApiClient`
- [ ] Add `firebase_core` + `firebase_crashlytics` bootstrap
- [ ] Add `flutter analyze` + `flutter test` CI workflow
- [ ] Backend: `POST /api/auth/refresh` endpoint
- [ ] Backend: `GET /api/parent/children` endpoint
- [ ] Update `TokenStore` to store both access + refresh tokens

**Exit gate:** App bootstraps, auth works, CI passes on every PR.

---

### Phase 2 — Core Features (Weeks 4–6)

**Goal:** Complete the attendance request flow and add real dashboard data.

- [ ] Backend: `GET /api/parent/dashboard` aggregation endpoint
- [ ] Mobile: Dashboard page with real child data (attendance rate, pending requests)
- [ ] Mobile: Child selector widget (multi-child support)
- [ ] Mobile: Attendance request detail page with status timeline
- [ ] Mobile: File/image attachment in new request form
- [ ] Mobile: Pagination on request list (infinite scroll)
- [ ] Mobile: Offline cache for dashboard + request list (Hive)
- [ ] Mobile: Pull-to-refresh on all list pages

**Exit gate:** Parent can see real child data, submit requests with attachments, and use the app offline.

---

### Phase 3 — Notifications + Push (Weeks 7–8)

**Goal:** Parents receive timely updates without opening the app.

- [ ] Backend: `DeviceToken` model + `POST /api/devices/register`
- [ ] Backend: `PATCH /api/notifications/:id/read`
- [ ] Backend: Extend `notificationService` to send FCM push
- [ ] Mobile: `firebase_messaging` integration (foreground + background)
- [ ] Mobile: `flutter_local_notifications` for foreground messages
- [ ] Mobile: Notifications page with unread badge
- [ ] Mobile: Register device token on login; deregister on logout

**Exit gate:** Parent receives push notification when request is reviewed; notification appears in-app inbox.

---

### Phase 4 — Messaging + Settings (Weeks 9–11)

**Goal:** Enable direct parent-teacher communication.

- [ ] Backend: Message thread model + `GET/POST /api/parent-messages`
- [ ] Backend: `POST /api/parent-messages/:threadId/reply`
- [ ] Mobile: Messages threads list page
- [ ] Mobile: Thread detail page with reply
- [ ] Mobile: Compose new message page
- [ ] Mobile: Settings page (profile, change password, notification prefs, language)
- [ ] Mobile: Arabic localization (`app_ar.arb`)
- [ ] Mobile: RTL layout support

**Exit gate:** Parent can message a teacher and receive a reply; app works in Arabic.

---

### Phase 5 — Hardening + Launch (Weeks 12–14)

**Goal:** Production-ready quality, security, and performance.

- [ ] Mobile: Biometric lock (`local_auth`)
- [ ] Mobile: Screenshot prevention
- [ ] Mobile: Accessibility audit (contrast, tap targets, screen reader)
- [ ] Mobile: Performance profiling (dashboard load < 2s on mid-range device)
- [ ] Backend: Tenant isolation tests for all parent endpoints
- [ ] Backend: Audit log for parent request submissions
- [ ] Backend: Rate limiting on mobile auth endpoints
- [ ] CI: Android + iOS build artifacts in CI
- [ ] Release: Firebase App Distribution → Play Store Internal Track → TestFlight

**Exit gate:** Zero P0/P1 defects; crash-free rate > 99.5% in staging; accessibility checklist signed off.

---

## 12. Definition of Done (Production)

A feature is production-ready when:

1. Implemented, code-reviewed, and merged.
2. Unit + widget tests added and passing in CI.
3. Validated on Android (API 26+) and iOS (15+).
4. Validated on small screen (360dp) and large screen (412dp).
5. Validated in both English and Arabic.
6. No critical lint/analyze failures.
7. Crash-free rate > 99.5% in staging over 48 hours.
8. Backend endpoints have tenant isolation tests passing.
9. Rollback plan documented for any schema or API changes.

---

## 13. Risk Register

| Risk | Impact | Probability | Mitigation |
|---|---|---|---|
| Backend parent endpoints not ready | High | Medium | Mock API layer in mobile; parallel backend sprint |
| FCM token management complexity | Medium | Medium | Use Firebase Admin SDK; test on real devices early |
| Arabic RTL layout breaks existing widgets | Medium | High | Add RTL smoke tests in CI; use `Directionality` widget |
| Refresh token race condition (multiple tabs) | Medium | Low | Use mutex in `TokenRefreshService`; single in-flight refresh |
| App Store review rejection | High | Low | Follow Apple HIG; no private API usage; privacy manifest |
| Multi-child data leakage | Critical | Low | Strict parent-child relationship check on every API call |
| Offline cache stale data confusion | Medium | Medium | Show "last updated" timestamp; clear cache on logout |
