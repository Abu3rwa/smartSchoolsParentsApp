# Parent Flutter App — Incomplete Features Review

**Scope:** `mobile/lib/parent` (Flutter parent app only)  
**Purpose:** Identify features that are partially implemented, unreachable, stubbed, or missing expected behavior.  
**No code changes;** review only.
    
---

## 1. Navigation & Routing

### 1.1 Settings page unreachable
- **Location:** `app/router.dart` — `/settings` redirects to `/profile`.
- **Reality:** `ParentSettingsPage` exists and is fully implemented (language, notification toggles, save to backend). Backend exposes `GET/PATCH /api/parent/settings`.
- **Gap:** Users have no way to open Settings; the feature is effectively dead.
- **Suggestion:** Either register `/settings` to `ParentSettingsPage` (and optionally link from Profile) or remove the settings module and redirect until product is ready.

### 1.2 Debug / device-token page in production router
- **Location:** Router still registers a debug route (e.g. device tokens) that is reachable in all builds.
- **Gap:** Diagnostic surface is available in production if the route is discovered.
- **Suggestion:** Gate the route with `kDebugMode` or a build flavor so it is not registered in release.

---

## 2. Home & Dashboard

### 2.1 Unused home widget modules
- **Location:** `features/home/widgets/` — multiple standalone widgets are never imported by `parent_home_page.dart`.
- **Files:** `home_student_status_card.dart`, `home_priority_insight_card.dart`, `home_quick_actions_grid.dart`, `home_child_switcher.dart`, `home_recent_updates_card.dart`, `home_dashboard_summary_strip.dart`, `home_feature_flag.dart`, `home_loading_skeleton.dart`, `home_state_card.dart`.
- **Gap:** Either leftover from a refactor or planned composition that never happened. Adds maintenance and confusion.
- **Suggestion:** Either wire these into the home page where they add value or delete them and keep a single source of truth (e.g. inline or a single home widget set).

### 2.2 Standards progress in performance card
- **Location:** Home performance card shows "Attendance" and "Overall performance" with circular charts. There is no "Standards progress" data.
- **Backend:** No parent-facing API for standards-based progress; backend has standards practice for students and SB gradebook elsewhere.
- **Gap:** If product expects "standards progress" for parents, the app has no data source; the card could show a placeholder or "—" until an API exists.
- **Suggestion:** Define product requirement: either add a parent standards-progress API and wire it here, or remove/label the concept as "coming later."

---

## 3. Messaging

### 3.1 New conversation uses hardcoded first message
- **Location:** `compose_teacher_message_sheet.dart` — when starting a thread with a teacher, `body` is fixed to `"Hi"` and `subject` to `""`.
- **Gap:** Parent cannot type an initial message or subject; every new thread starts with "Hi" only.
- **Suggestion:** Add subject and body fields to the compose sheet and pass user-entered values into `startThreadWithTeacher`.

### 3.2 Message send success tied to mark-read
- **Location:** `parent_messages_notifier.dart` — after sending a reply, marking the thread read is part of the same flow; if mark-read fails, the whole operation can throw.
- **Gap:** Reply may already be sent; user sees failure and may retry, causing duplicate messages.
- **Suggestion:** Treat send and mark-read as separate steps; on send success, complete UX and do mark-read as best-effort (log errors, do not fail the send).

### 3.3 Unhandled async in message thread page
- **Location:** `message_thread_page.dart` — initial load, timer-based refresh, and read-mark calls can throw without try/catch.
- **Gap:** Unhandled exceptions in poor network conditions.
- **Suggestion:** Wrap background load, refresh, and mark-read in try/catch and surface errors in a controlled way (e.g. snackbar or inline message).

---

## 4. Profile & Account

### 4.1 No profile edit
- **Location:** Profile page is read-only (name, email, school, role, children list).
- **Gap:** No way to change name, email, or other profile fields from the app.
- **Suggestion:** If product requires it, add profile edit UI and backend support; otherwise document as out of scope.

### 4.2 No forgot password / change password
- **Location:** Login page has email + password only; no "Forgot password?" or "Change password" in profile/settings.
- **Gap:** Users cannot reset or change password from the parent app.
- **Suggestion:** Add forgot-password flow (if backend supports it) and optionally change-password in profile/settings.

### 4.3 No way to link/unlink children
- **Location:** Profile shows "linked" children from dashboard data; no action to add or remove a link.
- **Gap:** Linking is typically done by school admin; if parents should be able to request or manage links, that flow is missing.
- **Suggestion:** Clarify product ownership of child linking; if parent-initiated linking is required, add the flow and API.

