# Parent App UI/UX Changelog (Core Wave)

Date: 2026-02-22
Scope: Parent core screens (`dashboard`, `updates`, `messages`, `attendance requests`) with additive non-breaking changes only.

## Phase 1: Design System Foundation
- Added spacing scale tokens in `mobile/lib/parent/theme/app_spacing.dart`.
- Added reusable UI components in `mobile/lib/parent/features/shared/presentation/parent_page_components.dart`:
  - `ParentPageScaffold`
  - `ParentStateView`
  - `ParentHeroBanner`
  - `ParentSectionHeader`
  - `StatusPill`
  - `MetricCard`

## Phase 2: Updates UX Completion
- Added `UpdatesRepository.markAllAsRead()` integration:
  - `PATCH /api/parent/updates/read-all`
- Added `UpdatesNotifier.markAllAsRead()` with optimistic UI + rollback on failure.
- Added mark-all action button to updates header UI.

## Phase 3: Attendance Requests UX Completion
- Added request detail API method:
  - `AttendanceRequestsRepository.getRequestById(String id)`
- Added request detail page:
  - `mobile/lib/parent/features/attendance_requests/presentation/attendance_request_detail_page.dart`
- Added request detail route:
  - `/requests/:requestId`
- Replaced request card placeholder tap with real navigation.

## Phase 4: Messages UX Refinement
- Standardized loading/error/empty states to shared `ParentStateView` usage.
- Kept realtime behavior and polling fallback intact.
- Preserved compose sheet behavior and thread navigation.

## Phase 5: Dashboard Core Polish
- Added shared metric card strip for:
  - unread updates
  - pending requests
  - attendance rate
- Normalized spacing rhythm using `AppSpacing` tokens in dashboard content.

## Phase 6: Routing and Contract-Safe Alignment
- Fixed report deep-link mapping:
  - `/open/report/:id` now maps to `/reports/:id`
- Added report route:
  - `/reports/:id`
- Updated report list navigation to use report route instead of updates route.

## Test Coverage Added (Core)
- `mobile/test/parent/updates_notifier_test.dart`
  - `markAsRead` success/failure
  - `markAllAsRead` success/failure with rollback
- `mobile/test/parent/attendance_requests_notifier_test.dart`
  - list load
  - cancel request state transition
- `mobile/test/parent/parent_state_view_test.dart`
  - loading/error/empty state rendering

## Post-Core Reliability Patch (Messaging Realtime)
- Parent mobile realtime:
  - Added websocket health timeout and auto-reconnect in `mobile/lib/parent/features/messages/data/parent_messages_realtime_service.dart`.
  - Added immediate thread detail refresh on realtime events in `mobile/lib/parent/features/messages/application/parent_messages_notifier.dart`.
  - Added safer queued/debounced sync behavior when realtime events arrive during in-flight refresh.
- Parent thread UX:
  - Added auto-scroll/read sync for incoming messages in `mobile/lib/parent/features/messages/presentation/message_thread_page.dart`.
- Teacher web realtime:
  - Added websocket health timeout handling in `server/client/src/services/messagesRealtimeService.js` to avoid stale “connected but not receiving events” state.
