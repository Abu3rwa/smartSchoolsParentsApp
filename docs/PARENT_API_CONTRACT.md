# Parent API Contract

Document version: 1.0
Last updated: 2026-02-21
Scope: Parent mobile app (`mobile/`) + backend API (`server/`)

Related:
- `mobile/PARENT_APP_MASTER_IMPLEMENTATION_PLAN.md` (combined product + UI execution plan)

## 1) Contract Rules

- Base URL: `${API_BASE_URL}`
- Auth: `Authorization: Bearer <access_token>`
- Tenant scope: derived from authenticated user school context
- Response envelope:
  - Success: `{ "success": true, "data": ... }`
  - Error: `{ "success": false, "message": "..." }`

## 2) P0 Endpoints (Full Functional Parent App)

### 2.1 Parent Children

`GET /api/parent/children`

Purpose:
- List children linked to authenticated parent.

Response:
```json
{
  "success": true,
  "data": [
    {
      "id": "student_id",
      "name": "Ahmed Ali",
      "studentId": "S-1023",
      "class": "Grade 5A",
      "grade": "Grade 5",
      "section": "A",
      "academicYear": "2025-2026",
      "photoUrl": null
    }
  ]
}
```

### 2.2 Parent Dashboard

`GET /api/parent/dashboard`

Purpose:
- Summary payload for dashboard header and unread badge.

Response:
```json
{
  "success": true,
  "data": {
    "academicYear": "2025-2026",
    "children": [],
    "unreadNotificationsCount": 3,
    "pendingRequestsCount": 1
  }
}
```

### 2.3 Parent Updates Feed

`GET /api/parent/updates?page=1&limit=20&childId=&type=&unreadOnly=false`

Purpose:
- Parent-scoped inbox feed with pagination.

Response:
```json
{
  "success": true,
  "data": {
    "updates": [],
    "pagination": { "page": 1, "limit": 20, "total": 0, "totalPages": 0 },
    "unreadCount": 0
  }
}
```

`GET /api/parent/updates/:id`

Purpose:
- Single update detail with full message/html content.

`PATCH /api/notifications/:id/read`

Purpose:
- Mark one update read.

`PATCH /api/parent/updates/read-all`

Purpose:
- Mark all unread parent updates as read (optional UI action but recommended).

Response:
```json
{
  "success": true,
  "data": { "updated": 5 }
}
```

### 2.4 Attendance Requests

`GET /api/attendance-request-types`

Purpose:
- List request types with behavior flags.

`GET /api/attendance-requests/eligible-students`

Purpose:
- Students parent can submit request for.

`POST /api/attendance-requests`

Purpose:
- Create request for selected student.
- Supporting proof document is optional for parent flow.

Request:
```json
{
  "requestType": "request_type_id",
  "requestDate": "2026-02-21",
  "fromTime": "08:00",
  "toTime": "09:00",
  "student": "student_id",
  "notes": "optional note"
}
```

`GET /api/attendance-requests?page=1&limit=20`

Purpose:
- Parent request history list.

`GET /api/attendance-requests/:id`

Purpose:
- Request detail screen.

`PATCH /api/attendance-requests/:id/cancel`

Purpose:
- Parent can cancel own pending request.

Request:
```json
{ "reason": "optional reason" }
```

### 2.5 Child Attendance and Academics

`GET /api/parent/children/:childId/attendance-summary?from=YYYY-MM-DD&to=YYYY-MM-DD`

Purpose:
- Monthly/term attendance stats.

Response:
```json
{
  "success": true,
  "data": {
    "childId": "student_id",
    "present": 18,
    "absent": 2,
    "late": 1,
    "attendanceRate": 90.0
  }
}
```

`GET /api/parent/children/:childId/grades?term=&subject=&from=&to=`

Purpose:
- Gradebook view for parents.

`GET /api/parent/children/:childId/academic-stats?from=&to=`

Purpose:
- Subject-level academic overview for the selected child.
- Scoring method is `average percentage` (unweighted per assessment).
- Breakdown period is `month`.

Response:
```json
{
  "success": true,
  "data": {
    "childId": "student_id",
    "scoreMethod": "average_percentage",
    "period": "month",
    "overallAverage": 82.4,
    "subjects": [
      {
        "subjectId": "subject_id",
        "subjectName": "Mathematics",
        "subjectCode": "MATH",
        "overallAverage": 84.2,
        "assessments": 12
      }
    ]
  }
}
```

`GET /api/parent/children/:childId/academic-stats/:subjectId?from=&to=`

Purpose:
- Detailed academic breakdown for one subject.
- Includes overall score, category averages, and monthly averages.

`GET /api/parent/children/:childId/timetable`

Purpose:
- Weekly schedule for selected child.

`GET /api/parent/children/:childId/reports?type=daily|monthly|ai&period=`

Purpose:
- Report history and downloadable assets.

### 2.6 Device Push

`POST /api/devices/register`

Request:
```json
{
  "deviceToken": "fcm_or_apns_token",
  "platform": "android"
}
```

`POST /api/devices/unregister`

Request:
```json
{
  "deviceToken": "fcm_or_apns_token"
}
```

### 2.7 Parent Settings

`GET /api/parent/settings`

Purpose:
- Return parent app preferences.

Response:
```json
{
  "success": true,
  "data": {
    "language": "en",
    "notifications": {
      "push": true,
      "email": true,
      "attendance": true,
      "grades": true,
      "reports": true
    }
  }
}
```

`PATCH /api/parent/settings`

Request:
```json
{
  "language": "en",
  "notifications": {
    "push": true,
    "email": false,
    "attendance": true,
    "grades": true,
    "reports": true
  }
}
```

