# Kinetix Courier Mobile — Product & Engineering Roadmap

**Repository:** `kinetix-courier-mobile` (Flutter 3 / Dart 3, Android & iOS)  
**Last updated:** `2026-12-30`  
**Branch status:** `main` at `v1.0.0` · `development` at `+8` commits (+ Turnstile & login hardening pending commit), targeting **`v1.1.0`**

This document is the single source of truth for the complete delivery timeline of **`kinetix-courier-mobile`**, covering every shipped milestone, every remaining Phase 1 tail item, all Phase 2 & Phase 3 product/backend features, and every store-release blocker without omission.

---

## Timeline Overview

| Phase | Target Release | Focus | Status | Backend Readiness |
| :--- | :---: | :--- | :---: | :--- |
| **V1 Baseline** | `v1.0.0` | Core fleet sign-in, GPS tracking, pickup/POD delivery, Seal S1 credential | **SHIPPED (`main`)** | Live |
| **Phase 1** | `v1.1.0` | Human-viable mobile UX, Kinetix design system, X21 WS, Envied, Turnstile, quality gates | **DONE (`development`, PR → `main`)** | Live |
| **Phase 2** | `v1.2.0` | Wallet balance, archived POD photo fix, FCM push, Chat & WebRTC Voice Call, Phase 1 tail (2FA UI, full-screen signature) | **PLANNED (0%)** | Mostly live + 2 small patches |
| **Phase 3** | `v1.3.0` | Field operations (failed delivery, job offer accept/decline, parcel notes/checkpoints), account lifecycle & store compliance, KYC/rejected screen, Earnings/Payouts, Live Map, Passkey, Battery onboarding, Seal S3f, Scorecard & SOS | **PLANNED (0%)** | New backend APIs + mobile |
| **Phase 4** | `v1.x` GA | Store release signing (Android/iOS), production App Check, Seal S1 gen-2 drill, Play/App Store submission | **PLANNED (Blockers open)** | Console + release ops |

---

## V1 Baseline (`v1.0.0` — Shipped on `main`)

- Courier registration, email/password sign-in, 2FA verification, single-flight token refresh, and `PendingApprovalScreen` / `UpdateRequiredScreen`.
- Persistent WebSocket telemetry stream, On/Off Duty switch, offline Hive GPS queue, and pickup/deliver flow with camera POD photo (SHA-256) and drawn/typed signature.
- Seal S1 *Verified Courier Credential* issuance recovery and QR presentation flow.

---

## Phase 1 (`v1.1.0`) — Human-Viable Mobile UX & Architecture Hardening (`DONE` on `development`)

Completed across the `development` branch (+8 commits plus Turnstile & login hardening ready to commit), verified with `fvm dart format`, `fvm flutter analyze` (0 issues), **524 unit/widget/architecture/golden tests**, and **12 integration tests**:

- **Transport, Security & Build Configuration**
  - Migrated socket client and payloads to unified X21 `/ws/v1/events` (`camelCase` envelope, `schemaVersion: 1`, `activeOrders`).
  - Migrated build configuration from `--dart-define` / `dart_defines/` to obfuscated **Envied** (`.env.dev` / `.env.prod`) with release tree-shaking and fail-fast `AppConfigCheck`.
  - Added server-hosted Cloudflare Turnstile challenge dialog (`TurnstileChallengeDialog`) locked strictly to the challenge main frame (preventing Cloudflare logo navigation escapes) and hardened login form sync & `401` decoding.
  - Fixed pending Seal credential recovery to keep polling after transient failures.
- **Navigation, Account & Preferences**
  - Upgraded workspace to an adaptive **3-tab navigation shell** (**Duty**, **History**, **Account**) using `NavigationBar` / `NavigationRail`.
  - Built **Account & Settings** tab backed by `GET /api/v1/auth/me` and `GET /api/v1/matching/driver/me` (profile identity, vehicle plate/capacity, standing & 2FA status badge, persisted **Light / Dark / System** theme, persisted **EN / ID** localization).
  - Added confirmation dialogs for **Logout** and **Off-Duty** (with extra warning when carrying an active order).
