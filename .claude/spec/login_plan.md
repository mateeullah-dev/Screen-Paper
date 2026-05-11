# Auth Feature — Functional & Technical Specification

**Project:** flutter_application_1  
**Date:** 2026-05-11  
**Status:** Draft

---

## Context

The app currently has no authentication — every user lands directly on the wallpaper screen. This spec covers adding a full auth layer with an optional guest mode so users are never forced to sign in.

**Auth modes supported:**
- Email + password login (Firebase Auth)
- Google OAuth login (Firebase Auth + google_sign_in)
- Email + password signup with email verification via OTP (Firebase custom flow)
- **Guest mode** — full app access with no account required
- Firebase ID token stored in SharedPreferences for API calls; Firebase manages user session internally

**Auth backend: Firebase Authentication**
- Firebase manages user storage, password hashing, token issuance, and Google OAuth credential linking
- The app's own backend (`AppConstants.baseUrl`) receives the Firebase ID token in the `Authorization: Bearer` header on protected API calls
- No custom `/auth/login` or `/auth/signup` endpoints needed — Firebase SDK handles these directly

The existing codebase already has placeholder hooks:
- `StorageKeys.authToken` at `lib/core/constants/storage_keys.dart`
- `AppInterceptor` TODO for `Authorization: Bearer` at `lib/core/network/api_interceptors.dart`
- `UnauthorizedFailure` and `UnauthorizedException` in `lib/core/errors/`

---

## User Flows

### Flow 1 — Login with Email + Password
1. App launch → `FirebaseAuth.instance.currentUser` checked; if null and no guest flag → redirect to `/auth/login`
2. User fills email + password → taps "Log In"
3. `FirebaseAuth.signInWithEmailAndPassword(email, password)`
4. Success → get Firebase ID token → store in `StorageKeys.authToken` → navigate to `/`
5. `FirebaseAuthException` with `wrong-password` / `user-not-found` → show `"Invalid email or password."` inline

### Flow 2 — Login with Google
1. On `/auth/login` → tap "Continue with Google"
2. `google_sign_in` triggers OS account picker → receive `GoogleSignInAuthentication`
3. Create `GoogleAuthCredential` → `FirebaseAuth.signInWithCredential(credential)`
4. Success → get Firebase ID token → store token → navigate to `/`
5. Failure → show error snackbar

### Flow 3 — Sign Up + Email Verification Link
1. On `/auth/login` → tap "I don't have an account, Create account"
2. Navigate to `/auth/signup`
3. Fill name, email, password, confirm password → tap "Create Account"
4. `FirebaseAuth.createUserWithEmailAndPassword(email, password)`
5. On success → `user.updateDisplayName(name)` → `user.sendEmailVerification()`
6. Navigate to `/auth/verify-email?email=...`
7. User opens their email → taps the verification link → Firebase marks `emailVerified = true`
8. On the verify screen, user taps "I've verified my email" → app calls `user.reload()` → checks `user.emailVerified`
   - Verified → get ID token → store → navigate to `/`
   - Not yet verified → show `"Email not verified yet. Please check your inbox."` inline
9. "Resend email" → `user.sendEmailVerification()` → 60 s cooldown timer

### Flow 4 — Forgot Password
1. On `/auth/login` → tap "Forgot password?" link
2. Navigate to `/auth/forgot-password`
3. User enters their email → taps "Send Reset Link"
4. `FirebaseAuth.sendPasswordResetEmail(email)`
5. Success → show `"A password reset link has been sent to {email}."` and navigate back to `/auth/login`
6. `user-not-found` → still show the success message (do not reveal whether email exists)
7. `too-many-requests` → show `"Too many attempts. Please wait before trying again."`

### Flow 5 — Guest Mode
1. On `/auth/login` → tap "Continue as Guest"
2. Store `StorageKeys.isGuest = true` in SharedPreferences (no Firebase call)
3. Navigate to `/` — **full app is accessible; no features are restricted for guests**

