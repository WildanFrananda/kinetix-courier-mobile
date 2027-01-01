# AGENTS.md — Kinetix Courier Mobile Application (`kinetix-courier-mobile`)

This file is the single source of truth for the system design, architectural contract, coding standards, automated gates, design system, localization contract, and operational decisions of **`kinetix-courier-mobile`** (`com.kinetix.courier` on Android & iOS). `CLAUDE.md` is a pointer to this file.

---

## 1. Context & Architecture Goal

This project uses an **Enterprise Flutter MVVM Architecture** aligned with `kinetix-android`, optimized for Mobile (iOS/Android) and focused on:

- Strict **Type-Safety** (`strict-casts`, `strict-inference`, `strict-raw-types`, Dart 3 `sealed` classes, extension-type IDs)
- **Feature-grouped layered Separation of Concerns (Option A)** enforced automatically by `test/architecture/architecture_and_layout_gate_test.dart`
- **Kinetix Brand Identity** matching `kinetix-docs` & `kinetix-android` (Warm Dark `#131210` / Warm Light `#F7F5F0`, Terracotta `#F0742F` / `#C2410C`, bundled **Plus Jakarta Sans** typography)
- **Full EN/ID Localization** via Flutter `gen-l10n` ARB bundles (`lib/l10n/app_{en,id}.arb`) and centralized `FailureMessageMapper`

### Core Paradigms

| Aspect | Choice |
|---|---|
| Toolchain | FVM (`fvm flutter ...`, `fvm dart ...`) |
| Navigation | Mobile-first Declarative Navigator 2.0 (`Navigator(pages: [...])`) — **NOT** `MaterialApp.router` or `go_router` |
| Routing Definition | Dart 3 `sealed class AppRoute` in `lib/routes/app_route.dart` |
| Architecture Pattern | MVVM (Model-View-ViewModel) |
| Dependency Injection | `get_it` + `injectable` |
| State Management (UI/ViewModel) | `provider` (`context.select` / `context.read`) |
| State Management (Navigation) | Centralized `ChangeNotifier` (`AppRouterState`) acting as a Singleton router |
| Data Modeling & Wire DTOs | `freezed` + `json_serializable`, with wire payloads in `lib/dto/` and domain models in `lib/models/` |
| Code Generation Output | Isolated in `lib/generated/` (`build.yaml` `build_extensions` + `l10n.yaml` `output-dir`); only `lib/di/injection.config.dart` remains beside `lib/di/injection.dart` |
| Data Access | `Repository` (`abstract interface class` + `*Impl`) per aggregate over `Service`s — **NO UseCase layer** |
| Cross-cutting Reuse | `mixin`s (`lib/mixins/`) and pure stateless `extension`s (`lib/extensions/`) |

### Layered Flow & Allowed Import Direction (Enforced by Gate)

```
UI (lib/ui/)
  └─ select/read ─▶ ViewModel (lib/viewmodels/<feature>/)
                       └─ calls ─▶ Repository (lib/repositories/<feature>/)   ◀── domain boundary
                                      └─ uses ─▶ Service (lib/services/<feature>/) ◀── raw I/O
                                                    └─ parses ─▶ DTO (lib/dto/<feature>/)
```

- `core/` → `core/` only
- `models/` → `models/`, `core/`
- `dto/` → `dto/`, `models/`, `core/`
- `mixins/` → `mixins/`, `core/`
- `extensions/` → `extensions/`, `models/`, `core/`
- `services/` → `services/`, `dto/`, `models/`, `core/`, `mixins/`
- `repositories/` → `repositories/`, `services/`, `dto/`, `models/`, `state/`, `core/`, `mixins/`
- `state/` → `state/`, `models/`, `core/`
- `viewmodels/` → `viewmodels/`, `repositories/`, `services/`, `state/`, `routes/`, `models/`, `core/`, `mixins/`
- `ui/` → `ui/`, `viewmodels/`, `state/`, `routes/`, `models/`, `core/`, `extensions/`, `generated/` (`lib/ui/app.dart` is the sole composition host allowed to import `di/`)

### Directory Layout