- **Field Ergonomics & Screen Polish**
  - **Duty / Tracking:** Today's shift summary strip, live Hive offline GPS queue banner, stabilized On-Duty toggle (eliminating transient `"Location is not available"` flash on rapid toggles), full-viewport `KinetixPullToRefresh` across Duty, History, Account, and Credential.
  - **History:** Status filter chips (`All`, `Delivered`, `Cancelled`), cursor pagination (`before`), and read-only delivered order archive detail view.
  - **Order Execution:** `KinetixSlideToConfirm` guards for permanent Pickup/Delivered actions, inline POD photo & signature previews prior to submission, auto-prefilled recipient name in typed signature mode, 1-tap copy for AWB/order/email, and delivered feedback banner.
  - **Seal QR Presentation (`PresentScreen`):** Camera viewfinder guide, flashlight/torch toggle for night scanning, and back-button abort confirmation during zero-knowledge proving.
  - **Auth Forms:** Live 300-second 2FA challenge expiry countdown, vehicle capacity presets (Motorcycle / Car / Van), and real-time password rule checklist on registration.
- **Design System, Accessibility & Automated Quality Gates**
  - Applied Kinetix warm obsidian/linen palette (`#131210` / `#F7F5F0`, terracotta `#F0742F` / `#C2410C`, bundled Plus Jakarta Sans), WCAG 2.2 AA contrast & touch targets, and replaced every `CircularProgressIndicator` / `RefreshIndicator` with bespoke Kinetix loaders (`KinetixLinearLoader`, `KinetixDotsLoader`, `KinetixSkeletonBox`, `KinetixPullToRefresh`).
  - Added Flutter Widget Previews, golden screenshot regression tests, and automated architecture gates enforcing strict MVVM layer boundaries, 100% EN/ID ARB parity, **1-private-class-per-UI-file**, and **English domain-scoped filenames**.

---

## Phase 2 (`v1.2.0`) — Real-World Connectivity, Wallet Visibility & Phase 1 Tail (`PLANNED`)

Focus: connect live backend capabilities already deployed in Kinetix (with only minor targeted backend patches) and close the two small remaining UI items from Phase 1.

### 2.1 Courier Wallet Balance Card
- **Mobile:** Display current courier wallet balance on **Duty / Account** using existing `GET /api/v1/payment/wallet/driver/balance`, with a 1-tap hide/show privacy toggle for roadside use.
- **Backend:** Already live in `kinetix-payment-service` (`WalletController.getDriverBalance`) and routed through `kinetix-edge-service` (`api_routes.tl`).

### 2.2 Archived Delivered POD Photo Fix (`403`)
- **Backend (1-line patch):** Update `kinetix-matching-service/lib/kinetix_matching_web/events/mapper.ex` to emit signed read URLs via `Dispatch.photo_for_review(order)` instead of raw `order.pod_photo_url`.
- **Mobile:** Verify archived delivered POD photo thumbnails load cleanly inside the read-only history detail view without `403`.

### 2.3 Push Notifications (FCM) & Background Dispatch Wake-Up
- **Mobile:** Integrate `firebase_messaging` + local notification channels, register device token on login (`POST /api/v1/notifications/devices`), handle device verification & token refresh, unregister on logout (`ForgetOwnDevice`), and play high-priority audio/vibration dispatch alerts when the app is backgrounded or the screen is off.
- **Backend:** Device registry & `SendCallWakeup` are live in `kinetix-notification-service` (`DeviceApi.scala`). Add push dispatch triggers from `kinetix-matching-service` and `kinetix-identity-service` on:
  1. New job offered / assigned.
  2. Active job cancelled / unassigned by dispatch.
  3. Courier application approved or rejected by an administrator.

### 2.4 In-App Chat & 1-on-1 Audio-Only WebRTC Voice Calling (Buyer & Merchant ↔ Courier)
- **Backend:** `kinetix-communication-service v1.1.0` (Chat over EMQX `5.9.0` `mqtts://:8883` + 1-on-1 audio-only DTLS-SRTP WebRTC signaling + relay-only Azure `coturn` at `turn.wildanfrananda.my.id`) is **live in production** and `GrpcOrderCallAuthorizer` already authorizes couriers during active orders + post-delivery grace window.
  - **Required small backend patch:** Add and persist `customerPrincipalId` in `kinetix-matching-service` (`delivery.ex` & `mapper.ex`) alongside existing `merchantPrincipalId` so the courier app knows the buyer's target principal.
