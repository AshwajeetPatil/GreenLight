# GreenLight

An interactive Flutter prototype of a community-driven agricultural platform connecting farmers and agricultural experts — built for fast, offline-first exploration across English, Hindi, and Marathi.

---

## Overview

GreenLight brings essential farming tools into a single mobile experience:

- **Home Dashboard:** Curated farming news and trending stories, government schemes with eligibility and required-documents modals, weather forecast & warnings, district-filterable **APMC Mandi** wholesale prices, and upcoming events.
- **Crop Encyclopedia & Tracking Checklists:** Browse and filter 15 crops (soil, water, temperature, sowing window, pests/IPM) and track your active crops with persistent checklists, sowing milestones, completion timestamps, and progress bars.
- **Trilingual Expert Q&A:** Browse and filter farmer queries, post new questions, switch into simulated **Expert** mode to prescribe dynamic step-by-step checklists, and import prescriptions into **My Crops** with one tap.
- **Community Chat:** Local farmer discussion feed with dynamic date grouping, message search, and tap-to-like interactions.
- **Learning Hub:** Categorized guides and video links with language toggling.
- **Organic Product Reviews:** Ranked organic inputs with category filtering, sorting, outbound buy tracking, star-filtered reviews, and per-user helpful upvote toggles.
- **Direct Local Farm Market:** Pincode-searchable farmer-to-buyer produce listings with Call/WhatsApp actions and Farmer-only listing creation.
- **Feedback & Settings:** Star-rated feedback with persistent local history, theme switcher (System / Light / Dark), language switcher, role switcher, and Log Out / Reset Demo controls.

---

## Download Demo APK

- **[Download GreenLight-v1.0.0.apk (Latest Release)](https://github.com/AshwajeetPatil/GreenLight/releases/latest/download/GreenLight-v1.0.0.apk)**

*Note: GreenLight was built with the help of **Gemini** and **Google Antigravity**.*

---

## Interactive Demo Architecture Note

This showcase build runs **100% locally** using **Hive (`hive_flutter`)** across **14 local boxes** (`user_box`, `news_box`, `trending_box`, `schemes_box`, `events_box`, `my_crops_box`, `crops_box`, `learn_box`, `recommendations_box`, `expert_help_box`, `community_box`, `mandi_box`, `market_box`, and `feedback_box`).

Anyone can explore the full experience immediately with **zero setup and no backend required**, while the data layer is cleanly separated in `LocalDbService` for connecting to a live backend in the future.

---

## Key Highlights

- **Full Trilingual Localization (100% Parity):** **English**, **हिंदी**, and **मराठी** — **270 keys** in each language with 0 missing keys, plus automatic Devanagari numeral conversion (`AppStrings.num`) and localized dynamic content (`AppStrings.trData`).
- **Material 3 Theming:** System, Light, and Dark modes persisted locally via Hive.
- **Role-Based Demo Views:** Switch between `Farmer`, `Buyer`, `Learner`, and simulated `Expert` mode (with a confirmation dialog clarifying demo framing).
- **Persistent Local State:** Theme, language, user role, login state, crop checklists, expert Q&A, community chat, product reviews, market listings, and feedback all persist across app restarts.
- **Portfolio-Friendly Onboarding:** One-tap **"Continue as Demo User"** login plus **Log Out / Reset Demo Data** actions in Settings.
- **Quality & Polish:** Form validation, proper `TextEditingController` lifecycle cleanup, keyboard-on-drag dismissal, narrow-screen overflow safety, `flutter analyze` with **0 issues**, and a passing widget smoke test.

---

## Tech Stack

- **Framework:** Flutter (Material 3) & Dart (`^3.13.5`)
- **Local Persistence:** Hive (`hive`, `hive_flutter`)
- **UI & Typography:** `google_fonts` (`Plus Jakarta Sans`, `League Spartan`), `carousel_slider`
- **Utilities:** `intl`, `url_launcher`

---

## Getting Started

```bash
# 1. Install dependencies
flutter pub get

# 2. Run the app
flutter run
```

> **Quick Demo Tip:** On the Login screen, tap **"Continue as Demo User"** to jump straight into the app without typing credentials. You can switch languages, themes, and roles anytime from **Settings**, or restore fresh sample data via **Settings → Log Out / Reset Demo → Reset Demo Data**.

### Useful Commands

```bash
flutter analyze              # Static analysis
flutter test                 # Widget smoke test
flutter build apk --release  # Build release Android APK
```

---

## Credits

GreenLight was built with the help of **Gemini** and **Google Antigravity**.
