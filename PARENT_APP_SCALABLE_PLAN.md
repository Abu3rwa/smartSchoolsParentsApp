# Parent App Plan (Scalable + Maintainable)

## 1. Vision
- Build a dedicated parent mobile app for school-family communication.
- Prioritize trust, clarity, speed, and safe handling of student data.
- Keep backend contracts reusable with current web APIs where possible.

## 2. Product Scope

### 2.1 Phase 1 (MVP)
- Authentication (parent login + session persistence).
- Parent dashboard (child summary: attendance, grades, alerts).
- Attendance requests:
  - Submit request.
  - Track status.
  - View review notes.
- Notifications inbox (system + school notices).
- Profile/settings (language, notifications, account info).

### 2.2 Phase 2
- Parent-teacher messaging (threaded in-app messages).
- Attachments in requests/messages.
- Push notifications (new message, request status, report ready).
- Student progress timeline (attendance + grades trends).

### 2.3 Phase 3
- Multi-child support improvements (switch child context).
- Read receipts and escalation flags.
- AI parent assistant (summaries, suggested follow-up questions).
- Parent calendar (events, meetings, deadlines).

## 3. Architecture Blueprint

### 3.1 App Architecture (Flutter)
- Feature-first modular structure:
  - `lib/parent/app/`
  - `lib/parent/core/`
  - `lib/parent/features/<feature>/`
- Layering per feature:
  - `presentation/` (pages, widgets, view models/state)
  - `application/` (use cases)
  - `domain/` (entities, repository contracts)
  - `data/` (API DTOs, repo implementations)
- Shared core:
  - `core/network/`, `core/storage/`, `core/auth/`, `core/error/`, `core/theme/`.

### 3.2 State Management
- Use one consistent approach app-wide (`Riverpod` recommended).
- Separate UI state from domain state.
- Handle loading/error/empty states explicitly in each feature.

### 3.3 Navigation
- Use `go_router` with guarded routes.
- Route groups:
  - Public: login/forgot password.
  - Protected: dashboard, requests, messages, settings.

### 3.4 Networking
- Central API client with:
  - auth token injection
  - timeout/retry policy
  - standardized error mapping
  - request/response logging in debug only
- Environment-based config using `--dart-define`.

### 3.5 Data & Storage
- Secure token storage (`flutter_secure_storage`).
- Lightweight local cache (optional `hive`/`isar`) for inbox + last dashboard snapshot.
- Offline-safe patterns:
  - Read from cache when network fails.
  - Queue retry for non-critical actions where appropriate.

## 4. Backend Integration Plan

### 4.1 Reuse Existing Endpoints First
- Auth:
  - `/api/auth/login`
  - `/api/auth/me`
- Parent workflows:
  - `/api/attendance-requests`
  - `/api/attendance-requests/eligible-students`
  - `/api/attendance-requests/:id`

### 4.2 Add Parent-Specific Endpoints (If Missing)
- `GET /api/parent/dashboard`
- `GET /api/parent/children`
- `GET /api/parent/notifications`
- Messaging:
  - `GET /api/parent-messages`
  - `POST /api/parent-messages`
  - `POST /api/parent-messages/:id/reply`

### 4.3 API Contract Standards
- Use consistent envelope:
  - `{ success, data, message, meta? }`
- Stable pagination format for list endpoints.
- Standardized error codes for mobile UX mapping.

## 5. Security & Compliance
- Enforce school and relationship scoping on all parent routes.
- Parent can access only linked student data.
- Use short-lived JWT + refresh strategy (if supported).
- Secure storage for tokens and sensitive identifiers.
- Audit trails for request submissions, reviews, and messaging actions.
- PII-safe logging (no sensitive payloads in production logs).

## 6. UX Plan (Mobile-First)

### 6.1 Core UX Principles
- One-thumb friendly layouts.
- Clear status chips and timeline-style updates.
- Accessible contrast and minimum tap area (44dp).
- Minimal form friction with strong validation hints.

### 6.2 Screen Set
- Auth:
  - Login
  - Session expired / re-login
- Dashboard:
  - Child selector
  - Attendance snapshot
  - Recent alerts
- Attendance Requests:
  - Request list
  - Request form
  - Request detail
- Messaging:
  - Threads list
  - Thread detail
  - Compose/reply
- Settings:
  - Notification preferences
  - Language
  - Profile

## 7. Folder Structure (Target)
- `lib/parent/app/`
- `lib/parent/core/config/`
- `lib/parent/core/network/`
- `lib/parent/core/storage/`
- `lib/parent/core/theme/`
- `lib/parent/core/widgets/`
- `lib/parent/features/auth/`
- `lib/parent/features/dashboard/`
- `lib/parent/features/attendance_requests/`
- `lib/parent/features/messages/`
- `lib/parent/features/notifications/`
- `lib/parent/features/settings/`

## 8. Engineering Standards
- Strict lint + format + import order.
- DTO mapping isolated from UI code.
- Avoid direct API calls in widgets.
- Unit tests for use cases/repositories.
- Widget tests for key screens.
- Integration tests for login + submit request + view updates.

## 9. CI/CD Plan
- CI checks:
  - `flutter analyze`
  - `flutter test`
  - build checks for Android/iOS
- Environment pipelines:
  - dev / staging / production configs
- Release process:
  - semantic versioning
  - changelog per release
  - crash + performance monitoring (`Firebase Crashlytics` suggested)

## 10. Rollout Plan

### Sprint 1
- Core app shell, theme, routing, auth integration.
- Parent dashboard (basic data + placeholders).

### Sprint 2
- Attendance request list/form/detail end-to-end.
- Empty/loading/error UX refinement.

### Sprint 3
- Notifications + push integration.
- Security hardening + relationship-scope checks.

### Sprint 4
- Parent messaging MVP.
- Test coverage and production readiness gate.

## 11. Definition of Done (Production)
- Parent can login, see linked child, and submit/track requests.
- All parent APIs enforce role + relationship + school scope.
- No critical lint/analyze/test failures.
- Responsive UX validated on small and large phones.
- Crash-free session benchmark reached in staging.

## 12. Risks & Mitigations
- Inconsistent backend contracts:
  - Mitigation: API adapter layer + contract tests.
- Role/scope regressions:
  - Mitigation: endpoint authorization tests.
- Notification delivery issues:
  - Mitigation: retry policy + in-app notification center fallback.
- Scope creep:
  - Mitigation: strict phase gates and acceptance criteria.
