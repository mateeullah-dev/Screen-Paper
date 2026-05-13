# flutter_application_1 — Architecture Guide

## Stack

| Concern | Package |
|---|---|
| State management | `flutter_riverpod` + `riverpod_annotation` (code-gen) |
| Navigation | `go_router` |
| Network | `dio` |
| Local storage | `shared_preferences` |
| Immutable data classes | `freezed` + `freezed_annotation` |
| JSON serialization | `json_serializable` + `json_annotation` |
| Code generation | `build_runner` + `riverpod_generator` + `freezed` |
| Testing mocks | `mocktail` |

Run code generation after any `@riverpod`, `@freezed`, or `@JsonSerializable` change:
```
dart run build_runner build --delete-conflicting-outputs
```
Watch mode during development:
```
dart run build_runner watch --delete-conflicting-outputs
```

---

## Folder Structure

```
lib/
├── main.dart                  ← ProviderScope + SharedPreferences override at startup
├── app.dart                   ← MaterialApp.router, theme, router wiring
├── core/
│   ├── constants/
│   │   ├── app_constants.dart ← AppConstants (baseUrl, appName)
│   │   └── storage_keys.dart  ← SharedPreferences key strings
│   ├── errors/
│   │   ├── app_exception.dart ← data-layer exceptions (never cross domain boundary)
│   │   └── failure.dart       ← domain-layer sealed Failure (freezed, used in Result)
│   ├── network/
│   │   ├── api_client.dart    ← @Riverpod(keepAlive) Dio provider
│   │   └── api_interceptors.dart ← auth headers, error normalization
│   ├── storage/
│   │   └── local_storage.dart ← @Riverpod(keepAlive) SharedPreferences wrapper
│   ├── theme/
│   │   ├── app_colors.dart
│   │   └── app_theme.dart     ← AppTheme.light() / .dark()
│   ├── utils/
│   │   └── result.dart        ← sealed Result<T>: Success<T> | Err<T>
│   └── widgets/
│       ├── app_loading.dart
│       └── error_view.dart
├── features/
│   └── <feature>/             ← one folder per feature (e.g. home, auth, profile)
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── <feature>_remote_datasource.dart
│       │   │   └── <feature>_local_datasource.dart
│       │   ├── models/
│       │   │   └── <feature>_model.dart  ← @freezed + @JsonSerializable + toEntity()
│       │   └── repositories/
│       │       └── <feature>_repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   └── <feature>_entity.dart ← @freezed, pure Dart, no JSON
│       │   ├── repositories/
│       │   │   └── <feature>_repository.dart ← abstract interface
│       │   └── usecases/
│       │       └── <verb>_<noun>_usecase.dart
│       └── presentation/
│           ├── providers/
│           │   └── <feature>_provider.dart ← @riverpod AsyncNotifier
│           ├── screens/
│           │   └── <feature>_screen.dart
│           └── widgets/
│               └── <feature>_card.dart
└── router/
    └── app_router.dart        ← @Riverpod(keepAlive) GoRouter, AppRoutes constants
```

Test structure mirrors `lib/` exactly, with `_test.dart` suffix.

---

## Dependency Rules

```
data/ ──→ domain/ ←── presentation/
```

- **Domain** (`domain/`): pure Dart only — no Flutter, no Dio, no SharedPreferences
- **Data** (`data/`): implements domain contracts; owns JSON, Dio, storage details
- **Presentation** (`presentation/`): calls use cases, reads domain entities; never imports from `data/`
- **Core** (`core/`): shared across features; never imports from `features/`

---

## Error Handling Pattern

```
AppException  (data layer internal)
     │  caught in repository, converted to ↓
Failure       (domain/presentation safe, sealed freezed class)
     │  carried in ↓
Result<T>     (Success<T> | Err<T>)
     │  returned to ↓
AsyncNotifier (throws Exception with message for .when(error:))
```

Never let `AppException` or `DioException` cross into the presentation layer.

---

## Naming Conventions