---

## 5. Reports & Updates

### 5.1 Report detail reuses update detail
- **Location:** `ParentReportDetailPage` only builds `UpdateDetailPage(updateId: reportId)`.
- **Gap:** Report and update detail are the same UI/API. If reports have different types (e.g. PDF, different fields), they are not distinguished.
- **Suggestion:** If reports need different rendering or endpoints, implement a report-specific detail page and API; otherwise document that reports are a subtype of updates.

### 5.2 Update/report detail HTML and WebView
- **Location:** `update_detail_page.dart` uses `webview_flutter` for HTML content.
- **Gap:** Depends on backend sending safe, well-formed HTML; no dedicated handling for report-specific layout or attachments (e.g. PDF).
- **Suggestion:** If reports include PDFs or other formats, add appropriate viewers or links; keep HTML path and ensure backend sanitization.

---

## 6. Calendar

### 6.1 Calendar pagination
- **Location:** `calendar_notifier.dart` fetches month events with a fixed `limit: 100`.
- **Gap:** Months with more than 100 events will have events dropped silently; no "load more" or pagination loop.
- **Suggestion:** Either page until `hasMore == false` (or equivalent) or add explicit "load more" and document the limit.

### 6.2 Calendar API scope
- **Location:** App calls `/api/calendar/events` and `/api/calendar/upcoming`; backend calendar routes exist and are protected.
- **Gap:** Confirm whether calendar is school-wide or parent/child-scoped; if parent should only see events for their children's classes, backend may need filtering.
- **Suggestion:** Align backend contract with product: parent sees all school events vs. filtered by linked children.

### 6.3 Calendar notification preferences
- **Location:** App has UI for calendar notification preferences and calls `/api/calendar/notifications/preferences`.
- **Gap:** Verify backend implements these endpoints for parent role and that preferences are applied to push/email for calendar events.
- **Suggestion:** Test parent calendar preference get/update and notification delivery.

---

## 7. Data Loading & State

### 7.1 FutureBuilder refetch on rebuild
- **Location:** Progress-related pages (attendance summary, timetable, child reports) use `FutureBuilder` with futures created in build (e.g. repository method called directly).
- **Gap:** Every rebuild can trigger a new API call; no caching or stable future reference.
- **Suggestion:** Move async load into a notifier/controller or cache the future by key (e.g. childId + date range); refresh only on explicit action or invalidation.

### 7.2 Home performance card academic stats
- **Location:** Home performance card fetches academic stats per selected child via `ParentAcademicsRepository.getAcademicStats` inside a `FutureBuilder`.
- **Gap:** Same refetch-on-rebuild pattern; switching child creates a new future, which is expected, but rebuilds of the same child can refetch.
- **Suggestion:** Consider caching by childId (and optionally date range) in a small notifier or in the dashboard notifier so the home page does not refetch unnecessarily.

---

## 8. Push & Notifications

### 8.1 Local notification handling
- **Location:** `ParentLocalNotificationService` and `ParentPushBootstrapService` handle FCM and local notifications; deep links route to updates, messages, reports, etc.
- **Gap:** Verify all notification payload shapes (update, message, report, attendance) are mapped to the correct routes and that missing/invalid payloads do not crash.
- **Suggestion:** Document expected payload formats and add defensive checks and logging for unknown types.

### 8.2 Settings notification toggles vs backend
- **Location:** Settings page allows toggling push, email, attendance, grades, homework, reports. Backend `ParentSetting` and push logic (e.g. `pushNotificationService.js`) respect disabled settings.
- **Gap:** Settings are unreachable (see 1.1); once Settings is reachable, confirm each toggle is reflected in backend and in actual notification delivery.
- **Suggestion:** After exposing Settings, test each toggle against backend and push/email behavior.

---

## 9. Auth & Session

### 9.1 Token refresh and empty refresh token
- **Location:** `auth_repository.dart` and `token_refresh_service.dart` persist whatever refresh token the backend returns.
- **Gap:** If backend omits or sends an empty refresh token on refresh, client may overwrite a valid token and lose refresh capability.
- **Suggestion:** If the response refresh token is empty, keep the existing one; optionally validate backend contract (e.g. always return refresh token on refresh).

