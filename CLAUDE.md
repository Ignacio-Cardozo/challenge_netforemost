# WeatherForemost (AccuWeather Flutter Challenge): AI Context Harness

## Project Overview
A Flutter + BLoC weather app on the AccuWeather API, implemented from the "FrontEnd Flutter Test" Figma file. Users search cities with autocomplete, save them with a description, see each city's current conditions and local time, and open a detail screen with current metrics and a 5-day forecast. Quality bar: strict null safety, typed error handling, Effective Dart, and automated unit + widget tests.

## Commands
- **Install dependencies:** `flutter pub get`
- **Run (API key from `.env`):** `flutter run --dart-define-from-file=.env`
- **Format:** `dart format .`
- **Static analysis:** `flutter analyze`
- **Tests:** `flutter test` (`-r expanded` for per-test output, `--coverage` for `coverage/lcov.info`)
- **Release build check:** `flutter build apk --release --dart-define-from-file=.env`

## API Key & AccuWeather
- Never hardcode the key. It is read at **compile time** with `String.fromEnvironment('ACCUWEATHER_API_KEY')` (`ApiConstants.apiKey`).
- Local setup: copy `.env.example` to `.env` (git-ignored) and run with `--dart-define-from-file=.env`. `.vscode/launch.json` already passes the flag. Changing the key requires a full restart; hot reload keeps the old value.
- Authentication: developer-portal keys go in the **`Authorization: Bearer <key>`** header (`ApiKeyInterceptor`), never as an `apikey` query parameter. A missing key is rejected locally with `UnauthorizedException`, without calling the API.
- Endpoints (`ApiConstants`): `/locations/v1/cities/search?q=`, `/currentconditions/v1/{key}?details=true`, `/forecasts/v1/daily/5day/{key}?metric=true`. Base URL: `https://dataservice.accuweather.com`.
- Android: `INTERNET` is declared in `android/app/src/main/AndroidManifest.xml`. Release builds need it there, because Flutter adds it only to the debug and profile manifests.

## Architecture & Directory Structure
Feature-first Clean Architecture. Dependencies point inward: `presentation → domain ← data`, and everything may use `core`.
```text
lib/
├── core/
│   ├── constants/   # api_constants.dart: base URL, endpoints, key, timeouts, auth header
│   ├── error/       # exceptions.dart (sealed AppException), failures.dart (sealed Failure)
│   ├── network/     # dio_client.dart, api_key_interceptor.dart,
│   │                # dio_exception_mapper.dart, debug_log_interceptor.dart
│   ├── theme/       # app_colors, app_typography, app_spacing, app_icons, app_theme
│   └── utils/       # result.dart (Result/Success/Failed), json_parsing.dart, app_logger.dart
├── features/weather/
│   ├── data/
│   │   ├── datasources/   # weather_remote_datasource.dart (throws AppException)
│   │   ├── models/        # *_model.dart DTOs: extend entities, fromJson + toEntity()
│   │   └── repositories/  # weather_repository_impl.dart (AppException → Failure)
│   ├── domain/
│   │   ├── entities/      # Equatable entities (location, current weather, daily forecast)
│   │   └── repositories/  # weather_repository.dart: returns Future<Result<T>>
│   └── presentation/
│       ├── bloc/          # weather_bloc/event/state, saved_cities_bloc/event/state
│       ├── pages/         # weather_page.dart (home), weather_detail_page.dart
│       ├── utils/         # weather_formatters.dart (nullable values → display text)
│       └── widgets/       # add_city_sheet, saved_city_card, saved_cities_list,
│                          # location_search_list, current_weather_card,
│                          # daily_forecast_list, weather_feedback_views,
│                          # weather_condition_icon, weather_foremost_logo, svg_icon
└── main.dart              # composition root: DioClient → DataSource → Repository,
                           # RepositoryProvider + BlocProvider<SavedCitiesBloc>
assets/  fonts/ (Work Sans, Inter, Roboto + OFL licenses), icons/ (nav, add, cancel), images/ (logo, no_data),
         launcher/ (app icon PNGs; regenerate per flutter_launcher_icons.yaml)
test/    core/, features/weather/{data,presentation}/, fixtures/, helpers/
```

## Core Technical Rules

### 1. State management (BLoC)
- Widgets only dispatch events and render states (`BlocBuilder` / `BlocListener`). No business logic or repository calls in widgets.
- Events and states are `sealed` + `Equatable`; render them with exhaustive `switch` expressions.
- `WeatherBloc`: city search and per-city weather. It is **screen-scoped**: `AddCitySheet.show` and `WeatherDetailPage.route` each create one from the `WeatherRepository` provided by `RepositoryProvider`.
  - Every search or weather request gets an id; responses from outdated requests are dropped.
  - Current conditions and forecast are loaded in parallel with a record `.wait`.
- `SavedCitiesBloc`: app-wide list of saved cities (in memory), each with its own `isLoading` / `failure`.
- **Pull-to-refresh pattern:** BLoC skips emitting a state equal to the current one. Refresh therefore first emits the same data flagged `isRefreshing: true` (`WeatherLoaded`, `SavedCitiesState`). The UI awaits `bloc.stream.firstWhere(... !isRefreshing)`, so the `RefreshIndicator` always completes. Keep this pattern for any new refresh flow.