### 2.8 Messaging (Teacher <-> Parent, Class and Specific Recipients)

Core requirement:
- Teacher can send messages to:
  - Parents of a specific class
  - Specific parents
  - Teachers of a specific class
  - Specific teachers
  - Students of a specific class
  - Specific students
- Teacher can combine groups + specific recipients in one message.
- In teacher UI, parent recipients must display as:
  - `Parent of (Student Name)`
  - Example: `Parent of Ahmed Ali`
  - Reason: teacher may not know parent full name.

#### Recipient Picker

`GET /api/messages/recipient-options?classId=<id>&q=<search>`

Purpose:
- Return normalized recipient options for teacher compose UI.
- Supports class-scoped default lists and search.

Response:
```json
{
  "success": true,
  "data": {
    "parents": [
      {
        "recipientType": "parent",
        "recipientKey": "student:65f...:parent:motherEmail",
        "displayName": "Parent of Ahmed Ali",
        "studentId": "65f...",
        "studentName": "Ahmed Ali",
        "delivery": { "userId": "optional_user_id", "email": "mother@example.com" }
      }
    ],
    "teachers": [
      {
        "recipientType": "teacher",
        "recipientKey": "user:75a...",
        "displayName": "Mr. Kareem Hassan",
        "userId": "75a..."
      }
    ],
    "students": [
      {
        "recipientType": "student",
        "recipientKey": "student:65f...",
        "displayName": "Ahmed Ali",
        "studentId": "65f...",
        "userId": "optional_user_id"
      }
    ]
  }
}
```

#### Compose Message (Teacher)

`POST /api/messages/threads`

Purpose:
- Create a message thread and send first message from teacher.
- Resolve recipients from group selectors and explicit recipient keys.

Request:
```json
{
  "subject": "Homework reminder",
  "body": "Please review Chapter 4 before tomorrow.",
  "targets": {
    "classIds": ["class_id_a"],
    "includeParentsOfClass": true,
    "includeTeachersOfClass": true,
    "includeStudentsOfClass": false,
    "specificParentRecipientKeys": ["student:65f...:parent:motherEmail"],
    "specificTeacherUserIds": ["75a..."],
    "specificStudentIds": ["65f..."]
  }
}
```

Response:
```json
{
  "success": true,
  "data": {
    "threadId": "thread_id",
    "messageId": "message_id",
    "recipientCount": 42
  }
}
```

Validation rules:
- Deduplicate recipients across all selected groups and specific picks.
- Enforce teacher scope: teacher can only target classes/students they are authorized for.
- Parent recipients can be user-linked or email-only (fallback).

#### Parent Inbox

`GET /api/parent/messages/threads?page=1&limit=20`

Purpose:
- Parent list of conversations addressed to them.

`GET /api/parent/messages/threads/:threadId`

Purpose:
- Thread detail with ordered messages.

`POST /api/parent/messages/threads/:threadId/replies`

Purpose:
- Parent replies to teacher (and authorized participants in thread).

Request:
```json
{
  "body": "Thank you. We will review it tonight."
}
```

`PATCH /api/parent/messages/threads/:threadId/read`

Purpose:
- Mark thread as read for parent user.

## 3) P1 Endpoints (Monetization)

### 3.1 Entitlements and Plans

`GET /api/parent/entitlements`

Purpose:
- App-level feature gates and paywall decisions.

Response:
```json
{
  "success": true,
  "data": {
    "plan": "growth",
    "status": "active",
    "features": {
      "fullReports": true,
      "multiChildAnalytics": true,
      "prioritySupport": false
    }
  }
}
```

`GET /api/parent/billing/plans`

Purpose:
- Parent-facing plans and pricing.

### 3.2 Checkout and Subscription

`POST /api/parent/billing/checkout-session`

Request:
```json
{
  "planCode": "growth_monthly",
  "successUrl": "app://billing/success",
  "cancelUrl": "app://billing/cancel"
}
```

Response:
```json
{
  "success": true,
  "data": {
    "checkoutUrl": "https://checkout.provider.com/session/...",
    "sessionId": "cs_..."
  }
}
```

`GET /api/parent/billing/subscription`

Purpose:
- Current subscription status, renewal date, and plan.

`POST /api/parent/billing/cancel`

Purpose:
- Cancel at period end.

`POST /api/parent/billing/resume`

Purpose:
- Resume canceled subscription.

`POST /api/parent/billing/apply-coupon`

Request:
```json
{ "code": "WELCOME20" }
```

### 3.3 Billing History

`GET /api/parent/billing/invoices?page=1&limit=20`

Purpose:
- Paid invoices list for receipts and support.

### 3.4 Payment Webhook

`POST /api/parent/billing/webhook`

Purpose:
- Provider webhook for payment success/failure and subscription events.

## 4) Error Contract (Recommended)

Standard API errors:

```json
{
  "success": false,
  "message": "Human-readable message",
  "code": "OPTIONAL_MACHINE_CODE"
}
```

Common codes:
- `AUTH_REQUIRED`
- `FORBIDDEN`
- `NOT_FOUND`
- `VALIDATION_ERROR`
- `PLAN_LIMIT_REACHED`
- `PAYMENT_REQUIRED`

## 5) Delivery Order

1. Implement all P0 endpoints before new parent UI modules.
2. Wire push token registration in mobile session lifecycle.
3. Implement messaging module (`/api/messages/*`, `/api/parent/messages/*`) with recipient picker rules.
4. Add parent settings endpoints and screen.
5. Implement P1 billing and entitlements with feature flags.
6. Add analytics events for conversion funnel:
   - `paywall_viewed`
   - `checkout_started`
   - `checkout_completed`
   - `subscription_cancelled`
