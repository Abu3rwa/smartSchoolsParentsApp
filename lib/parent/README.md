# Parent Mobile Module

This folder now includes an initial implementation of the parent app plan.

## Implemented
- Modular app bootstrap in `app/`
- Theming in `theme/`
- Auth session flow (login + token persistence)
- Parent home screen with backend health
- Attendance requests:
  - list existing requests
  - submit new request

## Structure
- `app/`
- `config/`
- `core/network/`
- `core/storage/`
- `features/auth/`
- `features/attendance_requests/`
- `features/home/`

## Next Milestones
1. Parent messaging threads (in-app inbox + replies)
2. Child progress feature (grades/attendance summaries)
3. Push notifications and unread counters