### 2. API consumption & error handling
- All HTTP goes through `DioClient.get` in `core/network/`. It only throws `AppException` subtypes; no `DioException` may leak past it.
- `DioExceptionMapper` is the single place that interprets Dio errors: timeouts, connectivity, certificates, and `400` / `401` / `403` / `404` / `5xx`, plus the `Message` field of AccuWeather error bodies.
- Repositories never throw. `WeatherRepositoryImpl._guard` maps each `AppException` to a `Failure` with a user-facing message:
  - `400` → `BadRequestFailure`
  - `401` / `403` → `InvalidApiKeyFailure`
  - `404` → `LocationNotFoundFailure`
  - `5xx` → `ServerFailure`
  - timeouts → `TimeoutFailure`, no connectivity → `NetworkFailure`, malformed payloads → `ParsingFailure`, anything else → `UnexpectedFailure`
  - It returns `Failed(failure)` and logs the technical details first.
- UI feedback: `WeatherErrorView.iconFor` / `titleFor` + `failure.message` + **Retry**. The Add City sheet shows the same data in its inline `_InlineError`.
- Logging: use `AppLogger` (debug-only by default), never `print`. `DebugLogInterceptor` must keep redacting `apikey=` values: AccuWeather echoes the full request URL in the `Reference` field of error bodies. Never log the `Authorization` header.

### 3. Defensive null data validation
- Never use `!` on API JSON. Parse with `JsonParsing` helpers (`asMap`, `asMapList`, `asString`, `asInt`, `asDouble`, `asBool`, `asLocalDateTime`), plus type checks, `?.` and `??`.
- Missing measurements stay `null` in entities and render as `--` through `WeatherFormatters`, never as `0`. Text fields fall back to `''` and icon numbers to `0`.
- Locations without a `Key` are discarded. Dates keep the location's wall-clock time (`asLocalDateTime` strips the UTC offset), so daily forecasts never shift a day.

### 4. UI, design system & lists
- Lists that grow with data are lazy: `ListView.builder` / `ListView.separated` (`LocationSearchList`, `SavedCitiesList`, `DailyForecastList`).
- Extract UI into private or public `StatelessWidget` classes, never `Widget _buildX()` helpers. Use `const` wherever possible.
- **Design tokens only.** Use `AppColors`, `AppTypography` (via `Theme.of(context).textTheme`), `AppSpacing` and `AppTheme`. No raw hex values or magic numbers in widgets. Values come from the Figma file (360 × 800 dp frames).
  - Fonts: Work Sans app-wide, Inter for the empty-state message, Roboto only for the "Add City" label.
  - Primary blue: `#0086FF`.
- **Icons:** Figma uses Material Symbols, not Flutter's Material Icons. Use the SVG assets through `AppIcons` + `SvgIcon`, which reads color and size from `IconTheme`. Logo and illustrations are SVGs in `assets/images/`.
- **Floating labels:** `InputDecorator` paints them at 75% of their style. Use `AppTheme.floatingLabelStyle`, which compensates, instead of setting a 12 px label style directly.
- Responsive: cap content and sheets at `AppSpacing.maxContentWidth` (600 dp). Let text wrap instead of truncating it. Size fixed-height areas with `MediaQuery.textScalerOf`. Verify layouts at 320 / 360 / 1024 dp and text scales of 1.0–2.0.
- Bottom navigation: Home is the active tab; Cities and Profile are disabled because they have no design yet.

## Documentation & Effective Dart
- Follow Effective Dart naming and style. `analysis_options.yaml` enforces:
  - strict casts, inference and raw types;
  - `public_member_api_docs`, `always_use_package_imports`, `directives_ordering`;
  - `prefer_const_*`, `require_trailing_commas`, `avoid_print` and more.
- Every public class, constructor, method and property gets a concise `///` doc. Use `//` only for non-obvious logic or workarounds.

## Automated Testing
Every change ships with tests under `test/`, mirroring the `lib/` path.
- **Unit:**
  - DTOs against JSON fixtures (`test/fixtures/` + `fixture_reader.dart`), including missing, `null` and wrongly typed fields.
  - Data source and repository with `mocktail`, covering every failure mapping.
  - BLoCs with `bloc_test`.
  - `DioClient` through a fake `HttpClientAdapter` (no network).
- **Widget:** use the helpers in `test/helpers/`:
  - `pumpApp()` (themed app on a 360 × 800 screen with optional providers) and `pumpSvgs()` (lets `flutter_svg` finish decoding).
  - `MockWeatherBloc` / `MockSavedCitiesBloc` scripted with `whenListen` (drive state changes through a `StreamController`), plus `MockWeatherRepository`.
  - `WeatherTestData` for shared entities.
- **Pitfalls:**
  - `pumpAndSettle` never settles while a `CircularProgressIndicator` is spinning; use `pump(duration)` instead.
  - Advance past debounce timers (400 ms in `AddCitySheet`) so no timer is left pending.
  - Verify specific events with `verify` / `verifyNever(() => bloc.add(any()))`, not `verifyNoMoreInteractions`, because `BlocBuilder` also reads `state` and `stream`.
- Current baseline: 209 tests, about 95% line coverage of `lib/`. Do not regress it.

## Agent Workflow
1. Inspect existing files and follow their naming, structure and patterns before writing new code.
2. Create or update the matching test file with every new or changed DTO, repository, BLoC or widget.
3. Before finishing, run `dart format . && flutter analyze && flutter test`: zero analyzer issues, all tests green.
4. For visual changes, compare against the Figma values instead of estimating sizes from screenshots.
5. Git: work on one branch per roadmap step (`feat/`, `fix/`, `test/`, `docs/`, `chore/`) with Conventional Commit messages. Do not commit or push; the developer manages commits and pull requests.