| Artifact | Convention | Example |
|---|---|---|
| Files | `snake_case.dart` | `home_repository_impl.dart` |
| Screens | `*Screen` / `*_screen.dart` | `HomeScreen` |
| Use cases | `Verb + Noun + UseCase` | `GetHomeDataUseCase` |
| Entities | `*Entity` | `HomeEntity` |
| Models (data) | `*Model` | `HomeModel` |
| Repository abstract | `*Repository` | `HomeRepository` |
| Repository impl | `*RepositoryImpl` | `HomeRepositoryImpl` |
| Notifiers | `*Notifier` | `HomeNotifier` |
| Providers (generated) | `*Provider` | `homeNotifierProvider` |
| Constant classes | `abstract final class` | `AppConstants`, `StorageKeys`, `AppRoutes` |

---

## Adding a New Feature

1. Create `lib/features/<name>/domain/` — entity, repository interface, use cases
2. Create `lib/features/<name>/data/` — model (`@freezed` + `@JsonSerializable`), datasources, repository impl
3. Create `lib/features/<name>/presentation/` — `@riverpod` AsyncNotifier, screen, widgets
4. Add a route in [lib/router/app_router.dart](lib/router/app_router.dart) under `AppRoutes`
5. Run `dart run build_runner build --delete-conflicting-outputs`
6. Run `flutter analyze` — expect zero issues

---

## SharedPreferences Initialization

`sharedPreferencesProvider` **must** be overridden in `main.dart` before the app starts:

```dart
final prefs = await SharedPreferences.getInstance();
runApp(ProviderScope(
  overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  child: const AppRoot(),
));
```

Do not call `SharedPreferences.getInstance()` anywhere else.

---

## Auth Screen UI Conventions

All auth screens share a consistent visual style — follow this when adding new auth screens:

- **Background**: `Image.asset('assets/images/Login_BG.png', fit: BoxFit.cover)` inside a `Stack(fit: StackFit.expand)`
- **Glass card**: `color: Colors.black.withValues(alpha: 0.35)`, `borderRadius: 24`, `border: white @ 0.08 alpha`, `boxShadow: black @ 0.3`
- **Text fields** (`_GlassTextField`): white container @ 0.1 alpha, `borderRadius: 14`, white text/icons, `InputBorder.none`
- **Primary button**: `LinearGradient([Color(0xFF7B5EA7), Color(0xFF9B59B6)])`, `borderRadius: 14`, purple shadow @ 0.4 alpha, `label + Icons.arrow_forward`
- **Outline buttons**: `OutlinedButton` with white bg @ 0.08 alpha, white border @ 0.3 alpha
- **Back navigation**: `Icons.arrow_back_ios_new` white icon — no `AppBar` on auth screens
- **Text colors**: titles `Colors.white`, subtitles `white @ 0.75`, footer text `white @ 0.7`, disabled/hint `white @ 0.4–0.5`
- **Error text**: `Color(0xFFFF8A80)`
- **Use `.withValues(alpha:)` not `.withOpacity()`** (deprecated in current Flutter SDK)

---

## Key Files

| File | Purpose |
|---|---|
| [lib/main.dart](lib/main.dart) | Entry point, ProviderScope, prefs override |
| [lib/app.dart](lib/app.dart) | Root widget, MaterialApp.router |
| [lib/core/utils/result.dart](lib/core/utils/result.dart) | Result type used by all repositories |
| [lib/core/errors/failure.dart](lib/core/errors/failure.dart) | Sealed Failure variants |
| [lib/core/errors/app_exception.dart](lib/core/errors/app_exception.dart) | Data-layer exceptions |
| [lib/core/network/api_client.dart](lib/core/network/api_client.dart) | Dio provider |
| [lib/core/storage/local_storage.dart](lib/core/storage/local_storage.dart) | Storage wrapper + prefs provider |
| [lib/router/app_router.dart](lib/router/app_router.dart) | GoRouter provider + route constants |
| [lib/features/home/](lib/features/home/) | Reference vertical slice — copy to add features |
