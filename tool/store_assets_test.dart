// Generates the launcher icons and the Play Store listing graphics from the
// app's own fonts, artwork and screens.
//
//   puro flutter test tool/store_assets_test.dart
//
// Writes android/app/src/main/res/mipmap-*/ic_launcher*.png, the iOS app
// icon and launch image in ios/Runner/Assets.xcassets, and store/.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaadi_studio/core/store.dart';
import 'package:shaadi_studio/features/invitation/art.dart';
import 'package:shaadi_studio/features/invitation/card.dart';
import 'package:shaadi_studio/features/invitation/model.dart';
import 'package:shaadi_studio/l10n/generated/strings.dart';
import 'package:shaadi_studio/main.dart';

import '../test/studio_test.dart' show MemoryStore;
import 'store/icon_art.dart';

const res = 'android/app/src/main/res';

/// Sample content and screenshot captions for one listing language.
class Listing {
  const Listing(this.card, this.captions);
  final Invitation card;
  final List<(String, String)> captions;
}

const listings = {
  'en': Listing(
    Invitation(
      id: 'sample',
      language: 'en',
      design: Design.jaaliSandstone,
      occasion: Occasion.wedding,
      first: 'Aisha',
      second: 'Zayn',
      date: '18 April 2027 · 7 PM',
      venue: 'Rosewood Gardens, Lahore',
      qr: true,
      guests: ['Khan family', 'Ahmed family', 'Sara & Ali'],
    ),
    [
      ('Wedding cards in minutes', 'Invitations for every celebration'),
      ('Designs for every occasion', 'Mehndi, Nikah, Haldi, Baraat and more'),
      (
        'Add names, date and venue',
        'Drafts stay on your phone. No account needed.',
      ),
      ('Pick the look you love', 'Jaali, mandala, marigold, paisley and more'),
      ('A card for every guest', 'Save as PNG or PDF and share instantly'),
    ],
  ),
  'ur': Listing(
    Invitation(
      id: 'sample',
      language: 'ur',
      design: Design.jaaliEmerald,
      occasion: Occasion.nikah,
      lettering: Lettering.classic,
      first: 'عائشہ',
      second: 'زین',
      date: '۱۸ اپریل ۲۰۲۷، شام ۷ بجے',
      venue: 'روز وڈ گارڈنز، لاہور',
      qr: true,
      guests: ['خان فیملی', 'احمد فیملی', 'سارہ اور علی'],
    ),
    [
      ('شادی کارڈ، منٹوں میں تیار', 'ہر تقریب کے لیے دعوت نامے'),
      ('مہندی، نکاح، ہلدی اور مزید کے ڈیزائن', '۱۸ ڈیزائن، ہر تقریب کے مطابق'),
      (
        'نام، تاریخ اور جگہ لکھیں',
        'ڈرافٹ آپ کے فون پر رہتے ہیں۔ اکاؤنٹ کی ضرورت نہیں۔',
      ),
      ('اپنی پسند کا انداز چنیں', 'جالی، منڈلا، گیندے، کیری اور بہت کچھ'),
      (
        'ہر مہمان کے لیے الگ کارڈ',
        'PNG یا PDF میں محفوظ کریں اور فوراً شیئر کریں',
      ),
    ],
  ),
  'hi': Listing(
    Invitation(
      id: 'sample',
      language: 'hi',
      design: Design.mandalaSaffron,
      occasion: Occasion.wedding,
      lettering: Lettering.classic,
      first: 'मीरा',
      second: 'आरव',
      date: '18 अप्रैल 2027 · शाम 7 बजे',
      venue: 'रोज़वुड गार्डन्स, जयपुर',
      qr: true,
      guests: ['शर्मा परिवार', 'वर्मा परिवार', 'रिया और कबीर'],
    ),
    [
      ('शादी के कार्ड, मिनटों में तैयार', 'हर समारोह के लिए निमंत्रण'),
      (
        'मेहंदी, निकाह, हल्दी और भी डिज़ाइन',
        '18 डिज़ाइन, हर अवसर के लिए सुझाए गए',
      ),
      (
        'नाम, तारीख़ और जगह लिखें',
        'ड्राफ़्ट आपके फ़ोन पर रहते हैं। अकाउंट की ज़रूरत नहीं।',
      ),
      ('अपनी पसंद का अंदाज़ चुनें', 'जाली, मंडला, गेंदा, कैरी और भी बहुत कुछ'),
      (
        'हर मेहमान के लिए अलग कार्ड',
        'PNG या PDF में सेव करें और तुरंत शेयर करें',
      ),
    ],
  ),
  'ar': Listing(
    Invitation(
      id: 'sample',
      language: 'ar',
      design: Design.starEmerald,
      occasion: Occasion.nikah,
      lettering: Lettering.classic,
      first: 'ليلى',
      second: 'عمر',
      date: '١٨ أبريل ٢٠٢٧، الساعة ٧ مساءً',
      venue: 'حدائق الورد، دبي',
      qr: true,
      guests: ['عائلة خان', 'عائلة أحمد', 'سارة وعلي'],
    ),
    [
      ('بطاقات زفاف جاهزة في دقائق', 'دعوات لكل مناسبة'),
      ('تصاميم للحناء والنكاح والهلدي وغيرها', '18 تصميمًا مقترحًا لكل مناسبة'),
      ('أضف الأسماء والتاريخ والمكان', 'تبقى المسودات على هاتفك دون حساب'),
      ('اختر الطابع الذي تحبه', 'جالي وماندالا وقطيفة وبيزلي وغيرها'),
      ('بطاقة خاصة لكل ضيف', 'احفظها بصيغة PNG أو PDF وشاركها فورًا'),
    ],
  ),
};

