# Milestones

## M1 · Foundation — complete

- Flutter 3.50.3 managed with Puro, Material UI and Riverpod.
- Android application ID `com.sairatec.shaadistudio`. Confirm it is available in your Play Console before publishing the first build.
- English, Urdu, Hindi and Arabic with saved language choice and right-to-left layout.
- No ads, in-app purchases or account requirement.

## M2 · Invitation designer — complete

- Six illustrated designs across eight occasions, with a live preview.
- Names, editable date and time, venue, message, lettering and card language.
- Create, update, duplicate and delete local drafts. A failed load protects existing data from being overwritten.

## M3 · Export and test — implemented

- PNG, 5 × 7 inch PDF, optional map QR and Android sharing through FileProvider.
- Analyzer, 10 unit and widget tests, and a separate real-font render and PDF check passed in the build workspace.
- An Android debug APK was built. The reference render contains a QR verified against the sample venue. Native Android interactions still need the checks below.

### Device acceptance checklist

- [ ] Check the form and keyboard on a small Android phone with a long name and a two-line address.
- [ ] Open each language. Switch to Urdu, restart and confirm the choice persists. Check mixed-script names with a native reader.
- [ ] Save an unfinished draft, restart, edit it and make a copy. Confirm the original remains unchanged.
- [ ] Export both formats, cancel the Android save dialog once, then retry. Open the files outside the app and check the printed size.
- [ ] Share with a test contact through the Android chooser. Scan an exported QR with a second device and confirm the venue.
- [ ] Check creation and draft editing in airplane mode. Maps and sending through another app may require a connection.

## M4 · Shorebird and internal testing — registered, signing and release pending

- Puro environment `shaadi` on Flutter 3.50.3. Analyzer clean, 10 tests passed, and a debug APK built.
- Registered with Shorebird as "Shaadi Wedding Card Maker" (app ID `c1f74c11-0b6c-4b23-80fd-9c3b78cc1bd4`). `shorebird.yaml` is listed under Flutter assets and `shorebird doctor` reports no issues.
- Still to do: create the upload key and `android/key.properties`, then run the first `shorebird release android`.

The app is new. Run `bash tool/setup.sh` on your Mac to register with your account. The script runs `shorebird login` and `shorebird init --display-name 'Shaadi Wedding Card Maker'`. It does not force reinitialization.

Check the intended organization in the Shorebird console. Commit the generated `shorebird.yaml` and the matching asset entry in `pubspec.yaml` with the source. Credentials stay outside the project. A standard Flutter debug build does not receive Shorebird patches.

For Play distribution, configure an upload key following the [Flutter signing guide](https://docs.flutter.dev/deployment/android#sign-the-app). The release build reads a private file named `android/key.properties`. Set the four fields below using your own upload key.

```properties
storeFile=/absolute/private/path/upload-keystore.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=YOUR_ALIAS
keyPassword=YOUR_KEY_PASSWORD
```

Keep key files and passwords out of source control. Without the private configuration the release output is unsigned. The separately supplied test APK uses a temporary test signature. A local debug build uses your Mac's debug key, so uninstall the test APK first if the signatures differ. Uninstalling clears drafts.

Only when you intend to create a release on your account, run the following from the project root.

```bash
shorebird release android --flutter-version=3.50.3
```

The command creates a Shorebird release and produces a bundle for the Play internal testing track. Check the bundle path printed by the CLI. Test the Play-installed build before wider distribution. The app has not been uploaded to either service.

For a future eligible Dart fix, select the exact released version and review the changes before issuing a patch. Use a new Play release for native Android, plugin, resource or bundled font changes. Consult [Shorebird's Android release guide](https://docs.shorebird.dev/flutter-concepts/releasing-flutter-apps/android/).

## M5 · Expansion — batch 1 implemented

The plan was to first check whether people finish and share invitations. The app has no analytics, so that check depends on internal-testing feedback and Play Console numbers.

- **Designs:** 18, up from 6. The six new ornament styles are jaali lattice, mandala, marigold garlands, henna paisley, eight-pointed stars and minimal, each in two colour schemes. Each design lists the occasions it suits, and the gallery and editor show those first. The original six designs and existing drafts are unchanged. Run `puro flutter test tool/design_sheet_test.dart` to render every design to `build/screens/designs-en.png` and `designs-ur.png`.
- **Couple photo:** optional. It is shown in a round frame at the top of the card and picked with the Android photo picker, which needs no storage permission. The app saves an upright copy of at most 1600 pixels in its private files. Deleting a card removes its photo unless a copy of the card still uses it, and photos that no card uses are removed at the next launch.
- **Guest batches:** each card can hold up to 200 guest names, one per line. The preview can personalise the card for one guest ("Dear Khan family") before sharing or saving. "Save a card for each guest" writes one numbered PNG per guest into a folder the person picks.
- **Tests:** analyzer clean and 16 tests passed. The real-font render and the debug APK build also passed.
- **Not done yet:** background removal needs an on-device ML model, which adds app size and a Google Play services dependency, so it waits for a decision. Animated or video invitations, more design batches toward 50, and any AdMob decision come later. New designs and Dart-only changes can ship as Shorebird patches. The photo and folder features changed native Android code, so they need a new Play release.

### M5 device checklist

- [ ] Add a photo through the system photo picker and also through the fallback picker on an Android 12 or earlier device. Check a portrait photo taken on the phone appears upright.
- [ ] Remove a photo, and delete a card with a photo and its copy. Restart and confirm the remaining card keeps its photo.
- [ ] Enter 20 guest names, personalise for one and share it. Then save a card for each guest into a new folder and confirm the files and their order.
- [ ] Cancel the folder picker and the photo picker once each. Check that Urdu and Arabic guest names read correctly on the card.
- [ ] Ask a native reader to check the new design names and guest lines in Urdu, Hindi and Arabic.

## Play listing draft

**Shaadi Wedding Card Maker**

Create wedding, Nikah and Mehndi invites in four languages. Save PNGs or PDFs.

The Android ID and title have not been reserved. Search ranking and title availability have not been tested.