```text
lib/
├── main.dart                # Thin entrypoint calling AppBootstrap.run()
├── app_bootstrap.dart       # AppBootstrap startup, error hooks, and Firebase init
├── core/
│   ├── auth/                # TurnstileMessageParser + TurnstileBridgeEvent
│   ├── config/              # AppConfig, AppConfigCheck, AppCheckMode, TurnstileConfig
│   ├── failure/             # Sealed Failure + 1-class-per-file part files (ZERO display prose)
│   ├── formatting/          # MoneyFormatter
│   ├── logging/             # AppLogger
│   ├── result/              # Sealed Result<T> (Ok / Err) and Unit
│   └── core.dart            # Layer barrel
├── di/                      # AppInjection (@InjectableInit) + RegisterModule
├── dto/
│   ├── auth/                # Identity/matching wire request & response DTOs
│   ├── order/               # PodUpload wire DTO
│   └── dto.dart
├── extensions/              # Pure non-locale display/format helpers
├── generated/               # ALL build_runner (*.freezed.dart, *.g.dart) & gen-l10n outputs
├── l10n/                    # app_en.arb (template) & app_id.arb (100% key/placeholder parity)
├── mixins/                  # RetryMixin, SafeNotifyMixin, SignInDelayMixin
├── models/
│   ├── auth/                # DriverSession, DriverProfile, DriverAvailability, TwoFactorChallenge
│   ├── common/              # Extension-type IDs (CourierPrincipalId, OrderId), LatLng, enums, converters
│   ├── credential/          # CourierCredential, CredentialPlacement, CredentialStanding, PresentationOffer, PresentedAnswer
│   ├── order/               # Order, CourierDispatchPage, DeliveryProofDraft
│   ├── tracking/            # TelemetryPing
│   └── models.dart
├── repositories/
│   ├── auth/                # SessionRepository / Impl
│   ├── credential/          # CredentialRepository / Impl
│   ├── order/               # OrderRepository / Impl
│   └── tracking/            # ConnectionRepository / Impl, DutyRepository / Impl
├── routes/                  # AppRoute, AppRouterState, AppRouteMapper
├── services/                # attestation/, auth/, channel/, device/, location/, offline/, seal/, storage/
├── state/                   # auth/, credential/, order/, tracking/ sealed UI/domain states
├── ui/
│   ├── app.dart             # KinetixCourierApp (uses AppRootViewModel)
│   ├── config_error_app.dart
│   ├── l10n/                # context.l10n, FailureMessageMapper, localized display extensions
│   ├── screens/             # root/, auth/, tracking/, order/, credential/
│   ├── theme/               # KinetixPalette, KinetixTypography, KinetixShapes, KinetixSemanticColors, KinetixTheme
│   └── widgets/             # Reusable widgets + private screen part-of files under <feature>/
└── viewmodels/              # root/, auth/, tracking/, order/, credential/
```

---

## 2. Strict Coding Rules