- **Mobile:**
  - Add quick **Chat** and **Voice Call** actions on `OrderScreen` pickup (merchant) and dropoff (buyer) cards without exposing personal phone numbers.
  - Implement MQTT 5 chat client (idempotent `client_msg_id`, read receipts, unread badge) and Flutter WebRTC audio calling (`iceTransportPolicy = "relay"`) with native Android Telecom/`ConnectionService` and iOS `CallKit` incoming-call UI triggered via FCM wake-up.
  - Complete first real E2E voice-call pairing with `kinetix-android` (Communication Phase 3).

### 2.5 In-App 2FA Management *(Phase 1 Tail)*
- **Backend:** Already live in `kinetix-identity-service` (`POST /api/v1/auth/2fa/{setup,enable,disable}/:id`).
- **Mobile:** Add full TOTP enrolment (QR code + copyable secret + 6-digit verification) and password-confirmed 2FA disable flow inside the **Account** tab (currently read-only status badge).

### 2.6 Full-Screen / Landscape Signature Sheet *(Phase 1 Tail)*
- **Mobile:** Upgrade `SignaturePadDialog` from a compact `AlertDialog` to a generous full-screen / landscape signature sheet for easier finger signing on the road, keeping the prefilled typed-recipient fallback.

---

## Phase 3 (`v1.3.0`) — Full Field Operations, Account Lifecycle, Earnings & Safety (`PLANNED`)

Focus: build missing production-grade backend contracts and mobile workflows required for human couriers working full shifts in the field and passing Play Store / App Store review.

### 3.1 Failed Delivery / Report Issue (`P0 — Operational Mandatory`)
- **Backend (`kinetix-matching-service` + `kinetix-order-service`):** Add `matching.job.fail` or `POST /api/v1/matching/driver/dispatches/:id/issue` accepting structured reasons (`recipient_unreachable`, `invalid_address`, `merchant_closed`, `parcel_damaged`, `vehicle_issue`), free-text `notes`, and `evidencePhotoUrl`.
- **Mobile:** Add **Report Issue / Cannot Deliver** workflow on `OrderScreen` with structured reason picker, camera evidence upload, and safe state transition so couriers are never trapped on an undeliverable stop.

### 3.2 Incoming Job Offer Modal (`Accept / Decline` + Countdown) (`P0 — Operational Mandatory`)
- **Backend (`kinetix-matching-service`):** Introduce `matching.job.offered` (with `offerExpiresAt` 30–60 s), `matching.job.accept`, `matching.job.decline`, and automatic re-dispatch on decline or expiry (replacing forced auto-assign).
- **Mobile:** Full-attention incoming job offer sheet with ring/vibration, countdown bar, pickup–dropoff distance, weight, and estimated payout preview before accepting.

### 3.3 Enriched Order Details, Arrival Checkpoints & Handoff Verification (`P0`–`P1`)
- **Backend (`kinetix-matching-service`):**
  - Extend `deliveries` and `order_payload` with `pickupNotes`, `dropoffNotes`, `itemCount`, `parcelFlags` (`fragile`, `cold`), `pickedUpAt`, `arrivedPickupAt`, and `arrivedDropoffAt`.
  - Add `matching.job.arrivedPickup` and `matching.job.arrivedDropoff` commands, optional AWB barcode pickup verification / 4-digit recipient handoff PIN, and `GET /api/v1/matching/driver/dispatches/:id` returning complete timeline + signed POD read URL.
- **Mobile:** Render parcel count, handling badges (`Fragile` / `Cold`), pickup & dropoff notes, arrival checkpoint actions, optional AWB scan / PIN verification, and full stop timestamps on active and archived order views.

### 3.4 Account Recovery, Self-Service Deletion & Store Legal Consent (`P0 — Mandatory Store Policy`)
- **Backend (`kinetix-identity-service`):**
  - Add **Forgot / Reset / Change Password** endpoints (`POST /api/v1/auth/password/{forgot,reset,change}`).
  - Add **Self-Service Account Deletion** (`DELETE /api/v1/users/me`) with active-order/payout settlement guards.
