# Influencer Connect — Influish-style Creator Marketplace (Flutter + Firebase)

A three-sided creator marketplace (**Creator / Business / Agency**) with paid &
barter campaigns, an explore swipe deck, inTools, wallet, referrals, and an
**inPass** subscription. UI modeled on the reference screenshots; palette uses
the ThumbnailBaba violet/indigo brand.

**Stack:** Flutter 3 · Riverpod · go_router · Firebase (Firestore/Auth/Storage)
· MSG91 OTP · Razorpay · Dio.

---

## ⚡ Quick start

```bash
flutter pub get

# 1) Wire Firebase (generates lib/firebase_options.dart)
dart pub global activate flutterfire_cli
flutterfire configure
#   then in lib/main.dart switch:
#     import 'firebase_options_template.dart';  ->  import 'firebase_options.dart';

# 2) Add your keys (either edit lib/core/config/app_config.dart OR pass at runtime)
flutter run \
  --dart-define=MSG91_AUTHKEY=your_authkey \
  --dart-define=MSG91_TEMPLATE_ID=your_template_id \
  --dart-define=RAZORPAY_KEY_ID=rzp_live_xxx
```

> **Windows + flutterfire PATH issue:** if `flutterfire` isn't found after
> activating, add `%USERPROFILE%\AppData\Local\Pub\Cache\bin` to your PATH and
> reopen the terminal.

---

## 🔑 Keys you must provide

| Key | Where | Notes |
|-----|-------|-------|
| Firebase config | `flutterfire configure` | generates `firebase_options.dart` |
| `MSG91_AUTHKEY`, `MSG91_TEMPLATE_ID` | `app_config.dart` / `--dart-define` | OTP send + verify |
| `RAZORPAY_KEY_ID` | `app_config.dart` / `--dart-define` | inPass checkout |
| Razorpay **secret** + AI key | `functions/` only | never in the client |

### OTP modes
- **Direct (default):** client calls MSG91 REST. Fast to test; the authkey ships
  in the app. Fine for dev.
- **Cloud (recommended for prod):** set `AppConfig.useCloudFunctionsForOtp = true`
  and `functionsBaseUrl`. Deploy `functions/` so the authkey stays server-side
  and you get a real Firebase custom-token identity (needed for tight security rules).

---

## 🌱 Seeding real content (no dummy UI data)

Campaigns, tips, trending audio, and inPass plans all stream **live from
Firestore** — nothing is hardcoded in the UI. Populate them once:

- **In-app (dev):** the Profile-Setup screen has a “(Dev) Seed sample content” button.
- **Standalone:** `GOOGLE_APPLICATION_CREDENTIALS=./serviceAccount.json node scripts/seed_firestore.js`

In production, brands/agencies create campaigns into the `campaigns` collection
(build an admin/brand panel, or reuse your existing Baba admin pattern).

---

## ⚠️ Honest limits (read this)

1. **Auto-DM & "Check your Influence" (IG insights)** call the **Meta Graph API**
   (`instagram_manage_messages`, insights scopes). These **only work after Meta
   App Review approval**. The integration layer + UI are built and rules are saved
   to Firestore now; they activate on approval. **Auto-DM without approval
   violates Instagram's ToS** — don't ship it live before review.
2. **MSG91 / Razorpay / AI** need your real keys (above). Until added, those
   specific actions return a clear error instead of silently faking success.
3. **Branding:** "Influish" is a third-party brand/trademark. This repo uses a
   neutral placeholder logo + the configurable `AppConfig.appName`. Swap in your
   own brand assets before publishing — don't ship someone else's mark.

Everything else (phone-OTP auth, profile, edit profile, wallet, referrals with
real codes, explore swipe → apply/bookmark, inPass tiers + Razorpay checkout,
inTools incl. a working collab-charges calculator and invoice generator, settings)
is fully functional against Firebase.

---

## 🗂 Structure

```
lib/
  core/        config, theme (violet/indigo), router, utils
  data/
    models/    AppUser, Campaign, InPassPlan, Wallet, content models
    services/  msg91, auth (no-phantom-login pre-check), firestore, seed
  providers/   Riverpod wiring + auth flow controller
  features/
    onboarding/ role select, login, OTP, profile setup
    home/       feed: paid campaigns, audio, tips, inhacks, quick actions
    explore/    swipe deck (apply / reject / bookmark / undo)
    tools/      inTools hub + 7 tool pages
    profile/    profile, edit, wallet, refer&earn, history, settings
    inpass/     Lite/Pro subscription + Razorpay
functions/     MSG91 + Razorpay + AI backend (keeps secrets server-side)
scripts/       Firestore seeder
firestore.rules
```

## Auth pattern note
`AuthService` deliberately **does not auto-create** a user doc on a missing
login. `userExists()` runs before sign-in so an unregistered number routes to
registration instead of creating a phantom logged-in state — matching the
fix pattern you use across your other apps.