1. **DTOs vs Domain Models**: Wire JSON request/response envelopes live in `lib/dto/<feature>/`; pure domain entities live in `lib/models/<feature>/`. Both use `@freezed` and emit generated outputs into `lib/generated/` via `build.yaml`.
2. **Routing**: NEVER use string-based routing (`Navigator.pushNamed`) or `Navigator.of(context).push(...)` inside `lib/ui/screens/`. Define routes as subclasses of `sealed class AppRoute` and map them in `AppRouteMapper.toPage()`.
3. **ViewModels**: Extend `ChangeNotifier`, annotate `@injectable`, use `SafeNotifyMixin`, never import `flutter/material.dart`, `flutter/widgets.dart`, or `lib/ui/`, and never emit hardcoded English prose strings — emit typed `Failure` subclasses instead.
4. **UI Screens & Private Widgets (Enforced by Gate)**: Keep screens thin; prefer `context.select` over broad `context.watch`. NEVER declare a private helper widget/painter (`_Foo`) inside `lib/ui/screens/` or `lib/ui/app.dart`, NEVER mix a private class alongside a public class in `lib/ui/widgets/`, and NEVER bundle multiple private classes in one UI file (only a `StatefulWidget`'s paired `_<Name>State extends State<...>` stays with its widget). Extract every private UI class into its own dedicated 1-class `part of` file under `lib/ui/widgets/<feature>/` (or `lib/ui/widgets/common/` for shared widget parts). Enforced automatically by `test/architecture/architecture_and_layout_gate_test.dart`.
5. **Repositories**: Always define `abstract interface class XRepository` + `@LazySingleton(as: XRepository) class XRepositoryImpl`. Return `Future<Result<T>>` or typed `Stream`s; never throw across the repository boundary.
6. **Prose-Free `Failure` & Localization**: Every `Failure` subclass lives in its own `part of 'failure.dart'` file under `lib/core/failure/` and holds ONLY structured domain data/enums (zero display prose). Translate every failure exhaustively in `lib/ui/l10n/failure_message_mapper.dart` backed by `lib/l10n/app_en.arb` and `lib/l10n/app_id.arb`.
7. **Logging & Style**: Always use `AppLogger` (never raw `print`/`debugPrint`), enforce `new` in non-UI code, `always_use_package_imports`, and zero redundant tutorial comments.
8. **Domain-Scoped File & Test Naming (Enforced by Gate)**: Name every source and test file strictly in English after the domain, screen, ViewModel, repository, service, or widget it owns — NEVER after delivery phases, sprints, milestones, tickets, Indonesian terms, or vague catch-alls (e.g., `fase1_ux_test.dart`, `phase2_test.dart`, `sprint3_fixes_test.dart`, `misc_test.dart`). Mirror `lib/` under `test/` (`test/viewmodels/<name>_view_model_test.dart`, `test/ui/<screen>_test.dart`, `test/ui/widgets/<widget>_test.dart`) and add new tests for an existing screen/ViewModel into its existing test file rather than bundling unrelated domains into one file. Enforced automatically by `test/architecture/architecture_and_layout_gate_test.dart`.
9. **Zero Top-Level Functions or Variables Outside Classes (Enforced by Gate)**: Never declare top-level functions or top-level variables/constants anywhere in `lib/` (excluding generated code under `lib/generated/**` and `lib/di/injection.config.dart`, and the sole `main()` entrypoint in `lib/main.dart`). Encapsulate helpers, dialog launchers, formatters, sentinels, DI entrypoints (`AppInjection`), bootstrap routines (`AppBootstrap`), background push callbacks (`PushBackgroundHandler`), and `@KinetixComponentPreview` methods (`KinetixComponentPreviews`) as `static` members inside an owning class or `abstract final class`. Enforced automatically by `test/architecture/architecture_and_layout_gate_test.dart`.
10. **Strictly One Class Per File (Enforced by Gate)**: Every non-generated file under `lib/` may declare at most ONE class. The only permitted multi-class files are: (a) a `StatefulWidget` paired with its single `State<T>` subclass, and (b) a single `sealed class` hierarchy paired with its direct/transitive subtypes (such as UI states, routes, results, or bridge/dialog outcomes). Extract helper classes, data classes, converters, and widgets into dedicated 1-class files (using `part`/`part of` only when a helper must remain library-private). Enforced automatically by `test/architecture/architecture_and_layout_gate_test.dart`.
11. **Automated Gates**: Every PR must pass:
   - `fvm dart format --output=none --set-exit-if-changed lib test integration_test`
   - `fvm flutter analyze`
   - `fvm flutter test` (including `test/architecture/architecture_and_layout_gate_test.dart`, `test/architecture/l10n_parity_test.dart`, `test/dto/dto_contract_decode_test.dart`)
   - `fvm flutter test integration_test -d flutter-tester`

---

## 3. Decisions the Code States but Cannot Explain

### A refused session is renewed once, then matching is asked why

Identity's access token lives fifteen minutes and its refresh token thirty days. `SessionRenewer` trades the refresh token for a new pair and stores both in one `TokenStore` record before anything uses them, single-flight across the app, because identity treats refresh token reuse as theft and revokes the family.

- `400`, `401`, or `403`: refused; the session is cleared and the courier signs in again (`401 CLIENT_MISMATCH` ends the session once without fresh proof or retry).
- `426 UPGRADE_REQUIRED`, `400 UNKNOWN_CLIENT`, or `400 CLIENT_REQUIRED`: identity does not accept this build. The refresh token is unspent and kept for an updated app; `AppUpdateRequiredFailure` carries optional `minimumVersion` and HTTPS `storeUrl` and replaces the stack with `UpdateRequiredRoute`.
- `429`, `502`, `503`, a request that never left the phone, or missing App Check token: session is kept and renewed later.
- An answer lost after transmission (`receiveTimeout`, `500`, `504`, unreadable `2xx`): token may be spent, so session is cleared immediately.

When the socket upgrade is refused twice before holding, `ConnectionRepositoryImpl` asks `GET /api/v1/couriers/me`: `403 pending_approval` ends as `SessionNotApproved` (keeping the session); `401`/`403`/`404` ends as `SessionSignedOut`; a different `courierPrincipalId` rebinds the session and reconnects.

### Signing in keeps a pending session and revokes every other

After login or `2fa/verify`, `FleetStanding` checks `GET /api/v1/couriers/me`. `200` stores the session with `courierPrincipalId`. `403 pending_approval` stores the session with `courierPrincipalId == null` so the waiting screen can poll `standing()`. Any other refusal (`404`, `401`/`403`, `5xx`, unreadable body) revokes the fresh pair via `POST /api/v1/auth/logout` within 5 seconds and stores nothing.

### Identity's sign-in delay & 2FA challenge attempts

`IdentityError.delayOf` reads `429 SIGN_IN_DELAYED` `retryAfterSeconds` or `Retry-After` and emits `SignInDelayedFailure(wait)`. `SignInDelayMixin` counts down once per second and disables submit without clearing the 2FA challenge.

`IdentityError` prioritizes structured error codes (`WRONG_CODE`, `CHALLENGE_EXHAUSTED`, `CHALLENGE_SPENT`, `CHALLENGE_INVALID`) with fallback to legacy message matching. `WRONG_CODE` keeps the 2FA step; exhausted/spent challenges reset to credentials.

### Server-hosted Cloudflare Turnstile challenge dialog

When edge/identity returns `403 BOT_CHALLENGE_REQUIRED` or `403 BOT_CHALLENGE_FAILED` (optionally with a relative `challengeUrl`), `TurnstileConfig.resolveChallengeUri` validates the HTTPS edge URL and opens `TurnstileChallengeDialog`. `TurnstileMessageParser` enforces strict HTTPS host allowlisting (`challenges.cloudflare.com` and the edge host) and filters `onHttpError` strictly to the main challenge URI via `isMainChallengeHttpError` so sub-resource 404s (such as `/favicon.ico`) never abort the challenge.

### Unified Edge Event Socket (`/ws/v1/events`) & Delivery Context

The courier socket connects to `<WS_BASE>/ws/v1/events` via `IOWebSocketChannel.connect` with `Authorization: Bearer <accessToken>` (never in the URL). `matching.job.snapshot` supplies `dutyStatus`, `activeOrder`, and multi-order `activeOrders` in `camelCase` JSON (`schemaVersion: 1`). `system.ping` runs every 30 s with a 10 s `system.pong` timeout.

Recent delivery history is fetched via `GET /api/v1/couriers/me/dispatches`. Rich `Order` fields (`orderNumber`, `awbNumber`, `pickupAddress`, `dropoffAddress`, `merchantStoreName`, `recipientName`, `shippingServiceTier`, `shippingFeeMinor`, `shippingFeeCurrency`) render on `TrackingScreen` and `OrderScreen`.

### Offline telemetry & encrypted Hive storage

All Hive boxes (`offline_positions`, `delivery_proof_drafts`) are encrypted with a 256-bit AES key stored in `FlutterSecureStorage` via `HiveInit`.

Unsent fixes are keyed by `<courierPrincipalId>:<microseconds, 17 digits>` (capped at 21,600 entries / 24 h) and flushed as `courier.location.batch` (max 100 per batch) strictly for the owning courier. Proof drafts are keyed by `<courierPrincipalId>:<orderId>` and discarded on completion/cancellation/24 h expiry.

### Build configuration & client attestation

`HTTP_BASE`, `WS_BASE`, Firebase settings, and `APP_CHECK_PROVIDER` have no defaults and are never passed via `--dart-define`. They are compiled from gitignored `.env.dev` (Debug/Profile) and `.env.prod` (Release) files using `envied` (`obfuscate: true`, `requireEnvFile: true`, `useConstantCase: true`, `interpolate: false`, fresh `Random.secure()` XOR key per build). Generated `lib/generated/core/config/*_env.g.dart` files are strictly gitignored. `AppConfig` routes via compile-time `kReleaseMode` so `DevEnv` is tree-shaken out of AOT release builds, stacked with `--obfuscate --split-debug-info` and Android R8 minification. `AppConfigCheck` refuses to start with missing values or `APP_CHECK_PROVIDER=debug` in release builds. `X-Kinetix-Client: courier-app` and `X-Kinetix-App-Version` travel on auth/courier requests; `X-Firebase-AppCheck` travels on login, `2fa/verify`, register, and refresh.

### Showing a credential (`seal`)

`HolderRuntime` initializes its `WebViewController` lazily (`late final`) and hosts seal's holder page in `HolderRuntimeView` only while `CredentialRoute` or `PresentRoute` is active. `HolderVault` stores the 32-byte holder secret and cached credential/public state in `FlutterSecureStorage` and clears all holder data on `logout()`. If the vault is empty on a fresh device, `CredentialRepositoryImpl.current()` recovers the courier's latest issued credential from `GET /api/v1/seal/credentials/latest`. Presenting (`offerFor` / `present`) never calls `SealApi` over the network.
