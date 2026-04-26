# skinly_project

A new Flutter project.

## Backend

This repo now includes a local auth backend in [backend](backend).

Quick start:

1. Open terminal inside `backend`
2. Run `npm install`
3. Copy env file: `copy .env.example .env`
4. Start API: `npm start`

API base URL: `http://localhost:4000`

Main endpoints:

- `GET /api/health`
- `POST /api/auth/register`
- `POST /api/auth/login`
- `GET /api/auth/me` (Bearer token required)

### Environment Config

Flutter API host is now controlled via compile-time env values in [lib/core/config/app_env.dart](lib/core/config/app_env.dart).

Supported envs:

- `dev` (default)
- `staging`
- `prod`

Run examples:

```bash
flutter run --dart-define=APP_ENV=dev
flutter run --dart-define=APP_ENV=staging
flutter run --dart-define=APP_ENV=prod
```

You can also override the full backend host directly:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.8:4000
```

`API_BASE_URL` has priority over `APP_ENV`.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
