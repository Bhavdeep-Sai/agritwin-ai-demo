# AgriTwin AI — Android presentation prototype

**Plan Better. Farm Smarter. Sell Directly. Waste Nothing.**

A Flutter demonstration of the connected agricultural platform defined in the supplied AgriTwin AI research paper, startup competition submission and development blueprint (December 2026).

## What this package contains

- Original Flutter Material 3 mobile UI, Android-first.
- One consistent local Digital Farm Twin with sample farmer, editable plot and paddy-first season.
- Interactive versions or previews of all 15 blueprint modules.
- Scripted sample crop vision and label verification, with low-confidence escalation and an explicit demo badge.
- Sample marketplace, order/booking/sale transitions, automatically calculated profit ledger.
- Partner, agronomist, admin and village coordinator role previews.
- Local device persistence using SharedPreferences; simulated offline queue and reset/delete.
- English interface with partial Telugu localisation of primary navigation, welcome and common farmer services.
- Original app launcher icon, Android scaffold bootstrapping scripts, automated test source, and an official-demo walkthrough.

**This is a prototype, not a production application.** All farm, AI, market, seller, price, transaction and weather information is fictional or illustrative. No internet services, SMS, real OTP, actual camera analysis, payments, satellite API, live scheme database, logistics, regulated identity system, authenticated partner roles, production data security or actual backend sync are implemented. Do not collect genuine personal or farm records with this build. Demonstrating this concept does not imply government approval or company registration.

## Run on Windows (VS Code / Android Studio)

Prerequisites:
1. Flutter stable SDK in PATH (Flutter 3.22 or newer, with Dart 3.3+; a reasonably current stable SDK is recommended).
2. Android Studio, Android SDK, command-line tools, and an Android emulator or USB-debug-enabled test phone.
3. Internet for Flutter's initial dependency / Gradle downloads.

Extract the project directory and open it in VS Code. In PowerShell:

```powershell
cd agritwin_ai_demo
flutter doctor
powershell -ExecutionPolicy Bypass -File .\setup.ps1
flutter analyze
flutter test
flutter devices
flutter run
```

The setup script creates Android platform boilerplate from **your installed Flutter SDK** in a temporary folder, copies it into the project, applies the AgriTwin launcher icon, and installs package dependencies. It does not overwrite the supplied Dart app. If the Android folder already exists, the script skips scaffold creation.

If you prefer commands without the setup script:
```powershell
flutter create --no-pub --platforms=android --org com.agritwin --project-name agritwin_ai_demo .
flutter pub get
flutter analyze
flutter test
flutter run
```
Do not use `--overwrite` with Flutter create. The supplied setup script is preferred.

On macOS / Linux with Flutter, run:
```bash
cd agritwin_ai_demo
./setup.sh
flutter analyze
flutter test
flutter run
```

## Build an APK for the official demonstration

Once the project runs and tests pass locally:
```powershell
flutter build apk --release
```
APK expected at `build/app/outputs/flutter-apk/app-release.apk`. This is a development demonstration; arrange appropriate signing, review and compliance before any public distribution. Test on the actual Android phone before the meeting.

The source and scripts were inspected for consistency and packaging, but this workspace lacked Flutter and the Android SDK, so **no Flutter analysis, automated test execution, emulator screenshot or compiled APK is included**. Run the commands above to validate on your development machine.

## Folder layout

```text
agritwin_ai_demo/
  lib/
    main.dart         Welcome, onboarding, dashboard and bottom navigation
    demo_state.dart   Shared Farm Twin state, transactions and ledger calculations
    features.dart     Connected feature pages and role previews
    ui.dart           Consistent visual components, theme tokens and field diagram
  test/
    widget_test.dart  Onboarding, lifecycle ledger, duplicate guards and formatting tests
  android_branding/   Launcher icons for Android densities
  setup.ps1           Windows Android bootstrap
  setup.sh            macOS / Linux Android bootstrap
  pubspec.yaml        Flutter project configuration
  DEMO_GUIDE.md       Presentation and module mapping
```

## Default sample account & scenario

- Tap **Explore sample farm** for fast presentation access.
- Alternatively, choose **Try farmer onboarding**. Enter a fictional 10-digit number and demo OTP **123456**. This does not send an SMS.
- Sample profile: Ravi Kumar, Nellore cluster, Andhra Pradesh.
- Farm: Lakshmi Farm, 2 acres, clay loam, canal irrigation, paddy.
- Initial illustrative expenses: ₹32,200.
- Use the default selections to reproduce the financial result in the walkthrough.
- Reset to original sample state in **More → Reset demonstration**.

## Architecture decisions for this demo

Flutter and local persistence are used instead of building the proposed FastAPI / PostgreSQL / AI backend. All 15 blueprint modules are represented, but real external integrations require a later validated development phase. All transactions act on a single shared state object, so the resulting ledger is calculated rather than independently mocked on each screen. Local state persistence is suited only to fictional data; it is not a production security design.

The next step after presentation is a one-cluster paddy pilot with an FPO, agronomist, dealers, machinery operators and buyers. Build secured APIs and data storage, real auth/consent, expert-approved crop rules and datasets, transactional state machines, field-based evaluation, and proper partner access before live use.
