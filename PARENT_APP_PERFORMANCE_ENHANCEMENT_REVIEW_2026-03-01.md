# Parent Flutter App Performance Review and Improvement Plan

**Date:** 2026-03-01  
**Scope:** `mobile/lib/parent`  
**Requested output:** Review-only document (no code changes)

---

## Executive Summary

The main performance risks are not rendering complexity alone; they are **redundant network fetch cycles** and **rebuild-triggered refetch patterns**. The biggest gains will come from:

1. Consolidating message refresh strategy (WebSocket + fallback, not stacked polling loops).
2. Stabilizing `FutureBuilder` futures on progress/home pages.
3. Narrowing rebuild scope in shell/home to avoid whole-page rebuilds on small state changes.

---

## Findings (Ordered by Severity)

## 1) High: Overlapping polling + realtime sync causes avoidable API traffic

**Evidence**
- `mobile/lib/parent/features/messages/presentation/messages_page.dart:74-82` refresh every 15s.
- `mobile/lib/parent/features/messages/presentation/message_thread_page.dart:68-79` force-refresh thread every 4s.
- `mobile/lib/parent/features/messages/application/parent_messages_notifier.dart:339-349` fallback refresh every 12s.
- `mobile/lib/parent/features/messages/application/parent_messages_notifier.dart:372-390` realtime events trigger debounced full refresh.

**Why this hurts**
- Multiple refresh loops can run for the same data, increasing battery/network use and backend load.
- Frequent list mutations and notifier updates increase rebuild frequency and jank risk on lower-end devices.

**Enhancement**
- Keep a single primary strategy: realtime-first when connected, polling-only fallback when disconnected.
- Disable page-level timers when notifier reports active realtime connection.
- Use exponential backoff for fallback polling instead of fixed short intervals.

---

## 2) High: Rebuild-triggered refetch from non-memoized `FutureBuilder` futures

**Evidence**
- Home performance card fetch created directly in build:
  - `mobile/lib/parent/features/home/parent_home_page.dart:264-269`
- Timetable page future recreated in build:
  - `mobile/lib/parent/features/progress/presentation/parent_timetable_page.dart:53-57`
  - `mobile/lib/parent/features/progress/presentation/parent_timetable_page.dart:155-157`
- Child reports page future recreated in build:
  - `mobile/lib/parent/features/progress/presentation/parent_child_reports_page.dart:72-77`
  - `mobile/lib/parent/features/progress/presentation/parent_child_reports_page.dart:170-172`
- Attendance summary page future recreated in build:
  - `mobile/lib/parent/features/progress/presentation/parent_attendance_summary_page.dart:71-77`
  - `mobile/lib/parent/features/progress/presentation/parent_attendance_summary_page.dart:205-207`

**Why this hurts**
- Any unrelated rebuild can trigger another HTTP request for unchanged query params.
- Causes loading flicker, extra backend cost, and slower perceived performance.

**Enhancement**
- Cache futures by request key (`childId + date/month/filter`) in state/notifier.
- Invalidate cache only on explicit refresh or key change.
- Keep `FutureBuilder` stable by assigning futures once per key transition.

---

## 3) Medium: Broad `context.watch` usage rebuilds large UI surfaces

**Evidence**
- Home page watches full notifiers:
  - `mobile/lib/parent/features/home/parent_home_page.dart:34-35`
- App shell watches several full notifiers in one build:
  - `mobile/lib/parent/app/router.dart:389-393`

**Why this hurts**
- Small state changes (e.g., unread count or a loading flag) can rebuild full scaffolds and heavy sections.
- Adds unnecessary work during frequent notifier updates (especially messages/updates).

**Enhancement**
- Replace broad watches with `context.select`/`Selector` for minimal fields.
- Split shell into smaller widgets so app bar/bottom nav/content rebuild independently.

---

## 4) Medium: Layout patterns likely to increase frame build/layout cost in lists

**Evidence**
- Nested non-scrollable `GridView` with `shrinkWrap` in home content:
  - `mobile/lib/parent/features/home/widgets/home_quick_actions_grid.dart:39-42`
- `IntrinsicHeight` per request card item in list:
  - `mobile/lib/parent/features/attendance_requests/presentation/attendance_requests_page.dart:443-444`
- Sorting entire updates list inside build:
  - `mobile/lib/parent/features/updates/presentation/updates_page.dart:64-69`

**Why this hurts**
- `shrinkWrap` grids and `IntrinsicHeight` can force extra layout passes.
- Re-sorting on every rebuild creates avoidable CPU work as the list grows.

**Enhancement**
- Prefer sliver-native composition (`SliverGrid`) for scroll pages.
- Replace `IntrinsicHeight` with explicit layout constraints.
- Keep updates sorted at source (repository/notifier) or cache sorted results when input list changes.

---

## 5) Medium: Calendar day decoration logic does repeated O(days × events) scans in build

**Evidence**
- Every day tile computes range decoration:
  - `mobile/lib/parent/features/calendar/presentation/calendar_page.dart:384-390`
- Decoration helper loops all events each time:
  - `mobile/lib/parent/features/calendar/presentation/calendar_page.dart:455-466`
- `selectedDateEvents` sorts month events on each getter access:
  - `mobile/lib/parent/features/calendar/application/calendar_notifier.dart:47-53`

**Why this hurts**
- Monthly grid rebuilds repeatedly; repeated scans/sorts are avoidable.
- Impact grows with higher event volume.

**Enhancement**
- Precompute a date-index map once per month load (`Map<date, metadata/events>`).
- Cache sorted `monthEvents` and per-day slices in notifier.

---

## 6) Low: Theme object rebuilt from scratch in app build method

**Evidence**
- `mobile/lib/parent/app/parent_app.dart:87` calls `buildParentTheme()` in build.

**Why this hurts**
- Theme construction is non-trivial (font/theme object graph). Rebuilding it repeatedly is unnecessary.

**Enhancement**
- Instantiate theme once (e.g., `final` field in state) unless runtime theming is required.

---

## Improvement Roadmap

## Phase 1 (Highest ROI, lowest risk)
- Unify message refresh policy (disable redundant timers when realtime connected).
- Stabilize/cached futures on home + progress pages.
- Move update sorting out of widget build.

## Phase 2
- Reduce rebuild scope via selectors in shell/home.
- Remove expensive list layout patterns (`IntrinsicHeight`, shrink-wrapped grid in scroll flow).

## Phase 3
- Calendar date-index precomputation and caching.
- Optional theme memoization and micro-optimizations.

---

## Validation Plan (After changes)

- Track API call count/session for:
  - messages list endpoint
  - message thread endpoint
  - attendance/timetable/reports endpoints
- Use Flutter DevTools to compare:
  - average frame build time
  - average frame raster time
  - number of widget rebuilds on home/shell/messages pages
- Success targets:
  - 40-70% reduction in redundant message-related network calls while idle.
  - No repeated fetch for unchanged progress/home filters.
  - Fewer full-shell rebuilds during unread/loading state changes.

---

## Notes

- This is a static code review; runtime profiling numbers were not captured in this pass.
- Existing file `mobile/PARENT_APP_INCOMPLETE_FEATURES.md` already notes some overlap (especially `FutureBuilder` refetch risk). This document focuses specifically on performance impact and implementation priority.