### 9.2 Saved credentials
- **Location:** Login can prefill saved email; password is intentionally not saved (`saveParentLoginCredentials(..., password: '')`).
- **Gap:** Documented as security choice; no "remember me" with password.
- **Suggestion:** No change needed unless product explicitly requires optional password save with clear security review.

---

## 10. Accessibility & Localization

### 10.1 Language setting
- **Location:** Settings page offers Language (e.g. English, Arabic); backend stores it in `ParentSetting`.
- **Gap:** Settings is unreachable; app may not apply stored language to the UI (no obvious app-level locale resolution from parent settings in the reviewed code).
- **Suggestion:** When Settings is enabled, ensure app reads saved language and sets locale (e.g. with a top-level locale provider) and that backend is used as source of truth.

### 10.2 RTL and Arabic
- **Location:** If Arabic is supported, RTL layout and string direction need to be verified.
- **Gap:** No explicit RTL or locale-dependent layout observed in the reviewed snippets.
- **Suggestion:** If product supports Arabic, add RTL/locale handling and test with Arabic selected.

---

## 11. Summary Table

| Area              | Item                          | Status        | Priority |
|-------------------|-------------------------------|---------------|----------|
| Routing           | Settings unreachable          | Implemented   | High     |
| Routing           | Debug route in production     | Exposed       | Medium   |
| Home              | Unused home widgets           | Dead code     | Low      |
| Home              | Standards progress data        | No API        | Product  |
| Messaging         | Compose first message         | Hardcoded     | High     |
| Messaging         | Send vs mark-read coupling    | Logic bug     | High     |
| Messaging         | Thread page async handling    | Missing catch | Medium   |
| Profile           | Edit profile                  | Missing       | Product  |
| Profile           | Forgot / change password      | Missing       | Product  |
| Profile           | Link/unlink children          | Missing       | Product  |
| Reports           | Report vs update detail       | Same as update| Product  |
| Calendar          | Pagination > 100 events       | Not implemented| Medium  |
| Calendar          | Parent-scoped events          | Verify API    | Low      |
| Data loading      | FutureBuilder refetch         | Multiple pages| Medium   |
| Push              | Payload and route coverage    | Verify        | Medium   |
| Auth              | Empty refresh token overwrite | Edge case     | Medium   |
| Settings          | Language/locale application   | Unclear       | Low      |

---

## 12. References

- Existing broader review (including Android/iOS, size, tests): `server/docs/FLUTTER_MOBILE_CODE_REVIEW_2026-02-27.md`
- Parent backend: `server/routes/parentRoutes.js`, `server/services/parentDashboardService.js`
- Parent app entry and shell: `mobile/lib/parent/app/parent_app.dart`, `mobile/lib/parent/app/router.dart`

---

## 13. Fix prompts (one at a time)

Use **only one** prompt per task. Do not combine fixes. After applying a fix, verify the app still works before using the next prompt.

---

**Fix 1 — Settings page unreachable**

```
Scope: mobile/lib/parent only. Do this single fix and nothing else. Do not change any other routes, pages, or behavior.

Task: Make the Settings page reachable. In app/router.dart, change the /settings route from a redirect to /profile so that it builds ParentSettingsPage instead. Optionally add a link or button on the Profile page that navigates to /settings (e.g. "Preferences" or "Settings"). Import ParentSettingsPage from the settings feature if not already imported.

Constraints: Do not add or remove any other routes. Do not modify ParentSettingsPage logic or any other file except router and, if you choose, the minimal Profile change for the link. Verify that navigating to /settings shows the settings screen and that existing navigation (dashboard, profile, etc.) still works. Never break anything else.
```

---

**Fix 2 — Debug route in production**

```
Scope: mobile/lib/parent only. Do this single fix and nothing else.

Task: Gate the debug/device-tokens route so it is not registered in release builds. In app/router.dart, find where the debug route (e.g. device tokens debug page) is registered and wrap that registration so it only runs when kDebugMode is true (import foundation.dart if needed). In release, that route must not exist so the URL cannot be opened.

Constraints: Do not remove the route or change its implementation; only hide it in release. Do not change any other routes or shell behavior. Never break anything else.
```

---

**Fix 3 — Compose sheet: subject and body for new thread**

```
Scope: mobile/lib/parent only. Do this single fix and nothing else.

Task: In features/messages/presentation/widgets/compose_teacher_message_sheet.dart, allow the parent to enter a subject and body for the first message when starting a new thread. Add UI fields (e.g. TextField for subject, TextField or multiline for body) and pass the user-entered values into startThreadWithTeacher instead of the hardcoded body: "Hi" and subject: "". Keep the rest of the compose flow unchanged (teacher list, open conversation, loading states).

Constraints: Do not change the messages API, notifier method signatures (only the call site and the values passed), or any other screen. Never break anything else.
```

