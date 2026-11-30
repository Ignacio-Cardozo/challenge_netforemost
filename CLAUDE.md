# AccuWeather Flutter Challenge - AI Context Harness

## Project Overview
A weather application built with Flutter and BLoC consuming the AccuWeather public API, following a Figma design specification, strict null safety, and comprehensive automated testing.

## Commands
- **Install dependencies:** `flutter pub get`
- **Format code:** `dart format .`
- **Static analysis:** `flutter analyze`
- **Run all tests:** `flutter test`
- **Code generation (if using freezed/json_serializable):** `dart run build_runner build --delete-conflicting-outputs`

## Architecture & Directory Structure
Use a **Feature-First Clean Architecture** approach to guarantee separation of concerns:
```text
lib/
├── core/
│   ├── constants/      # API endpoints, environment keys, app constants
│   ├── error/          # Custom Failures and Exceptions (Network, Server, Auth, Parsing)
│   ├── network/        # Dio/HTTP client setup, interceptors, timeout configs
│   └── theme/          # Figma colors, typography, spacing, and ThemeData
├── features/
│   └── weather/
│       ├── data/
│       │   ├── datasources/    # Remote data sources calling AccuWeather endpoints
│       │   ├── models/         # DTOs with defensive null-safe parsing (fromJson)
│       │   └── repositories/   # Repository implementations mapping Exceptions to Failures
│       ├── domain/
│       │   ├── entities/       # Pure Dart business models (Equatable)
│       │   └── repositories/   # Abstract repository contracts
│       └── presentation/
│           ├── bloc/           # WeatherBloc, WeatherEvent, WeatherState (using Equatable)
│           ├── pages/          # Main screens matching Figma layouts
│           └── widgets/        # Reusable UI components & dynamic lists
└── main.dart
```

## Core Technical Rules (Challenge Criteria)
1. **State Management (BLoC):**
   - Strictly separate business logic from UI. Widgets only dispatch events and render states (`BlocBuilder` / `BlocListener`).
   - Use `Equatable` for all BLoC Events, States, and Domain Entities to prevent unnecessary rebuilds.
2. **API Consumption & Error Handling:**
   - Centralize HTTP calls in `core/network/`. Never expose raw HTTP client exceptions to the UI.
   - Explicitly catch and map timeouts, connection errors, and HTTP status codes (`400`, `401` invalid API key, `404` location not found, `500` server error) into typed domain `Failure` objects with user-friendly messages.
   - Never hardcode API keys; read them via `--dart-define` or `.env`.
3. **Defensive Null Data Validation:**
   - AccuWeather payloads frequently omit nested fields. Never use the bang operator (`!`) on API JSON fields.
   - Always use safe casting, null-aware operators (`?.`, `??`), and sensible fallback defaults inside DTO `fromJson` factories so malformed or partial payloads never crash the app.
4. **Dynamic Lists & UI Performance:**
   - Use `ListView.builder` or `ListView.separated` for forecast timelines and location search results.
   - Extract complex UI sections into private `StatelessWidget` classes rather than helper methods (`Widget _build...`).
   - Use `const` constructors wherever possible and match Figma spacing, colors, and typography via `Theme.of(context)`.

## Documentation & Effective Dart Standards
- Strictly adhere to **Effective Dart** naming and style guidelines.
- **Dartdoc (`///`):** Every public class, BLoC, repository method, DTO, and complex helper MUST include concise `///` documentation explaining its purpose, `[parameters]`, and return behavior.
- **Inline comments (`//`):** Only use inline comments to clarify non-obvious business logic or edge-case workarounds.

## Automated Testing Requirements
Every feature implementation MUST include corresponding tests under `test/`:
- **Unit Tests:** Test DTO `fromJson` parsing (including missing/null fields), Repository error mapping (`400`, `401`, `404`, `500`, timeouts), and `WeatherBloc` state transitions using `bloc_test` and `mocktail`.
- **Widget Tests:** Verify loading indicators, rendered weather data, dynamic list scrolling, and error UI feedback states.

## Agent Workflow
1. Inspect existing files before generating new code to maintain consistent naming and structure.
2. When creating a new repository, DTO, or BLoC, proactively generate its corresponding unit test file.
3. Run `dart format . && flutter analyze && flutter test` before concluding any task to ensure zero warnings and passing tests.