- **Mobile:**
  - Add **Forgot Password** flow on `LoginScreen` and **Change Password** screen in the **Account** tab.
  - Add **Delete Account** self-service flow in **Account** (**mandatory for Google Play & Apple App Store approval**).
  - Add **Terms of Service & Privacy Policy** consent checkbox + viewer links on `RegisterScreen` (**mandatory store compliance**).

### 3.5 Detailed Onboarding Standing, Rejected/Suspended Screen, KYC Upload & Vehicle Updates (`P0`)
- **Backend (`kinetix-identity-service` + `kinetix-matching-service`):**
  - Expose distinct onboarding states (`pending_approval`, `rejected` with `rejectionReason` + resubmission flag, `suspended`) so `fleet_standing.dart` no longer conflates non-pending `403` refusals into a forced sign-out.
  - Add KYC document upload endpoints (KTP, SIM, STNK, vehicle photo) and vehicle change request endpoint (`PATCH /api/v1/couriers/me/vehicle`).
- **Mobile:**
  - Add dedicated **Rejected Application** screen (showing admin reason + edit & resubmit flow) and **Suspended Account** screen.
  - Add KYC document capture/upload step in onboarding and **Request Vehicle Update** form in **Account**.

### 3.6 Passkey / Biometric Quick Sign-In (`P1`)
- **Backend:** Already exists in `kinetix-identity-service` (`passkey.controller.ts`).
- **Mobile:** Wire platform passkeys / biometric authentication for fast one-handed re-login and passkey management under **Account**.

### 3.7 Dedicated Earnings & Payout Ledger Tab (`P1 — Business Mandatory`)
- **Backend (`kinetix-payment-service` + `kinetix-matching-service`):**
  - Add `GET /api/v1/couriers/me/earnings/summary?period=today|week|month`, `GET /api/v1/couriers/me/earnings/entries`, and `GET /api/v1/couriers/me/payouts` (+ withdrawal request flow aligned with post-delivery refund policy in `kinetix-infrastructure/docs/DRIVER-PAYOUT.md`).
  - Clearly separate gross customer shipping fee from net courier payout/commission.
- **Mobile:** Promote wallet visibility into a dedicated **Earnings** tab (daily/weekly/monthly summary, per-order payout breakdown, and payout/withdrawal history).

### 3.8 Live Mini Map, Reverse Geocoding, Multi-Stop Ordering & Battery Optimization (`P1`–`P2`)
- **Mobile (+ `matching` / `geo.v1`):**
  - Replace raw latitude/longitude telemetry text on `TrackingScreen` with a live mini map, human-readable street/area name (reverse geocoding), GPS signal strength indicator, and distance/ETA estimates.
  - Support multi-stop ordering UI when `activeOrders` contains more than one active delivery.
  - Add **Android Battery Optimization & Background Permission Onboarding** guide (`ignore battery optimizations` / unrestricted background battery) so Android OS does not terminate foreground location tracking mid-shift.

### 3.9 Seal S3f Privacy Reporting, Performance Scorecard & Emergency SOS (`P1`–`P2`)
- **Seal S3f & S3g (`kinetix-seal-service` + mobile):** Add `reporterKey` and `report` capabilities to `HolderRuntime` and build Flutter **Rights / Crowd / Report / Proving** screens for anonymous ZK-proof courier reporting, followed by lab E2E verification and runbook (`S3g`).
- **Performance Scorecard (`kinetix-matching-service` / `kinetix-review-service` + mobile):** Display courier ratings, acceptance rate, and completion rate in **Account**.
- **Emergency SOS (`kinetix-matching-service` + `kinetix-backoffice` + mobile):** Add `POST /api/v1/couriers/me/sos` + hold-to-trigger SOS button that alerts operations with live GPS coordinates and active order context.

---

## Phase 4 — Store Release Readiness & Operational Sign-Off (Android Play Store & iOS App Store)

Every item below is a hard gate before public store distribution:

1. **Merge & Tag `v1.1.0`:** Open PR `development` → `main` in `kinetix-courier-mobile`, confirm CI green across format/analyze/unit/widget/golden/integration suites, merge, and tag `v1.1.0` from `main`.
2. **Android Release Signing:** Replace the `debug` signing fallback in `android/app/build.gradle.kts` with a real upload keystore + gitignored `key.properties` / CI secrets, and validate minified R8 release APK/AAB builds.
3. **iOS Release Signing & Provisioning (`IOS-D13`):** Activate Apple Developer Program, configure bundle signing/provisioning profiles, APNs key, App Attest, and TestFlight pipeline.
4. **Production Envied & Firebase App Check:** Populate real `.env.prod` values, wire `google-services.json` & `GoogleService-Info.plist`, register Android Play Integrity and iOS App Attest in Firebase Console, and verify `AppConfigCheck` passes in `--release` mode.
5. **Operational Drills & Repository Hygiene:**
   - Re-run the **Seal S1 gen-2 reset drill** on the latest `kinetix-courier-mobile` build to close the 2026-11-09 *"Being issued"* stuck-credential regression.
   - Remove stale `coverage/lcov.info` and reconstruct/clean `api.http`.
   - Update `kinetix-courier-mobile/README.md` and `kinetix-courier-mobile/PRD.md` (currently still referencing retired Kong and `--dart-define` / `dart_defines/`).
   - Complete Google Play **Data Safety** declarations and iOS **Privacy Manifest** (`PrivacyInfo.xcprivacy`) covering background location, camera, microphone (WebRTC), and account deletion.

---

## Cross-Service Backend Dependency Matrix

| Feature | Phase | Owner Service(s) | Backend Status | Required Contract / Change |
| :--- | :---: | :--- | :---: | :--- |
| Wallet Balance Card | 2 | `payment`, `edge` | **Ready (Live)** | `GET /api/v1/payment/wallet/driver/balance` |
| Archived POD Photo Fix (403) | 2 | `matching` | **1-line patch** | `mapper.ex`: use `Dispatch.photo_for_review(order)` |
| FCM Device Registration | 2 | `notification`, `matching`, `identity` | **Partial (Patch needed)** | Registry `/api/v1/notifications/devices` live; add push triggers on job offer/assign/cancel & approval/rejection |
| Chat & WebRTC Voice Call | 2 | `communication`, `emqx`, `coturn`, `matching` | **Mostly live (Small patch)** | Comm `v1.1.0` + TURN live; add `customerPrincipalId` to `matching` `delivery.ex`/`mapper.ex` |
| In-App 2FA Management | 2 | `identity` | **Ready (Live)** | `POST /api/v1/auth/2fa/{setup,enable,disable}/:id` |
| Full-Screen Signature Sheet | 2 | Mobile only | **No backend change** | Upgrade `SignaturePadDialog` UI |
| Failed Delivery / Report Issue | 3 | `matching`, `order` | **New backend** | `matching.job.fail` or `POST /api/v1/matching/driver/dispatches/:id/issue` |
| Incoming Job Offer (Accept/Decline) | 3 | `matching` | **New backend** | `matching.job.offered` (`offerExpiresAt`) + `accept` / `decline` + re-dispatch |
| Notes, Parcel Flags & Checkpoints | 3 | `matching` | **New backend** | `pickupNotes`, `dropoffNotes`, `itemCount`, `parcelFlags`, `arrivedPickup`/`arrivedDropoff`, `GET .../dispatches/:id` |
| Forgot / Reset / Change Password | 3 | `identity` | **New backend** | `POST /api/v1/auth/password/{forgot,reset,change}` |
| Self-Service Account Deletion | 3 | `identity` | **New backend** | `DELETE /api/v1/users/me` |
| Rejected/Suspended Status, KYC & Vehicle Edit | 3 | `identity`, `matching` | **New backend** | Distinct `rejected` (`rejectionReason`) / `suspended`, KYC upload, `PATCH /api/v1/couriers/me/vehicle` |
| Passkey / Biometric Login | 3 | `identity` | **Ready (Live)** | Existing `passkey.controller.ts` endpoints |
| Earnings Summary & Payout Ledger | 3 | `payment`, `matching` | **New backend** | `GET /api/v1/couriers/me/earnings/{summary,entries}`, `GET /api/v1/couriers/me/payouts` |
| Seal S3f Anonymous Reporting UI | 3 | `seal` | **Backend live (`v1.13.0`)** | Holder runtime `reporterKey`/`report` + Flutter UI + `S3g` E2E |
| Performance Scorecard & Emergency SOS | 3 | `matching`, `review`, `backoffice` | **New backend** | Rating/completion summary + `POST /api/v1/couriers/me/sos` |