### Flow 6 — Logout / Exit Guest Mode
1. User taps "Log Out" or "Exit Guest Mode"
2. `FirebaseAuth.signOut()` (no-op for guests)
3. Clear `authToken`, `authUser`, and `isGuest` from SharedPreferences
4. Navigate to `/auth/login`

---

## Screens & UI

### LoginScreen `/auth/login`
- App logo / name centred
- Email `TextFormField`
- Password `TextFormField` (obscured, show/hide toggle)
- `ElevatedButton` — "Log In" (full-width)
- `OutlinedButton` with Google logo — "Continue with Google" (full-width)
- `TextButton` — "Continue as Guest" (full-width, subdued style) — grants full app access
- `TextButton` — "Forgot password?" (below password field, right-aligned)
- `TextButton` — "I don't have an account, Create account" (bottom)
- `AppLoading` overlay while loading; form non-interactive during load

Validation:
| Field | Rule |
|---|---|
| Email | Required; `RegExp(r'^[^@]+@[^@]+\.[^@]+')` |
| Password | Required; min 6 chars |

### SignUpScreen `/auth/signup`
- `AppBar` with back button
- Full Name, Email, Password, Confirm Password fields
- `ElevatedButton` — "Create Account" (full-width)

Validation:
| Field | Rule |
|---|---|
| Full Name | Required; 2–100 chars |
| Email | Required; valid email regex |
| Password | Required; min 8 chars; ≥1 uppercase, ≥1 digit |
| Confirm Password | Must match Password |

Error states: inline field `errorText`; `SnackBar` for `email-already-in-use` and other `FirebaseAuthException` codes.

### ForgotPasswordScreen `/auth/forgot-password`
- `AppBar` with back button
- Explanatory text: `"Enter your email and we'll send you a link to reset your password."`
- Email `TextFormField`
- `ElevatedButton` — "Send Reset Link" (full-width)
- `AppLoading` overlay while loading

Validation:
| Field | Rule |
|---|---|
| Email | Required; valid email regex |

Success state: button disabled after send; inline text `"Reset link sent. Check your inbox."` shown.  
Error state: `SnackBar` for `too-many-requests`; all other errors (including `user-not-found`) silently show success to avoid email enumeration.

### EmailVerificationScreen `/auth/verify-email?email=`
- Explanatory text: `"A verification link has been sent to {email}. Open it to confirm your account."`
- `ElevatedButton` — "I've verified my email" (full-width) — calls `user.reload()` then checks `emailVerified`
- `TextButton` — "Resend email" (disabled with `"Resend in 58s"` countdown for 60 s after each send)
- Inline message shown if user taps verify but `emailVerified` is still false

No text input needed — verification is a link click in the email client.

### Shared Auth Widgets (`lib/features/auth/presentation/widgets/`)
| Widget | Description |
|---|---|
| `AuthTextField` | Wrapper over `TextFormField` — consistent padding, border, optional suffix icon |
| `AuthPrimaryButton` | Full-width `ElevatedButton` with inline loading spinner |
| `SocialSignInButton` | `OutlinedButton` with `Image.asset` logo + label |

---

## Firebase SDK Usage (replaces custom API endpoints)

All auth operations call the Firebase SDK directly — no custom REST endpoints for login/signup/verify.

| Operation | Firebase SDK call |
|---|---|
| Email + password login | `FirebaseAuth.instance.signInWithEmailAndPassword(email: , password: )` |
| Google login | `FirebaseAuth.instance.signInWithCredential(GoogleAuthProvider.credential(...))` |
| Sign up | `FirebaseAuth.instance.createUserWithEmailAndPassword(email: , password: )` |
| Send verification email | `FirebaseAuth.instance.currentUser!.sendEmailVerification()` |
| Check email verified | `await FirebaseAuth.instance.currentUser!.reload()` then `currentUser!.emailVerified` |
| Resend verification email | `FirebaseAuth.instance.currentUser!.sendEmailVerification()` |
| Get ID token | `FirebaseAuth.instance.currentUser!.getIdToken()` |
| Send password reset email | `FirebaseAuth.instance.sendPasswordResetEmail(email: )` |
| Logout | `FirebaseAuth.instance.signOut()` |
| Update display name | `FirebaseAuth.instance.currentUser!.updateDisplayName(name)` |