Future<ui.Image> draw(int width, int height, void Function(Canvas) paint) {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder));
  final picture = recorder.endRecording();
  return picture.toImage(width, height).whenComplete(picture.dispose);
}

Future<void> savePng(String path, ui.Image image) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  await File(path).create(recursive: true);
  await File(path).writeAsBytes(data!.buffer.asUint8List());
}

/// Play wants screenshots and the feature graphic as 24-bit PNG, without an
/// alpha channel, so this writes RGB rows directly.
Future<void> saveRgbPng(String path, ui.Image image) async {
  final rgba = (await image.toByteData())!;
  final w = image.width, h = image.height;
  final raw = Uint8List(h * (w * 3 + 1));
  var o = 0;
  for (var y = 0; y < h; y++) {
    raw[o++] = 0;
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      raw[o++] = rgba.getUint8(i);
      raw[o++] = rgba.getUint8(i + 1);
      raw[o++] = rgba.getUint8(i + 2);
    }
  }
  final out = BytesBuilder()
    ..add([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
  void chunk(String type, List<int> body) {
    final typed = [...ascii.encode(type), ...body];
    out
      ..add((ByteData(4)..setUint32(0, body.length)).buffer.asUint8List())
      ..add(typed)
      ..add((ByteData(4)..setUint32(0, crc32(typed))).buffer.asUint8List());
  }

  chunk(
    'IHDR',
    (ByteData(13)
          ..setUint32(0, w)
          ..setUint32(4, h)
          ..setUint8(8, 8)
          ..setUint8(9, 2))
        .buffer
        .asUint8List(),
  );
  chunk('IDAT', ZLibEncoder(level: 7).convert(raw));
  chunk('IEND', const []);
  await File(path).create(recursive: true);
  await File(path).writeAsBytes(out.takeBytes());
}

final _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = c & 1 != 0 ? 0xedb88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});
int crc32(List<int> bytes) {
  var c = 0xffffffff;
  for (final b in bytes) {
    c = _crcTable[(c ^ b) & 0xff] ^ (c >> 8);
  }
  return c ^ 0xffffffff;
}

