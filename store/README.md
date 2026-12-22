# Play Store graphics

For every other Play Console field, see [PLAY_CONSOLE.md](PLAY_CONSOLE.md). The privacy policy is at https://faysalzaman.github.io/shaadi-studio-legal/privacy/, and its source is [privacy/index.html](privacy/index.html).

All of these are generated from the app's own fonts, artwork and screens:

```bash
puro flutter test tool/store_assets_test.dart
```

The same command also rewrites the launcher icons in `android/app/src/main/res/mipmap-*`. Edit the icon in `tool/store/icon_art.dart`, and the captions and sample cards in `tool/store_assets_test.dart`.

| Play Console field | File | Format |
| --- | --- | --- |
| App icon | `icon/play-icon-512.png` | 512 × 512 PNG. Play rounds the corners itself. |
| Feature graphic | `feature-graphic-1024x500.png` | 1024 × 500, 24-bit PNG without alpha |
| Phone screenshots, English | `screenshots/en/1-home.png` to `5-guests.png` | 1080 × 1920, 24-bit PNG without alpha |
| Phone screenshots, Urdu | `screenshots/ur/` | same |
| Phone screenshots, Hindi | `screenshots/hi/` | same |
| Phone screenshots, Arabic | `screenshots/ar/` | same |

`icon/play-icon-1024.png` is a larger copy of the icon for a website or social media.

Upload each language's screenshots under that language's store listing. Add Urdu, Hindi and Arabic as translations in Play Console first.

The five screenshots, in order:

1. The home screen
2. Designs suggested for Mehndi
3. The event details form
4. All 18 designs in the editor
5. A card personalised for one guest, with save and share options

## Before you upload

- Ask a native reader to check the Urdu, Hindi and Arabic captions.
- There are no tablet screenshots yet. Play only needs them to list the app as made for tablets.
- The feature graphic is in English and is used for every language unless you upload a translated one.
- None of these files has been uploaded.