The **Firebase ID token** (not a custom JWT) is what gets stored in `StorageKeys.authToken` and injected into Dio requests. It auto-refreshes via the Firebase SDK; the stored copy is refreshed on app start by calling `getIdToken(forceRefresh: false)`.

---

## Data Models

### Domain Entity — `UserEntity`
**File:** `lib/features/auth/domain/entities/user_entity.dart`
```dart
@freezed
class UserEntity with _$UserEntity {
  const factory UserEntity({
    required String id,       // Firebase UID
    required String name,
    required String email,
    required bool emailVerified,
    String? avatarUrl,
  }) = _UserEntity;
}
```

### Firebase User → `UserEntity` mapping
No `AuthUserModel` from JSON needed for login/signup — Firebase returns a `User` object directly.

Add a mapper extension:
```dart
// lib/features/auth/data/models/firebase_user_mapper.dart
extension FirebaseUserMapper on firebase_auth.User {
  UserEntity toEntity() => UserEntity(
    id: uid,
    name: displayName ?? '',
    email: email ?? '',
    emailVerified: emailVerified,
    avatarUrl: photoURL,
  );
}
```

For local persistence (cold-start restore), `UserEntity` is still JSON-encoded and stored in `StorageKeys.authUser` using a lightweight `AuthUserModel`:

**`AuthUserModel`** — `@freezed + @JsonSerializable`  
Fields: `id`, `name`, `email`, `emailVerified`, `avatarUrl`  
Has `toEntity()` extension — same field mapping as above

### Request Params (`lib/features/auth/domain/entities/auth_params.dart`)
Plain Dart value objects:
- `LoginParams(email, password)`
- `SignUpParams(name, email, password)`
- `ForgotPasswordParams(email)`
- `GoogleLoginParams` — no fields needed; datasource calls `google_sign_in` internally

---

## Use Cases

All in `lib/features/auth/domain/usecases/`. Pattern: `const` constructor + repository ref + `call()` → `Future<Result<T>>`.

| Use Case | Input | Output |
|---|---|---|
| `LoginWithEmailUseCase` | `LoginParams` | `Future<Result<UserEntity>>` |
| `LoginWithGoogleUseCase` | — | `Future<Result<UserEntity>>` |
| `SignUpUseCase` | `SignUpParams` | `Future<Result<String>>` (echo email for routing) |
| `SendPasswordResetUseCase` | `ForgotPasswordParams(email)` | `Future<Result<void>>` |
| `CheckEmailVerifiedUseCase` | — | `Future<Result<UserEntity>>` (reload + check) |
| `ResendVerificationEmailUseCase` | — | `Future<Result<void>>` |
| `ContinueAsGuestUseCase` | — | `Future<Result<void>>` |
| `LogoutUseCase` | — | `Future<Result<void>>` |
| `GetCurrentUserUseCase` | — | `Result<UserEntity?>` (synchronous) |

---

## Providers / State

### `AuthNotifier`
**File:** `lib/features/auth/presentation/providers/auth_provider.dart`  
`@Riverpod(keepAlive: true)` — state type `AsyncValue<AuthState>`

```dart
sealed class AuthState {
  const AuthState();
}
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final UserEntity user;
}
class AuthGuest extends AuthState {
  const AuthGuest();
}
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}
```

`build()` — checks in order:
1. `FirebaseAuth.instance.currentUser` non-null → refresh ID token → store → `AuthAuthenticated(user.toEntity())`
2. `StorageKeys.isGuest == true` → `AuthGuest()`
3. Otherwise → `AuthUnauthenticated()`