Future<void> launcherIcons() async {
  const densities = {
    'mdpi': 1.0,
    'hdpi': 1.5,
    'xhdpi': 2.0,
    'xxhdpi': 3.0,
    'xxxhdpi': 4.0,
  };
  for (final MapEntry(key: bucket, value: f) in densities.entries) {
    final dir = '$res/mipmap-$bucket';
    final layer = (108 * f).round();
    Future<void> layered(String name, void Function(Canvas) paint) async {
      final image = await draw(layer, layer, (c) {
        c.scale(layer / 108);
        paint(c);
      });
      await savePng('$dir/$name.png', image);
      image.dispose();
    }

    await layered('ic_launcher_background', IconArt.background);
    await layered('ic_launcher_foreground', IconArt.foreground);
    await layered(
      'ic_launcher_monochrome',
      (c) => IconArt.foreground(c, mono: true),
    );
    // Android 7 launchers use these flat icons.
    final legacy = (48 * f).round().toDouble();
    for (final round in [false, true]) {
      final image = await draw(legacy.toInt(), legacy.toInt(), (c) {
        final box = Rect.fromLTWH(0, 0, legacy, legacy).deflate(legacy / 24);
        c.clipPath(
          round
              ? (Path()..addOval(box))
              : (Path()..addRRect(
                  RRect.fromRectAndRadius(box, Radius.circular(legacy * .2)),
                )),
        );
        c.translate(box.left, box.top);
        IconArt.composite(c, box.width);
      });
      await savePng(
        '$dir/${round ? 'ic_launcher_round' : 'ic_launcher'}.png',
        image,
      );
      image.dispose();
    }
  }
  // Play crops its own rounded corners, so the store icon is square.
  for (final size in [512, 1024]) {
    final image = await draw(
      size,
      size,
      (c) => IconArt.composite(c, size.toDouble(), view: 84),
    );
    await savePng('store/icon/play-icon-$size.png', image);
    image.dispose();
  }
}

/// The iOS app icon, one 1024 image that iOS scales and masks itself. The
/// standard icon has no alpha, as App Store Connect requires. The dark and
/// tinted icons of iOS 18 leave the background clear for the system.
Future<void> iosIcons() async {
  const dir = 'ios/Runner/Assets.xcassets';
  void art(Canvas c, {required bool backdrop, bool mono = false}) {
    c.scale(1024 / 84);
    c.translate(-12, -12);
    if (backdrop) IconArt.background(c);
    IconArt.foreground(c, mono: mono);
  }

  final icons = {
    'Icon-App-1024x1024@1x.png': (Canvas c) => art(c, backdrop: true),
    'Icon-App-Dark-1024x1024@1x.png': (Canvas c) => art(c, backdrop: false),
    'Icon-App-Tinted-1024x1024@1x.png': (Canvas c) =>
        art(c, backdrop: false, mono: true),
  };
  for (final MapEntry(key: name, value: paint) in icons.entries) {
    final image = await draw(1024, 1024, paint);
    final path = '$dir/AppIcon.appiconset/$name';
    await (name.contains('-Dark-') || name.contains('-Tinted-')
        ? savePng(path, image)
        : saveRgbPng(path, image));
    image.dispose();
  }
  // The launch screen shows the icon, 96 points wide, on the app's paper.
  for (final (scale, suffix) in [(1, ''), (2, '@2x'), (3, '@3x')]) {
    final size = 96.0 * scale;
    final image = await draw(size.toInt(), size.toInt(), (c) {
      c.clipRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size, size),
          Radius.circular(size * .225),
        ),
      );
      IconArt.composite(c, size, view: 84);
    });
    await savePng('$dir/LaunchImage.imageset/LaunchImage$suffix.png', image);
    image.dispose();
  }
}

void backdrop(Canvas c, Size size) {
  final area = Offset.zero & size;
  c.drawRect(
    area,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff5c1128), Color(0xff801f3c), Color(0xffa13a4f)],
      ).createShader(area),
  );
  for (final (at, r) in [
    (Offset(size.width * .92, size.height * .12), size.shortestSide * .26),
    (Offset(size.width * .05, size.height * .93), size.shortestSide * .2),
  ]) {
    PaperArt.rosette(c, at, r, const Color(0x2ef2d18e));
    PaperArt.rosette(c, at, r * .62, const Color(0x1ef2d18e));
  }
}

