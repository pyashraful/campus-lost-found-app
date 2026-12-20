# Campus Lost & Found (Flutter)

Flutter client for the [campus-lost-found-backend](https://github.com/pyashraful/campus-lost-found-backend) FastAPI service.

## Run it against the backend

1. Start the backend (see its README): Postgres up, migrations applied, then
   ```bash
   uv run python -m app.scripts.seed      # categories, locations, admin
   uv run uvicorn app.main:app --host 0.0.0.0 --reload
   ```
2. Run the app. The API address defaults to `http://10.0.2.2:8000` on the Android
   emulator and `http://localhost:8000` everywhere else. Override it with:
   ```bash
   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000   # e.g. a real phone on your LAN
   ```
   For Flutter web, add the web origin to the backend's `CORS_ORIGINS`.

Sign up in the app (name, email, password of 8+ characters with a letter and a number), or log in with the seeded admin.

## How it is wired

| Area | Backend | Notes |
| --- | --- | --- |
| Sign up / log in / session | `POST /auth/register`, `POST /auth/login`, `GET /users/me` | Token kept in `shared_preferences`; a 401 returns to the login screen |
| Feed, filters, search, counts | `GET /reports`, `/categories` | Closed reports are hidden from the feed |
| Post a report | `POST /reports`, `/categories`, `/locations` | Category/location lists come from the server |
| Item details | `GET /reports/{id}` | |
| Claim an item | `POST /reports/{id}/claims` | Contact info is appended to the private evidence text |
| My Reports | `GET /reports?mine=true` | "Delete" closes the report (no hard delete on the server) |
| My Claims / withdraw | `GET /claims/mine`, `POST /claims/{id}/withdraw` | Approved + report resolved = "returned" |
| Profile | `GET /users/me` | Phone and notification preferences are stored on the device only |

`lib/core/network/` holds the HTTP client; `lib/features/*/data/repositories/api_*.dart` are the API-backed repositories. The `Mock*` repositories remain for the widget tests and offline demos (`CampusLostFoundApp(showAuth: false)`).

## Tests

```bash
flutter test                                                        # unit + widget tests (no server needed)
flutter test --dart-define=E2E_BASE_URL=http://localhost:8000 \
  test/e2e_live_test.dart                                           # live check against a running backend
```

## Not connected yet

- **Photos:** the photo picker is still a demo; images are not uploaded (`POST /reports/{id}/image` exists on the backend).
- **Reviewing claims (owner side):** the backend supports approve/reject and handover; the app has no screen for it yet.
- **Notifications:** `GET /notifications` is ready on the backend; the app has no notifications screen.
- **Flagging a report:** local only until the backend's flag/moderation chunk (11) exists.
- Reward, private hint, reporter contact, and bookmarks have no backend fields (bookmarks are kept on the device).