Methods: `loginWithEmail`, `loginWithGoogle`, `signUp` (→ `AuthUnauthenticated`; not yet verified), `checkEmailVerified` (→ `AuthAuthenticated` if verified), `continueAsGuest` (→ `AuthGuest`), `resendVerificationEmail`, `logout` (→ `AuthUnauthenticated`).

### `ResendTimerNotifier`
**File:** `lib/features/auth/presentation/providers/resend_timer_provider.dart`  
`@riverpod` — state type `int` (seconds remaining; 0 = button enabled)

Methods: `start()` counts down from 60 via `Timer.periodic`; `reset()` sets to 0. Used on the `EmailVerificationScreen` to throttle resend taps.

---

## Navigation & Routing

### New routes (add to `AppRoutes` in `lib/router/app_router.dart`)
```dart
static const login     = '/auth/login';
static const signUp    = '/auth/signup';
static const forgotPassword = '/auth/forgot-password';
static const verifyEmail    = '/auth/verify-email';  // query param: ?email=
```

### Auth guard — `redirect` callback
`appRouter` provider must `ref.watch(authNotifierProvider)`.

```
if (authState is AsyncLoading)                          → null
if (authState is AuthUnauthenticated && !isOnAuthRoute) → AppRoutes.login
if (authState is AuthAuthenticated && isOnAuthRoute)    → AppRoutes.wallpapers ('/')
if (authState is AuthGuest && isOnAuthRoute)            → AppRoutes.wallpapers ('/')
else                                                    → null
```

**Guests bypass the redirect entirely** — `AuthGuest` allows full, unrestricted access to all routes.

### OTP route parameter
```dart
context.push('${AppRoutes.verifyEmail}?email=${Uri.encodeComponent(email)}');
final email = state.uri.queryParameters['email'] ?? '';
```

---

## Storage

Add to `lib/core/constants/storage_keys.dart`:
```dart
static const String authUser = 'auth_user';  // JSON-encoded AuthUserModel (cold-start cache)
static const String isGuest  = 'is_guest';   // bool flag
```

**Write after successful login / OTP verify:**
```dart
final idToken = await FirebaseAuth.instance.currentUser!.getIdToken();
localStorage.setString(StorageKeys.authToken, idToken!);
localStorage.setString(StorageKeys.authUser, jsonEncode(userModel.toJson()));
localStorage.remove(StorageKeys.isGuest);
```

**Write on guest mode entry:**
```dart
localStorage.setBool(StorageKeys.isGuest, true);
```

**Clear on logout:**
```dart
await FirebaseAuth.instance.signOut();
localStorage.remove(StorageKeys.authToken);
localStorage.remove(StorageKeys.authUser);
localStorage.remove(StorageKeys.isGuest);
```

### AppInterceptor update (`lib/core/network/api_interceptors.dart`)
```dart
// onRequest — inject Firebase ID token if present
final token = _localStorage.getString(StorageKeys.authToken);
if (token != null) options.headers['Authorization'] = 'Bearer $token';
```

Token refresh: on `AuthNotifier.build()`, always call `getIdToken(forceRefresh: false)` and update the stored token. The Firebase SDK handles silent refresh internally.

---

## New Package Dependencies

Add to `pubspec.yaml`:
```yaml
# Firebase
firebase_core: ^3.6.0
firebase_auth: ^5.3.1

# Google Sign-In
google_sign_in: ^6.2.2
```

**Platform setup required:**

**Android:**
- Download `google-services.json` from Firebase Console → place in `android/app/`
- Add `google-services` plugin to `android/build.gradle` and `android/app/build.gradle`
- Set `minSdkVersion` to 21 or higher in `android/app/build.gradle`