/// One 1080 × 1920 listing screenshot: a caption above the app screen.
Future<ui.Image> frame(String lang, (String, String) caption, ui.Image screen) {
  const size = Size(1080, 1920);
  final direction = rtl(lang) ? TextDirection.rtl : TextDirection.ltr;
  TextPainter text(String value, double fontSize, Color color, String font) =>
      TextPainter(
        text: TextSpan(
          text: value,
          style: TextStyle(
            fontFamily: font,
            fontFamilyFallback: fallbacks,
            fontSize: fontSize,
            fontWeight: font == 'Fraunces' ? FontWeight.w500 : FontWeight.w500,
            color: color,
            height: 1.22,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: direction,
      )..layout(maxWidth: 940);
  final title = text(
    caption.$1,
    lang == 'en' ? 66 : 60,
    Colors.white,
    lang == 'en' ? 'Fraunces' : (lang == 'hi' ? 'Deva' : 'Naskh'),
  );
  final subtitle = text(
    caption.$2,
    36,
    const Color(0xffffdcae),
    lang == 'hi' ? 'Deva' : (lang == 'en' ? 'DM' : 'Naskh'),
  );
  return draw(1080, 1920, (c) {
    backdrop(c, size);
    var y = 120.0;
    title.paint(c, Offset((size.width - title.width) / 2, y));
    y += title.height + 22;
    subtitle.paint(c, Offset((size.width - subtitle.width) / 2, y));
    y = math.max(430, y + subtitle.height + 64);
    const width = 860.0;
    final height = width * screen.height / screen.width;
    final screenBox = Rect.fromLTWH((1080 - width) / 2, y, width, height);
    final bezel = RRect.fromRectAndRadius(
      screenBox.inflate(16),
      const Radius.circular(74),
    );
    c.drawShadow(Path()..addRRect(bezel), const Color(0xff1a0309), 26, true);
    c.drawRRect(bezel, Paint()..color = const Color(0xff1d0d14));
    c.save();
    c.clipRRect(
      RRect.fromRectAndRadius(screenBox, const Radius.circular(58)),
      doAntiAlias: true,
    );
    c.drawImageRect(
      screen,
      Offset.zero & Size(screen.width.toDouble(), screen.height.toDouble()),
      screenBox,
      Paint()..filterQuality = FilterQuality.high,
    );
    c.restore();
  });
}

void main() {
  testWidgets('Generate launcher icons and Play Store graphics', (
    tester,
  ) async {
    final view = tester.view;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);
    await tester.runAsync(() async {
      final manifest =
          jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      for (final item in manifest) {
        final loader = FontLoader(item['family']);
        loader.addFont(rootBundle.load(item['fonts'][0]['asset']));
        await loader.load();
      }
      await launcherIcons();
      await iosIcons();
    });

    // Feature graphic.
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(1024, 500);
    final key = GlobalKey();
    const sample = Invitation(
      id: 'feature',
      language: 'en',
      first: 'Aisha',
      second: 'Zayn',
      date: '18 April 2027 · 7 PM',
      venue: 'Rosewood Gardens',
    );
    Widget tilted(Invitation card, double angle, double dx, double dy) =>
        Positioned(
          left: dx,
          top: dy,
          width: 196,
          child: Transform.rotate(
            angle: angle * math.pi / 180,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Color(0x66240510),
                    blurRadius: 22,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: InvitationCard(card, example: true),
            ),
          ),
        );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: key,
            child: Material(
              type: MaterialType.transparency,
              child: SizedBox(
                width: 1024,
                height: 500,
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(painter: _Backdrop()),
                    ),
                    tilted(
                      sample.copyWith(
                        design: Design.marigoldHaldi,
                        occasion: Occasion.haldi,
                      ),
                      -11,
                      566,
                      122,
                    ),
                    tilted(
                      sample.copyWith(
                        design: Design.starEmerald,
                        occasion: Occasion.nikah,
                      ),
                      11,
                      770,
                      122,
                    ),
                    tilted(
                      sample.copyWith(design: Design.jaaliSandstone),
                      0,
                      668,
                      96,
                    ),
                    Positioned(
                      left: 64,
                      top: 0,
                      bottom: 0,
                      width: 500,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: const SizedBox.square(
                              dimension: 88,
                              child: CustomPaint(painter: _Icon()),
                            ),
                          ),
                          const SizedBox(height: 26),
                          const Text(
                            'Shaadi Wedding\nCard Maker',
                            style: TextStyle(
                              fontFamily: 'Fraunces',
                              fontSize: 52,
                              height: 1.08,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -.6,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Wedding, Nikah and Mehndi invitations in English, '
                            'Urdu, Hindi and Arabic',
                            style: TextStyle(
                              fontFamily: 'DM',
                              fontSize: 22,
                              height: 1.35,
                              color: Color(0xffffdcae),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final render =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await render.toImage();
      await saveRgbPng('store/feature-graphic-1024x500.png', image);
      image.dispose();
    });

    // Phone screenshots, one set per listing language.
    // Render at the capture density: the home screen keeps its cards as
    // pictures taken at the screen's density, which must match.
    const density = 860 / 390;
    view.devicePixelRatio = density;
    view.physicalSize = const Size(390, 844) * density;
    final screen = GlobalKey();
    for (final MapEntry(key: lang, value: listing) in listings.entries) {
      final s = lookupStrings(Locale(lang));
      final shots = <ui.Image>[];
      Future<void> shoot() async {
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final render =
              screen.currentContext!.findRenderObject()
                  as RenderRepaintBoundary;
          shots.add(await render.toImage(pixelRatio: density));
        });
      }

      await tester.pumpWidget(
        RepaintBoundary(
          key: screen,
          child: ProviderScope(
            key: ValueKey(lang),
            overrides: [
              storeProvider.overrideWithValue(MemoryStore()),
              initialProvider.overrideWithValue(
                LibraryState(language: lang, cards: [listing.card]),
              ),
            ],
            child: const StudioApp(),
          ),
        ),
      );
      await shoot();
      await tester.tap(find.text(s.mehndi).first);
      await tester.pumpAndSettle();
      // Scroll the occasion chips up to just below the app bar.
      final chips = tester.getTopLeft(find.byType(ChoiceChip).first).dy;
      final bar = tester.getBottomLeft(find.byType(AppBar)).dy;
      await tester.drag(
        find.byType(CustomScrollView).first,
        Offset(0, bar + 8 - chips),
      );
      await shoot();
      await tester.tap(find.text(s.drafts).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(listing.card.names));
      await shoot();
      await tester.ensureVisible(find.text(s.collection));
      await shoot();
      await tester.tap(find.byKey(const Key('preview')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(ChoiceChip, listing.card.guests.first),
      );
      await shoot();
      await tester.runAsync(() async {
        const names = ['home', 'occasions', 'details', 'designs', 'guests'];
        for (final (i, shot) in shots.indexed) {
          final image = await frame(lang, listing.captions[i], shot);
          await saveRgbPng(
            'store/screenshots/$lang/${i + 1}-${names[i]}.png',
            image,
          );
          image.dispose();
          shot.dispose();
        }
      });
    }
  });
}

class _Backdrop extends CustomPainter {
  const _Backdrop();
  @override
  void paint(Canvas c, Size size) => backdrop(c, size);
  @override
  bool shouldRepaint(_Backdrop old) => false;
}

class _Icon extends CustomPainter {
  const _Icon();
  @override
  void paint(Canvas c, Size size) => IconArt.composite(c, size.width, view: 84);
  @override
  bool shouldRepaint(_Icon old) => false;
}
