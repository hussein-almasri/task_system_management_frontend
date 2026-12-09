# Task Management System

Flutter client for the Laravel Task Management System API.

## Run locally

Start the backend from its project directory:

```powershell
php artisan serve --host=0.0.0.0 --port=8000
```

From the Flutter project directory, install dependencies and run the app:

```powershell
flutter pub get
flutter run
```

The app reads the API root from the `API_BASE_URL` Dart define. It must include
the `/api` path:

| Runtime | Base URL |
| --- | --- |
| Android Emulator | `http://10.0.2.2:8000/api` (default) |
| Physical Android device | `http://<computer-LAN-IP>:8000/api` |
| Flutter Web | `http://127.0.0.1:8000/api` (default) |

Override the default when starting Flutter, for example:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.25:8000/api
```

Replace the example LAN address with the computer's reachable address. The
backend must be reachable from the device, and a browser deployment must allow
the web app's origin through Laravel CORS. Use HTTPS for deployed environments.
Android debug builds permit HTTP for local development; release builds should
use HTTPS.
The Web secure-storage implementation also requires a secure context (HTTPS or
localhost).

## Authentication foundation

The client integrates `POST /api/login`, `GET /api/me`, and `POST /api/logout`.
It stores the Sanctum token using `flutter_secure_storage`, restores sessions
from `/api/me`, and selects the authenticated workspace from the backend role.
Dashboards and public registration are intentionally out of scope for this
milestone.

`ApiClient.checkBackendConnectivity()` checks Laravel's `/up` health route
(declared in the backend bootstrap) without sending credentials or a bearer
token. It throws the same typed API errors as other requests when unreachable.

## Admin dashboard

The admin dashboard reads the department count from `GET /api/departments`.
That endpoint currently returns the complete, unpaginated collection. User and
task list endpoints also return complete collections without count metadata, so
their totals and a recent-task preview remain unavailable rather than
downloading those lists for dashboard statistics. Management entries are
disabled until their modules are implemented.
