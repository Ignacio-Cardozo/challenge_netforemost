# WeatherForemost — AccuWeather Flutter Challenge

![Tests](https://img.shields.io/badge/tests-209%20passing-brightgreen) ![Coverage](https://img.shields.io/badge/coverage-94.8%25-brightgreen)

A Flutter weather app built with **BLoC** on top of the **AccuWeather API**, implemented from the provided Figma design. Users search cities with autocomplete, save them with a personal description, see each city's current conditions and local time at a glance, and open a detail screen with current metrics and a 5-day forecast.

## Key features & technical highlights

### Architecture
- **Feature-first Clean Architecture**: shared infrastructure in `lib/core/` and the feature in `lib/features/weather/`, split into `data`, `domain` and `presentation`.
- **Domain** holds pure `Equatable` entities and the `WeatherRepository` contract. Repositories return a sealed `Result<T>` (`Success` / `Failed`) instead of throwing.
- **BLoC state management** (`flutter_bloc`), with sealed events and states so the UI can switch over them exhaustively:
  - `WeatherBloc`: location search, plus current conditions and forecast for one city. Both requests run in parallel, outdated responses are discarded, and pull-to-refresh is supported.
  - `SavedCitiesBloc`: the user's saved cities (kept in memory for the session), each with its own loading/error state.
- Widgets only dispatch events and render states. Dependencies are wired in `lib/main.dart` (`RepositoryProvider` + `BlocProvider`).

### Dynamic lists
Everything that grows with data is built lazily:
- Location autocomplete: `LocationSearchList` → `ListView.builder`.
- Saved cities: `SavedCitiesList` → `ListView.separated`.
- 5-day forecast: `DailyForecastList` → horizontal `ListView.separated`.

### Resilient API & error handling
- `DioClient` (`lib/core/network/`) centralizes base URL, timeouts and JSON handling. `ApiKeyInterceptor` adds the key as `Authorization: Bearer <key>`, as required by AccuWeather developer-portal keys. If no key is configured, the request is rejected locally.
- `DioExceptionMapper` turns every `DioException` into a typed `AppException`. `WeatherRepositoryImpl` then maps it to a domain `Failure` with a user-friendly message:

  | Cause | Failure |
  |---|---|
  | `400` | `BadRequestFailure` |
  | `401` / `403` | `InvalidApiKeyFailure` |
  | `404` | `LocationNotFoundFailure` |
  | `5xx` (incl. `503` quota) | `ServerFailure` |
  | Timeouts | `TimeoutFailure` |
  | No connectivity | `NetworkFailure` |
  | Malformed payload | `ParsingFailure` |
  | Anything else | `UnexpectedFailure` |

- The UI shows a tailored icon, title and message for each failure, with **Retry** actions (`WeatherErrorView` and the inline search error in the Add City sheet).
- **Debug-only logging**: `DebugLogInterceptor` and `AppLogger` log requests, responses and the technical details hidden by each `Failure`. The API key is redacted, including the copy AccuWeather echoes in error bodies. Release builds log nothing.

### Defensive null safety
- DTOs (`LocationModel`, `CurrentWeatherModel`, `DailyForecastModel`) parse with `JsonParsing` helpers. They use type checks, `?.` and `??`, never `!` on JSON values, and fall back safely.
- Missing measurements stay `null` and render as `--` instead of misleading zeros. Locations without a key are discarded.
- Dates keep the location's wall-clock time, so forecasts never shift a day across time zones.

### Figma design & UX decisions
- Tokens are read from the Figma file (`lib/core/theme/`): colors (`AppColors`), typography (`AppTypography`, using bundled **Work Sans**, **Inter** and **Roboto**, licensed under OFL), spacing and sizes (`AppSpacing`), and `AppTheme`.
- The logo, the empty-state illustration and the Material Symbols icons were exported from the design as SVGs (`assets/images/`, `assets/icons/`) and rendered with `flutter_svg`.
- **Autocomplete disambiguation**: the Figma menu shows only the city name. Each suggestion appends its region and country in smaller grey text (e.g. *Miami Florida, United States*) to tell homonymous cities apart, while keeping the design's 48 dp rows, padding and menu styling.
- **Responsive**: content and sheets are capped at 600 dp on tablets and web. Texts wrap instead of being truncated, and layouts were checked at 320–1024 dp with text scaled from 100% to 200%.
- **Beyond the Figma frames**: tapping a city opens a detail screen with current metrics and the 5-day forecast. The Home tab is active; the Cities and Profile tabs have no design yet, so they are disabled.

### AI context harness
- [`CLAUDE.md`](CLAUDE.md) documents the architecture, coding rules, testing requirements and workflow for AI coding assistants.
- [`analysis_options.yaml`](analysis_options.yaml) enables strict casts, inference and raw types, plus lints such as `public_member_api_docs`, `always_use_package_imports`, `prefer_const_constructors` and `require_trailing_commas`. Every public API is documented with `///`.

## Project structure

```text
lib/
├── core/
│   ├── constants/      # api_constants.dart (base URL, endpoints, key, timeouts)
│   ├── error/          # exceptions.dart, failures.dart
│   ├── network/        # dio_client.dart, api_key_interceptor.dart,
│   │                   # dio_exception_mapper.dart, debug_log_interceptor.dart
│   ├── theme/          # app_colors, app_typography, app_spacing, app_icons, app_theme
│   └── utils/          # result.dart, json_parsing.dart, app_logger.dart
├── features/weather/
│   ├── data/
│   │   ├── datasources/    # weather_remote_datasource.dart
│   │   ├── models/         # location_model, current_weather_model, daily_forecast_model
│   │   └── repositories/   # weather_repository_impl.dart
│   ├── domain/
│   │   ├── entities/       # location, current_weather, daily_forecast entities
│   │   └── repositories/   # weather_repository.dart (contract)
│   └── presentation/
│       ├── bloc/           # weather_bloc/event/state, saved_cities_bloc/event/state
│       ├── pages/          # weather_page.dart, weather_detail_page.dart
│       ├── utils/          # weather_formatters.dart
│       └── widgets/        # add_city_sheet, saved_city_card, saved_cities_list,
│                           # location_search_list, current_weather_card,
│                           # daily_forecast_list, weather_feedback_views, ...
└── main.dart               # dependency wiring and app root

test/
├── core/                   # error types, Dio client/mapper/interceptors, logger
├── features/weather/
│   ├── data/               # datasources, models (DTO parsing), repositories
│   └── presentation/       # bloc/, pages/, widgets/
├── fixtures/               # AccuWeather JSON payloads + fixture_reader.dart
└── helpers/                # mocks, pump_app, weather_test_data, recording_log_sink

assets/                     # fonts/ (+ OFL licenses), icons/, images/, launcher/ (app icon sources)
```

## Getting started

### Prerequisites
- **Flutter SDK** with **Dart ≥ 3.13.5** (`environment.sdk: ^3.13.5`). Developed with Flutter 3.47.6 stable.
- An **AccuWeather API key** from the [AccuWeather Developer Portal](https://developer.accuweather.com) (*Subscriptions & Keys*). New portal keys are sent as a Bearer token, which the app already does.

### Setup
```bash
flutter pub get
```

### Configure the API key
The key is never hardcoded. It is read at compile time with `String.fromEnvironment('ACCUWEATHER_API_KEY')`.

**Option A: `.env` file (recommended)**
```bash
cp .env.example .env        # then set ACCUWEATHER_API_KEY=your_api_key_here
flutter run --dart-define-from-file=.env
```
`.env` is git-ignored. The committed [`.vscode/launch.json`](.vscode/launch.json) already passes `--dart-define-from-file=.env`, so the VS Code **Run** button works out of the box.

**Option B: inline define**
```bash
flutter run --dart-define=ACCUWEATHER_API_KEY=your_api_key_here
```

If the key is missing, the app still builds. Searches fail locally with the *Invalid API key* error screen, without calling the API, and the debug console explains how to set the key.

## Running automated tests

```bash
flutter test                 # full suite (209 tests)
flutter test -r expanded     # one line per test
flutter test --coverage      # writes coverage/lcov.info
```

What is covered:
- **DTO parsing**: complete AccuWeather fixtures plus missing keys, `null` nested objects, wrong types, empty lists and UTC-offset edge cases.
- **Data source**: endpoints and query parameters, response-shape validation, exception propagation.
- **Repository**: entity mapping, blank-query short-circuit, `Failure` mapping for `400`, `401`/`403`, `404`, `5xx`, timeouts, network, parsing and unexpected errors, and error logging.
- **BLoCs** (`bloc_test` + `mocktail`): search success/empty/failure, stale-response handling, parallel weather loading, refresh, saved cities.
- **Core networking & errors**: `DioExceptionMapper` (every `DioExceptionType`, HTTP `400`/`401`/`403`/`404`/`5xx`, AccuWeather error bodies), `DioClient` end to end through a fake HTTP adapter (Bearer auth, base URL, timeouts, typed failures, malformed JSON, missing key), `AppException`/`Failure` contracts, API key header injection, key redaction in logs and logger behavior.
- **Widget tests** (mocked BLoCs, no network): `WeatherPage` (empty state, saved cities, navigation, locked tabs, pull-to-refresh), `AddCitySheet` (debounced search, autocomplete, Save button state, inline `401`/`404`/network errors with retry) and `WeatherDetailPage` (loading, data, lazy forecast list, pull-to-refresh, `400`/`401`/`404`/`500`/network/timeout errors).

### Coverage report

Generated with `flutter test --coverage` (line coverage of `lib/`, 209 tests): **928 / 979 lines, 94.8%**.

| Folder | Lines hit / found | Coverage |
|---|---:|---:|
| `core/constants` | 4 / 5 | 80.0% |
| `core/error` | 28 / 28 | 100% |
| `core/network` | 82 / 86 | 95.3% |
| `core/theme` | 12 / 12 | 100% |
| `core/utils` | 43 / 45 | 95.6% |
| `features/weather/data/datasources` | 25 / 25 | 100% |
| `features/weather/data/models` | 68 / 68 | 100% |
| `features/weather/data/repositories` | 33 / 33 | 100% |
| `features/weather/domain/entities` | 30 / 30 | 100% |
| `features/weather/presentation/bloc` | 136 / 140 | 97.1% |
| `features/weather/presentation/pages` | 76 / 77 | 98.7% |
| `features/weather/presentation/utils` | 17 / 17 | 100% |
| `features/weather/presentation/widgets` | 374 / 413 | 90.6% |
| **Total** | **928 / 979** | **94.8%** |

Known gaps:
- `WeatherConditionIcon` is only rendered with the conditions in the widget-test data (sunny), not all 44 AccuWeather icon codes.

To browse the report line by line, open `coverage/lcov.info` with an LCOV viewer (e.g. the *Coverage Gutters* extension for VS Code), or render it as HTML with `genhtml coverage/lcov.info -o coverage/html` (from the `lcov` package on macOS/Linux). The `coverage/` folder is git-ignored.

## Quality checks

```bash
dart format .
flutter analyze
flutter test
```