---

**Fix 4 — Decouple send from mark-read in messaging**

```
Scope: mobile/lib/parent only. Do this single fix and nothing else.

Task: In features/messages/application/parent_messages_notifier.dart, in the send-reply flow: after the reply is sent successfully, do not let a failure in markThreadRead cause the whole operation to throw. Treat mark-read as best-effort: call it after send success, catch and log any error, and do not rethrow. The UI should show success when the message is sent; mark-read failure should not show as send failure or trigger retries that could duplicate the message.

Constraints: Do not change the send API or the order of operations except to catch and isolate mark-read errors. Do not change any other notifier methods or the message thread page behavior. Never break anything else.
```

---

**Fix 5 — Message thread page: handle async errors**

```
Scope: mobile/lib/parent only. Do this single fix and nothing else.

Task: In features/messages/presentation/message_thread_page.dart, wrap in try/catch any async operations that are currently unhandled: initial load of thread/messages, timer-based refresh, and the mark-read call (e.g. when opening the thread). On catch, surface the error in a controlled way (e.g. SnackBar or inline message) and do not let unhandled exceptions escape. Keep the existing flow and UI structure; only add error handling.

Constraints: Do not change when or how often load/refresh/mark-read are triggered. Do not change the notifier or API. Never break anything else.
```

---

**Fix 6 — Auth: preserve refresh token when response is empty**

```
Scope: mobile/lib/parent only. Do this single fix and nothing else.

Task: In features/auth/data/auth_repository.dart and/or core/network/token_refresh_service.dart, when persisting tokens after a refresh response: if the backend returns an empty or null refresh token, do not overwrite the existing stored refresh token. Only update the refresh token when the response contains a non-empty value. This prevents losing refresh capability if the backend omits the refresh token in the response.

Constraints: Do not change login flow, token storage keys, or any other auth logic. Never break anything else.
```

---

**Fix 7 — Calendar: pagination for more than 100 events**

```
Scope: mobile/lib/parent only. Do this single fix and nothing else.

Task: In features/calendar/application/calendar_notifier.dart, when fetching month events, if the API returns pagination info (e.g. hasMore or total), loop or fetch next page until all events for the month are loaded (or until hasMore is false). If the API does not support pagination, document the 100-event limit in a comment and do not change behavior. Do not change the calendar UI or any other feature.

Constraints: Do not change the calendar repository method signature or the structure of calendar events. Never break anything else.
```

---

**Fix 8 — FutureBuilder refetch (progress pages)**

```
Scope: mobile/lib/parent only. Do this single fix and nothing else.

Task: On the progress-related pages (attendance summary, timetable, child reports), stop refetching on every rebuild. Cache the future or move the load into a notifier/controller so that the same childId (and date range where applicable) does not trigger a new API call on rebuild. Refresh only when the user explicitly refreshes (e.g. pull-to-refresh) or when childId/params change. Use the minimal change: e.g. cache the Future in State or a small provider keyed by childId + range.

Constraints: Do not change the repository or API. Do not change the UI layout or navigation. Never break anything else.
```

---

**Fix 9 — Push: defensive handling of notification payloads**

```
Scope: mobile/lib/parent only. Do this single fix and nothing else.

Task: In the code that handles incoming FCM/local notification payloads and routes to updates, messages, reports, etc. (e.g. ParentPushBootstrapService or the handler that builds deep-link routes), add defensive checks: if the payload is missing required fields or has an unknown type, do not crash; log and skip or route to a safe default (e.g. dashboard). Ensure all known payload shapes (update, message, report, attendance) still route correctly.

Constraints: Do not change the backend payload format or any other feature. Never break anything else.
```

---

**Fix 10 — Home performance card: cache academic stats**

```
Scope: mobile/lib/parent only. Do this single fix and nothing else.

Task: In parent_home_page.dart, for the performance card that shows attendance and overall performance, avoid refetching academic stats on every rebuild when the selected child has not changed. Cache the result (e.g. by childId) in State or a small ValueNotifier/ChangeNotifier so that rebuilds reuse the last fetch for that child. Still fetch when the child changes or when the user explicitly refreshes the dashboard.

Constraints: Do not change the academic repository or the card UI structure. Never break anything else.
```

