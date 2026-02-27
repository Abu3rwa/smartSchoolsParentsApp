# Parent App Master Implementation Plan

Document version: 1.1  
Last updated: 2026-02-21  
Scope: Parent mobile app (`mobile/`) + backend API (`server/`)

## Goal

Deliver a full parent product that can convert and retain paying users:
- Professional, trust-building UI
- Fully functional parent workflows
- Messaging that matches real school communication patterns
- Monetization-ready backend and entitlement gates

## Product Tracks

- `Track A: Platform & API`  
  Source of truth: `mobile/PARENT_API_CONTRACT.md`
- `Track B: UI/UX Enhancement`  
  Source of truth: this document

## Track A Summary (Functional + Revenue)

### A1. Core Parent Functionality (P0)

1. Parent dashboard, children, updates feed/detail, mark-read, mark-all-read
2. Attendance requests: list/create/detail/cancel, eligible students
3. Child academics: attendance summary, grades, timetable, reports
4. Parent settings and notification preferences
5. Device token registration/unregistration for push
6. Messaging module:
   - Teacher targets:
     - Parents of class
     - Specific parents
     - Teachers of class
     - Specific teachers
     - Students of class
     - Specific students
   - Teacher UI parent labels:
     - `Parent of (Student Name)`

### A2. Monetization Readiness (P1)

1. Parent entitlements endpoint
2. Billing plans endpoint
3. Checkout session endpoint
4. Subscription status/cancel/resume endpoints
5. Coupon endpoint
6. Invoices endpoint
7. Billing webhook endpoint

## Track B: Parent App UI Enhancement Plan

Design principle:
- Keep business logic, routing, and state behavior unchanged.
- Enhance only visual presentation and interaction quality.

### B1. Theme & Typography

Files:
- `mobile/pubspec.yaml`
- `mobile/lib/parent/theme/parent_theme.dart`
- `mobile/lib/parent/theme/app_spacing.dart` (new)

Changes:
1. Add `google_fonts: ^6.2.1`
2. Apply Inter font across text theme
3. Add semantic color tokens in theme:
   - `attendanceGood`
   - `attendanceLow`
   - `pendingAmber`
   - `approvedGreen`
   - `rejectedRed`
4. Increase card radius to `20`
5. Add subtle card elevation/shadow
6. Improve `NavigationBar` label size and selected state visibility
7. Create spacing tokens:
   - `8, 12, 16, 20, 24, 32`

### B2. Login Page

File:
- `mobile/lib/parent/features/auth/presentation/parent_login_page.dart`

Changes:
1. Two-zone layout:
   - Top 35%: branded gradient, icon/avatar, app title
   - Bottom 65%: white rounded panel with form
2. Add tagline:
   - `Stay connected to your child's school journey`
3. Larger circular logo avatar (~60)
4. Footer:
   - `Powered by Grade Bridge`
5. Keep form/auth logic unchanged

### B3. Home / Dashboard

File:
- `mobile/lib/parent/features/home/parent_home_page.dart`

Changes:
1. Header panel:
   - Taller
   - Time-of-day emoji greeting
   - Styled academic-year chip
   - Optional soft bottom wave using `ClipPath`
2. Stats row:
   - Left accent color by metric
   - Trend/neutral icon behavior
   - Material ripple tap feedback
3. Student overview:
   - Replace linear bar with circular attendance arc
   - Color labels:
     - Green `>= 90`
     - Amber `80–89`
     - Red `< 80`
   - Student initials avatar
4. Quick actions:
   - 2x2 icon tile grid
   - Requests, Updates, Calendar (disabled), Messages (disabled)
5. Recent updates:
   - Type-based accent bars
   - `New` badge for unread

### B4. Attendance Requests List

File:
- `mobile/lib/parent/features/attendance_requests/presentation/attendance_requests_page.dart`

Changes:
1. Summary strip becomes horizontal metric cards with icons
2. Request cards:
   - Status left border colors:
     - Pending orange
     - Approved green
     - Rejected red
     - Cancelled grey
   - Type icon near label
   - Chevron affordance
3. Pending badge pulse animation (`FadeTransition`)
4. Add persistent `FloatingActionButton.extended`:
   - `+ New Request`

