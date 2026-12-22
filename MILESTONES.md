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

## M4 · Shorebird and internal testing — signed, first release pending

- Puro environment `shaadi` on Flutter 3.50.3. Analyzer clean, 10 tests passed, and a debug APK built.
- Registered with Shorebird as "Shaadi Wedding Card Maker" (app ID `c1f74c11-0b6c-4b23-80fd-9c3b78cc1bd4`). `shorebird.yaml` is listed under Flutter assets and `shorebird doctor` reports no issues.
- The upload key is `android/upload-keystore.jks`, with alias `upload` and SHA-256 fingerprint `48:62:D8:CD:A4:9C:8B:E8:1A:CB:C3:C9:91:9C:87:9F:87:C9:28:EF:8C:09:DE:E8:DC:03:18:1A:89:EC:81:6D`. `android/key.properties` points to it. Both files are excluded from version control. Back up both files somewhere safe and private. The password is short and easy to guess, so do not share the keystore. If the key is lost or leaked, the upload key can be reset through Play Console support when Play App Signing is on.
- A signed release bundle built locally (`puro flutter build appbundle --release`).
- **App icon:** a cream invitation with a gold arch and a wax seal, on wine. It has adaptive layers, a monochrome layer for themed icons on Android 13 and later, and flat and round icons for Android 7. The launch screen now uses the app's paper colour.
- **Store graphics** are in `store/`: the 512 × 512 Play icon, the 1024 × 500 feature graphic, and five 1080 × 1920 phone screenshots each in English, Urdu, Hindi and Arabic. See `store/README.md` for which file goes in which Play Console field. `tool/store_assets_test.dart` regenerates them.
- **Privacy policy:** live at https://faysalzaman.github.io/shaadi-studio-legal/privacy/, published with GitHub Pages from the public repo `faysalzaman/shaadi-studio-legal`. The source is `store/privacy/index.html`. The app links to it from the About sheet on the home screen, next to Contact us (faysalzuman00@gmail.com) and Licences.
- **Play Console:** `store/PLAY_CONSOLE.md` has every answer and text field: the listing in four languages, Data safety, content rating, target audience, release notes and the release steps.
- **Store updates:** at each launch the app asks the store whether a newer version exists. If one does, it shows an "Update available" dialog in the app's language, with Update and Later.
  - On Android, Update opens Google Play's own full-screen update, using the Play In-App Updates library (`com.google.android.play:app-update` 2.1.0). If that isn't possible, it opens the Play listing. An update interrupted by leaving the app resumes when the app comes back.
  - This works only for copies installed from Play, including the internal testing track. Debug and sideloaded installs never see the dialog.
  - The check goes through the Play Store app on the phone, so the app sends nothing over the internet for it and the Data safety answers stay the same. The privacy policy says this.
  - Shorebird patches are separate: they still download by themselves and apply on the next restart.
- Still to do: create the app in Play Console, run the first `shorebird release android`, then upload its bundle and the store graphics to the internal testing track.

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
- **Tests:** analyzer clean and 16 tests passed. The real-font render, the debug APK and the signed release bundle also built.
- **Background removal:** fully on the device. It uses the MediaPipe Selfie Segmenter model (`assets/models/selfie_segmenter.tflite`, 250 KB, Apache 2.0) run with Google's LiteRT interpreter (`com.google.ai.edge.litert:litert` 2.5.0, Apache 2.0, supports Android 7). Both licences are listed on the app's licences page. It replaced MediaPipe Tasks, which sends usage statistics to Google; LiteRT sends nothing. On the sample portrait its cut-out matched MediaPipe's to 0.991 IoU. LiteRT adds about 6 MB per architecture, and the signed bundle fell from 85.6 MB to 65.5 MB. Its native libraries meet Play's 16 KB page-size requirement. "Remove background" saves a transparent copy, shown on a tint of the design's colours, and "Restore background" undoes it during the same edit. The model is made for people close to the camera, so distant group shots may lose detail.
- **On-device test:** `puro flutter test integration_test/background_test.dart` runs the real model on a connected Android device or emulator, and passed on a Pixel 8 Pro emulator. It downloads MediaPipe's sample portrait unless `files/photos/test-portrait.jpg` already exists in the app's storage.
- **Smoothness:** card previews were drawn live. Every frame of a scroll redrew every visible card's hundreds of curves and lines of text, and Android's renderer keeps no copy between frames.
  - The home screen built all 19 previews at launch. Its rows are now built only as they scroll into view.
  - Each preview, on the home screen, in My cards and in the editor's design picker, is drawn once into a picture and reused (`lib/core/snapshot.dart`). Pictures are taken at the screen's density, so they look the same as before. At most 30 are kept, and they are freed when the phone is low on memory.
  - In the editor, typing updates the large preview at once; the 18 design thumbnails follow when typing pauses for 0.6 seconds.
  - Tests check that no card is drawn live after the first frame and that a keystroke redraws only the preview.
  - To measure frame times on a phone, run `integration_test/home_perf_test.dart` as described in `test_driver/perf_driver.dart`. The emulator on this 8 GB Mac is too slow to give meaningful numbers.
