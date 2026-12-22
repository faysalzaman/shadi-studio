# Shaadi Wedding Card Maker

**Shaadi Studio 0.1.0+1** is an Android wedding invitation editor. Design a card offline, save a draft, export it as a PNG or PDF and share it through the Android share sheet. This version has no ads, tracking SDK, subscriptions, watermarks or user accounts.

![English and Urdu home screens and an invitation ready to share](docs/preview.png)

## Start on your Mac

Extract the archive into `/Users/faysalzaman/Development/Projects/`. It contains one top-level folder named `shaadi_studio`. If the folder already exists, preserve your changes before extracting.

Install [Puro](https://puro.dev/), [Shorebird CLI](https://docs.shorebird.dev/) and Android Studio with an Android SDK and a JDK. The verified build used JDK 21, API 36, Build Tools 36.0.0, NDK 28.2.13676358 and CMake 3.22.1. Android Studio's SDK Manager can install missing Android components. The first setup downloads dependencies.

```bash
cd /Users/faysalzaman/Development/Projects/shaadi_studio
bash tool/setup.sh
puro flutter run
```

Choose an Android emulator or connect an Android phone with USB debugging enabled before running the final command. The same folder can be opened in Android Studio. The project's Flutter SDK is selected through Puro. If your IDE asks for a path, the default is `~/.puro/envs/shaadi/flutter`.

The setup script creates a project-specific Puro environment called `shaadi` if needed. It pins Flutter 3.50.3, checks the dependency lockfile, generates translations, runs analysis and unit/widget tests, and builds a local debug APK. Then it opens Shorebird's own login flow for registration under your account. It never uploads a build or a patch.

To work without a Shorebird account first, run `bash tool/setup.sh --skip-shorebird`. You can rerun the full setup when ready. Running setup with a valid existing `shorebird.yaml` skips registration. If a previous registration was interrupted, check your Shorebird dashboard for an existing app before creating another.

## Try the first invitation

1. Choose Nikah, Mehndi, Wedding, Walima, Reception, Engagement, Haldi or Baraat.
2. Select one of six designs. Each design supports all eight occasions.
3. Enter the two names, date and time, and venue. The gallery examples are placeholders. The editor requires your details before export.
4. Choose card language and lettering under Card style. The invitation language is independent of the interface language. User-entered names, dates, locations and messages are kept as typed.
5. Optionally add a QR code. It contains a Google Maps search for your venue. Scan and check the destination before sending.
6. Tap Preview to save and inspect the result. Save the PNG or PDF to a location you choose, or share the PNG with any compatible app. WhatsApp appears when installed and available as a share target.
7. Use My cards to reopen a draft, make a copy for another event or delete a card. Save also accepts unfinished invitations.

Drafts live in private Android app preferences. Clearing app storage or uninstalling deletes them. Export files you want to keep first. Shared PNGs use a private cache with temporary read access. Old cached exports are cleared on a later launch or share. No server receives the draft. Scanning the QR sends the venue search to Google Maps on the scanner's device.

## Development

| Area | Implementation |
| --- | --- |
| Android identity | `com.sairatec.shaadistudio` for namespace, application ID and Kotlin package |
| SDK | Flutter 3.50.3, Dart 3.14.3, Android API 24 or newer |
| State and persistence | Flutter Riverpod 3.5.0, providers and notifier in `lib/core/store.dart` |
| Languages | English, Urdu, Hindi and Arabic. ARB sources in `lib/l10n` and generated delegates in `lib/l10n/generated` |
| Templates | CustomPainter artwork and a fixed 5 × 7 layout in `lib/features/invitation` |
| Editing | Gallery and form in `lib/features/gallery` and `lib/features/editor` |
| Output | 1500 × 2100 target PNG and a one-page 5 × 7 inch image-based PDF |
| Native integration | Kotlin in `android/app/src/main/kotlin/com/sairatec/shaadistudio/MainActivity.kt` handles app preferences, document saving and file sharing |
| Typography | Bundled DM Sans, Fraunces, Great Vibes, Noto Naskh Arabic and Noto Sans Devanagari with their licenses under `assets/fonts` |

Play Store graphics and launcher icons are generated into `store/` and `android/app/src/main/res` by `puro flutter test tool/store_assets_test.dart`. See [store/README.md](store/README.md).

After editing ARB files, run the localization generator. The optional render check writes sample cards and screenshots to `build/screens`.

```bash
puro flutter gen-l10n
puro flutter analyze
puro flutter test
puro flutter test tool/render_test.dart
```

See [MILESTONES.md](MILESTONES.md) for completed milestones, Android device checks, signing and release steps. The native bridge is Android-only.
# shadi-studio
