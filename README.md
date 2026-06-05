# SGH Membership — Mobile (Flutter)

Customer-facing mobile app for the SGH Membership platform. Phase 3 of the
rewrite (Laravel API + Next.js admin + **Flutter customer app**).

## Stack

- **Flutter** (Material 3, Manrope via google_fonts)
- **Riverpod** — state management
- **Dio** — HTTP with Sanctum bearer-token auth + 401 → sign-in hook
- **go_router** — declarative routing with auth redirect
- **flutter_secure_storage** — Sanctum token at rest
- **qr_flutter** — membership card + privilege claim QR codes

## First-time setup

Flutter is not yet vendored in this repo. After installing the SDK:

```bash
# 1. Install Flutter (macOS)
brew install --cask flutter

# 2. Generate the native platform folders (android/ ios/ etc.)
cd sghmembership-mobile
flutter create . --org com.sgh --project-name sghmembership_mobile

# 3. Fetch packages
flutter pub get

# 4. Run (API must be up via Docker on :8880)
flutter run
```

### Pointing at the API

`lib/core/config/app_config.dart` auto-selects the host:

- Android emulator → `http://10.0.2.2:8880`
- iOS simulator / desktop → `http://localhost:8880`
- Physical device → pass your LAN IP:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8880
```

## What's implemented (MVP)

Built against the **live** `/api/v1` endpoints from Phase 1:

| Screen | Endpoint(s) |
|---|---|
| Welcome | — |
| OTP sign-in | `POST auth/otp/request`, `POST auth/otp/verify` |
| Home dashboard | `GET me`, `GET me/points`, `GET me/membership` |
| QR membership card (rotating token) | `GET me/qr/token` |
| Points history (infinite scroll) | `GET me/transactions` |
| Privileges + claim (QR sheet) | `GET me/privileges`, `POST me/privileges/{id}/claim` |
| Profile view + edit | `GET me`, `PATCH me` |
| Sign out | `DELETE auth/logout` |

## Not yet built (needs backend endpoints first)

The wireframe (`docs/wireframes/mobile/customer.md`) also specifies these,
but the API doesn't expose them yet:

- Stores / partner directory (`GET stores`)
- Rewards catalog + redemptions (`GET rewards/catalog`, `POST redemptions`)
- Promotions feed (`GET promotions/feed`)
- Notifications (`GET me/notifications`)
- Referrals (`GET me/referral`)
- Support / FAQs (`GET support/faqs`)
- Self sign-up + AltPay checkout (mobile flow)
- Push (FCM device registration)

These are the next sub-phase — each needs a matching Laravel controller +
route before the screen can be wired.

## Project structure

```
lib/
├── core/
│   ├── api/         # Dio client, providers, exception model
│   ├── config/      # runtime config (API base URL)
│   ├── router/      # go_router + auth redirect
│   ├── storage/     # secure token storage
│   ├── theme/       # colors + Manrope theme
│   ├── utils/       # url helpers
│   └── widgets/     # shared UI (logo, async states)
└── features/
    ├── auth/        # welcome, OTP sign-in, auth state
    ├── card/        # QR membership card
    ├── home/        # dashboard
    ├── member/      # models + me repository + providers
    ├── privileges/  # privilege list + claim
    ├── profile/     # profile view/edit
    ├── shell/       # bottom-nav shell
    └── transactions/# points history
```