**iOS:**
- Download `GoogleService-Info.plist` from Firebase Console → add to `ios/Runner/` via Xcode
- Add `CFBundleURLTypes` reversed client ID to `ios/Runner/Info.plist`

**Dart (main.dart):**
```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,  // generated by FlutterFire CLI
);
```
Run `flutterfire configure` to generate `lib/firebase_options.dart`.

---

## Error Handling

Firebase throws `FirebaseAuthException` with a `code` string. The datasource catches these and maps to `AppException`:

| `FirebaseAuthException.code` | `AppException` thrown | `Failure` returned |
|---|---|---|
| `wrong-password`, `user-not-found`, `invalid-credential` | `UnauthorizedException` | `UnauthorizedFailure` |
| `email-already-in-use` | `ServerException('email_taken')` | `ServerFailure("An account with this email already exists.")` |
| `weak-password` | `ServerException('weak_password')` | `ServerFailure("Password is too weak.")` |
| `invalid-email` | `ServerException('invalid_email')` | `ServerFailure("Invalid email address.")` |
| `too-many-requests` | `ServerException('too_many_requests')` | `ServerFailure("Too many attempts. Please wait.")` |
| `user-not-found` (password reset only) | — (swallowed) | `Success(void)` — silent to prevent email enumeration |
| `network-request-failed` | `NetworkException` | `NetworkFailure` |
| `user-disabled` | `UnauthorizedException` | `UnauthorizedFailure("This account has been disabled.")` |
| Any other | `ServerException` | `UnexpectedFailure` |

No new `AppException` subclasses needed — `message` on `ServerException` carries the detail.

---

## File Structure

```
lib/
├── firebase_options.dart                            # generated by flutterfire configure
│
└── features/auth/
    ├── data/
    │   ├── datasources/
    │   │   └── auth_remote_datasource.dart          # Firebase SDK calls
    │   ├── models/
    │   │   ├── auth_user_model.dart                 # @freezed, fromJson, toEntity()
    │   │   └── firebase_user_mapper.dart            # firebase_auth.User → UserEntity
    │   └── repositories/
    │       └── auth_repository_impl.dart            # @riverpod + impl
    │
    ├── domain/
    │   ├── entities/
    │   │   ├── user_entity.dart                     # @freezed, no JSON
    │   │   ├── auth_state.dart                      # sealed AuthState variants
    │   │   └── auth_params.dart                     # plain Dart value objects
    │   ├── repositories/
    │   │   └── auth_repository.dart                 # abstract interface
    │   └── usecases/
    │       ├── login_with_email_usecase.dart
    │       ├── login_with_google_usecase.dart
    │       ├── sign_up_usecase.dart
    │       ├── send_password_reset_usecase.dart
    │       ├── check_email_verified_usecase.dart
    │       ├── resend_verification_email_usecase.dart
    │       ├── continue_as_guest_usecase.dart
    │       ├── logout_usecase.dart
    │       └── get_current_user_usecase.dart
    │
    └── presentation/
        ├── providers/
        │   ├── auth_provider.dart                   # @Riverpod(keepAlive) AuthNotifier
        │   └── resend_timer_provider.dart           # @riverpod ResendTimerNotifier
        ├── screens/
        │   ├── login_screen.dart
        │   ├── sign_up_screen.dart
        │   ├── forgot_password_screen.dart
        │   └── email_verification_screen.dart
        └── widgets/
            ├── auth_text_field.dart
            ├── auth_primary_button.dart
            └── social_sign_in_button.dart
```

**Modified existing files:**
| File | Change |
|---|---|
| `lib/main.dart` | Add `Firebase.initializeApp()` before `runApp` |
| `lib/router/app_router.dart` | Add auth routes + `redirect` + watch `authNotifierProvider` |
| `lib/core/constants/storage_keys.dart` | Add `authUser` and `isGuest` keys |
| `lib/core/network/api_interceptors.dart` | Accept `LocalStorage`, inject `Authorization` header |
| `lib/core/network/api_client.dart` | Pass `localStorage` when constructing `AppInterceptor` |