### B5. New Attendance Request Form

File:
- `mobile/lib/parent/features/attendance_requests/presentation/new_attendance_request_page.dart`

Changes:
1. Stronger AppBar hierarchy and shadow
2. Compact top stepper:
   - `Type & Student`
   - `Date & Notes`
3. Replace plain date button with date info card
4. Notes field with softer filled container style
5. Styled info card for guidance text

### B6. Updates List + Detail

Files:
- `mobile/lib/parent/features/updates/presentation/updates_page.dart`
- `mobile/lib/parent/features/updates/presentation/update_list_tile.dart`
- `mobile/lib/parent/features/updates/presentation/update_detail_page.dart`

Changes:
1. Hero unread banner at top (`N Unread Updates`)
2. Enhanced skeleton loading shimmer (pure Flutter gradient animation)
3. Type color coding for icon badges:
   - Grade: amber
   - Attendance: teal
   - Announcement: violet
   - Report: blue
   - Request status: orange
4. Matching left accent per type
5. Clearer unread dot and unread/read state contrast
6. Preserve structured content readability in detail

## Delivery Sequence (Combined)

### Phase 1 (Now)

1. Finalize contract + messaging recipient rules
2. Finish P0 blockers:
   - child grades
   - attendance summary
   - settings endpoints
3. Land global theme tokens + spacing + typography

### Phase 2

1. Login, Dashboard, Requests UI pass
2. Updates UI pass (banner, shimmer, type colors)
3. Parent messaging inbox UI scaffold with backend threads

### Phase 3

1. Monetization APIs (`entitlements`, `billing/*`)
2. Paywall/upgrade surfaces in parent app
3. Conversion analytics events

## Verification Plan

### Static Analysis

From `mobile/`:
```powershell
flutter analyze
```

From `server/`:
```powershell
npm test
```

### Manual Verification

1. Login screen visual hierarchy and branding
2. Dashboard clarity and action discoverability
3. Request creation and cancellation flows
4. Updates read/unread state and detail readability
5. Messaging recipient labeling (`Parent of <Student Name>`)
6. Push registration and notification open-path behavior

## Definition of Done

1. No functional regressions in parent auth, dashboard, updates, requests
2. UI polish shipped on all parent screens listed above
3. Messaging supports all required recipient targeting combinations
4. Billing and entitlement APIs available for parent paywall flows
5. `flutter analyze` clean and backend checks pass

## Next Steps Roadmap (Post Current Scope)

### N1. Stabilize Current Core Flows
1. Run end-to-end QA for Dashboard, Requests, Updates, Messages, and Academics
2. Fix blocker and high-priority bugs from real-device testing
3. Close loading, empty, and retry-state UX gaps

### N2. Complete Child Progress Suite
1. Attendance summary screen with date-range support
2. Timetable screen with weekly view and child switching
3. Reports history and report detail screens

### N3. Academics Experience V2
1. Improve category naming clarity and trend readability
2. Add date range controls while keeping month as default
3. Keep score method explicitly labeled as `average percentage`

### N4. Settings and Account Controls
1. Complete settings UI for language and notification preferences
2. Improve account/session management behavior
3. Verify settings persistence and backend sync across app relaunch

### N5. Push and Deep Linking
Status (2026-02-21):
- Mobile wiring landed for device-token lifecycle hooks, `/open` deep-link routing, and app-resume unread refresh.
- Remaining for full production push: FCM/APNs SDK integration to supply runtime device token and notification tap callbacks.
1. Complete device token register/unregister lifecycle
2. Deep link notifications into updates/messages/reports
3. Verify unread counters on refresh and app resume

### N6. Performance and Reliability
1. Cache key parent responses
2. Optimize first-load on slow network
3. Validate timeout and API failure fallback behavior

### N7. Release Readiness
1. Run full parent regression checklist
2. Verify analytics and error monitoring signals
3. Execute staged rollout and monitor post-release

### Suggested Order
1. Stabilization and bug fixes
2. Attendance, timetable, and reports
3. Academics V2 polish
4. Settings completion
5. Push and deep linking
6. Performance hardening
7. Release rollout
