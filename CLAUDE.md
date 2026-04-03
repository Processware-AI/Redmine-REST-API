# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Flutter web application for task management via the Redmine REST API. Authenticates using Redmine API keys and provides dashboard, issue management, project management, time entry tracking, and member management features.

## Common Commands

```bash
# Install dependencies
flutter pub get

# Run web app in debug mode
flutter run -d chrome

# Static analysis (must pass with no issues)
flutter analyze

# Run tests
flutter test

# Run a single test file
flutter test test/widget_test.dart

# Build for web deployment
flutter build web
```

## Architecture

### State Management: Riverpod

All state is managed through `flutter_riverpod` providers. No code generation (riverpod_generator) is actively used yet — providers are defined manually using `FutureProvider`, `StateProvider`, and `StateNotifierProvider`.

### Feature-Based Structure

```
lib/
├── core/                  # Shared infrastructure
│   ├── api/               # Dio HTTP client, endpoints, API service
│   ├── models/            # Data models (Issue, Project, TimeEntry, User, Membership)
│   ├── router/            # GoRouter configuration with auth redirect
│   ├── theme/             # Material 3 theme (Redmine-branded colors)
│   └── widgets/           # AppShell with NavigationRail layout
├── features/
│   ├── auth/              # Login screen + auth state (API key stored in flutter_secure_storage)
│   ├── dashboard/         # Overview: my issues, recent updates, time entries
│   ├── issues/            # CRUD, filtering by status, detail view
│   ├── projects/          # List, detail with trackers/modules
│   ├── time_entries/      # CRUD for time logging
│   └── members/           # Project membership management (add/remove)
```

### Key Design Decisions

- **Authentication**: API key + Redmine URL stored in `flutter_secure_storage`. Auto-login on app start via `AuthNotifier._tryAutoLogin()`. GoRouter redirect guards all routes behind auth.
- **API Layer**: Single `RedmineApiService` class wraps all Redmine REST endpoints. `RedmineInterceptor` injects base URL and API key from `redmineConfigProvider` into every Dio request.
- **Routing**: `go_router` with a `ShellRoute` that wraps all authenticated pages in `AppShell` (NavigationRail sidebar). Login route is outside the shell.
- **Models**: Hand-written `fromJson`/`toJson` (no freezed/json_serializable code generation in use). `IdName` is the common Redmine reference type (id + name pair).
- **UI Pattern**: Each feature has `providers/`, `screens/`, and optionally `widgets/` directories. Screens are the routed pages; widgets are reusable components within a feature.

### Redmine API

All API calls go through `RedmineApiService` (`lib/core/api/redmine_api_service.dart`). Endpoints are centralized in `ApiEndpoints`. The API expects JSON and uses `X-Redmine-API-Key` header authentication.

### UI Language

User-facing strings are in Korean. Navigation labels and page titles use English.