---

## Testing Plan

Mirror structure: `test/features/auth/`

### Use Case Tests (mock repository with mocktail)
- `login_with_email_usecase_test.dart` — success → `Success(UserEntity)`; wrong creds → `Err(UnauthorizedFailure)`; offline → `Err(NetworkFailure)`
- `login_with_google_usecase_test.dart` — success; cancelled → no state change; failure → `Err(UnauthorizedFailure)`
- `sign_up_usecase_test.dart` — success → `Success(email)`; email taken → `Err(ServerFailure)`
- `send_password_reset_usecase_test.dart` — success → `Success(void)`; `too-many-requests` → `Err(ServerFailure)`; `user-not-found` → `Success(void)` (silent, no enumeration)
- `check_email_verified_usecase_test.dart` — verified → `Success(UserEntity)`; not yet verified → `Err(ServerFailure("Email not verified yet."))`
- `resend_verification_email_usecase_test.dart` — success; rate limited → `Err(ServerFailure)`
- `continue_as_guest_usecase_test.dart` — writes `isGuest = true`; returns `Success(void)`
- `logout_usecase_test.dart` — calls `FirebaseAuth.signOut()`; clears all three storage keys
- `get_current_user_usecase_test.dart` — Firebase user present → `Success(UserEntity)`; no user → `Success(null)`

### Repository Tests (mock datasource + mock LocalStorage)
Key cases:
- Login success → token written + user JSON written → `Success(UserEntity)`
- Login `wrong-password` → no storage writes → `Err(UnauthorizedFailure)`
- SignUp success → no token written yet → `Success(email)`
- VerifyOtp success → token + user written → `Success(UserEntity)`
- ContinueAsGuest → `isGuest` written, no Firebase call
- Logout → `FirebaseAuth.signOut()` called + all three keys removed
- GetCurrentUser cold start — valid stored data → `Success(UserEntity)` with no network call

### AuthNotifier Tests (ProviderContainer with overridden repo)
| Test | Expected state |
|---|---|
| No Firebase user, no guest flag | `AsyncData(AuthUnauthenticated())` |
| Firebase user present | `AsyncData(AuthAuthenticated(user))` |
| `isGuest = true` in storage | `AsyncData(AuthGuest())` |
| `loginWithEmail` success | `AsyncData(AuthAuthenticated(user))` |
| `loginWithEmail` failure | `AsyncError(failure)` |
| `signUp` success | `AsyncData(AuthUnauthenticated())` |
| `checkEmailVerified` success | `AsyncData(AuthAuthenticated(user))` |
| `continueAsGuest` | `AsyncData(AuthGuest())` |
| `logout` | `AsyncData(AuthUnauthenticated())` |

### GoRouter Redirect Tests
| Start | Auth state | Expected redirect |
|---|---|---|
| `/` | `AuthUnauthenticated` | `/auth/login` |
| `/auth/login` | `AuthAuthenticated` | `/` |
| `/auth/login` | `AuthGuest` | `/` |
| `/auth/login` | `AuthUnauthenticated` | `null` |
| `/` | `AuthGuest` | `null` |
| `/` | `AsyncLoading` | `null` |

---

## Open Questions (resolve before implementation)

| # | Question |
|---|---|
| OQ-1 | ~~OTP method~~ — **Resolved:** using Firebase default email verification link. No custom Cloud Function needed. |
| OQ-2 | Firebase default verification link TTL is 1 hour. No action required unless a custom TTL is needed. |
| OQ-3 | Should "Full Name" be a single `name` field or split `firstName`/`lastName`? Firebase stores it as `displayName` (single string). |
| OQ-4 | Does the app's own backend (`AppConstants.baseUrl`) need to verify Firebase ID tokens server-side? If yes, the backend must use the Firebase Admin SDK to validate the `Authorization: Bearer <idToken>` header. |