- **Not done yet:** Animated or video invitations, more design batches toward 50, and any AdMob decision come later. New designs and Dart-only changes can ship as Shorebird patches. The photo, folder and background features changed native Android code, so they need a new Play release.

### M5 device checklist

- [ ] Add a photo through the system photo picker and also through the fallback picker on an Android 12 or earlier device. Check a portrait photo taken on the phone appears upright.
- [ ] Remove the background from a couple photo and a group photo, then restore it. Check the edges on the exported PNG, and try a photo with nobody in it.
- [ ] Install the Play build and remove a background once. This confirms that R8 shrinking kept the LiteRT classes.
- [ ] Upload a second build with a higher version code to internal testing, open the first one, and check that the update dialog appears and Update installs it.
- [ ] Remove a photo, and delete a card with a photo and its copy. Restart and confirm the remaining card keeps its photo.
- [ ] Enter 20 guest names, personalise for one and share it. Then save a card for each guest into a new folder and confirm the files and their order.
- [ ] Cancel the folder picker and the photo picker once each. Check that Urdu and Arabic guest names read correctly on the card.
- [ ] Ask a native reader to check the new design names and guest lines in Urdu, Hindi and Arabic.

## M6 · iOS — bridge implemented, device test pending

The Dart app is shared. iOS has its own native bridge for the same channel, `com.sairatec.shaadistudio/files`, in `ios/Runner/AppDelegate.swift`, `StudioFiles.swift` and `StudioPhotos.swift`. It adds no plugin, pod or package.

- **Storage:** cards, language and photos are kept in the app's Application Support folder. Photos are in its `photos` subfolder. Cards store only file names, because iOS changes the container path between installs.
- **Photos:** picked with `PHPickerViewController`, which needs no photo-library permission. Each photo is imported as an upright sRGB JPEG of at most 1600 pixels.
- **Save, share and folders:**
  - Save opens the Files export dialog. Share opens the share sheet.
  - "Save a card for each guest" writes into a folder picked in Files. It never replaces a file; it adds " (1)" to a duplicate name, as Android does.
- **Links:** the privacy policy and contact links open in Safari or Mail.
- **Background removal:** Apple's on-device Vision person segmentation at the accurate quality level. It is not the bundled LiteRT model, because Vision ships with iOS and needs no dependency. The edge smoothing and the 1% "no person" rule are the same as on Android.
  - On the sample portrait, run on a Mac, its cut-out matched Android's LiteRT result to 0.986 IoU.
  - Simulators cannot run Vision's segmentation ("Could not create inference context"). There, "Remove background" shows the app's error message; it needs a real iPhone or iPad.
- **Icon and launch screen:**
  - A single 1024 app icon with no alpha, plus iOS 18 dark and tinted variants.
  - The launch screen shows the icon on the app's paper colour.
  - `tool/store_assets_test.dart` generates them all; the 14 old sized icons were removed.
- **Store updates:** iOS has no in-app update API. The app asks Apple's public App Store lookup for this bundle ID in the phone's region. It offers an update only when the store version is newer and installs on the phone's iOS version. Update opens the App Store page. Until the app is in the App Store, the lookup finds nothing and no dialog appears.
- **Info.plist:** `ITSAppUsesNonExemptEncryption` is false, so App Store Connect does not ask about export compliance on each upload.
- **Tests:**
  - 7 Swift tests in `ios/RunnerTests` (storage, export staging, folder saving, photo import, the no-person case, App Store version checks) pass on the iPhone 17 Pro simulator.
  - The app builds, installs and opens on the simulator.

### M6 still to do

- [ ] Run on a real iPhone. This needs an Apple developer team chosen under Signing & Capabilities in Xcode; the project has none set yet. Then check the photo picker, background removal (also `integration_test/background_test.dart`), save, share, the folder export and the links.
- [ ] Before an App Store release:
  - an Apple Developer Program membership and the app in App Store Connect;
  - a privacy manifest (`PrivacyInfo.xcprivacy`) and the App Privacy answers;
  - iPhone and iPad screenshots;
  - an iOS section in the privacy policy, including the App Store version check, a request to Apple;
  - `shorebird release ios` if iOS should get code-push patches.

## Play listing draft

**Shaadi Wedding Card Maker**

Create wedding, Nikah and Mehndi invites in four languages. Save PNGs or PDFs.

The Android ID and title have not been reserved. Search ranking and title availability have not been tested.
