import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaadi_studio/core/store.dart';
import 'package:shaadi_studio/features/editor/preview.dart';
import 'package:shaadi_studio/features/invitation/model.dart';
import 'package:shaadi_studio/features/invitation/card.dart';
import 'package:shaadi_studio/main.dart';

import '../test/studio_test.dart' show MemoryStore;

void main() {
  testWidgets('Render real-font studio previews and 5 by 7 inch PDF', (
    tester,
  ) async {
    final view = tester.view;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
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
      await Directory('build/screens').create(recursive: true);
    });
    final key = GlobalKey();
    Future<void> capture(
      String name, {
      double ratio = 2,
      bool export = false,
    }) async {
      await tester.pumpAndSettle();
      final render =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: ratio);
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!
            .buffer
            .asUint8List();
        image.dispose();
        await File('build/screens/$name.png').writeAsBytes(bytes);
        if (export) {
          final pdf = await invitationPdf(bytes);
          expect(pdf.length, greaterThan(5000));
          await File('build/screens/$name.pdf').writeAsBytes(pdf);
        }
      });
    }

    for (final lang in ['en', 'ur', 'hi', 'ar']) {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ProviderScope(
            key: ValueKey(lang),
            overrides: [
              initialProvider.overrideWithValue(LibraryState(language: lang)),
            ],
            child: const StudioApp(),
          ),
        ),
      );
      await capture('home-$lang');
      if (lang == 'en') {
        await tester.tap(find.byKey(const Key('create')));
        await capture('editor');
      }
    }
    const invite = Invitation(
      id: 'sample',
      language: 'en',
      design: Design.midnight,
      occasion: Occasion.nikah,
      first: 'Aisha',
      second: 'Zayn',
      date: '18 April 2027 · 7 PM',
      venue: 'Rosewood Gardens, Lahore',
      qr: true,
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          key: const ValueKey('preview-app'),
          overrides: [
            storeProvider.overrideWithValue(MemoryStore()),
            initialProvider.overrideWithValue(
              const LibraryState(language: 'en', cards: [invite]),
            ),
          ],
          child: const StudioApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('My cards'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aisha & Zayn'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('preview')));
    await capture('preview');
    expect(find.byType(Preview), findsOneWidget);
    view.physicalSize = const Size(400, 560);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: const ProviderScope(child: InvitationCard(invite)),
        ),
      ),
    );
    await capture('card', ratio: 3.75, export: true);
    // Compose three actual screen renders in a single developer preview.
    await tester.runAsync(() async {
      final frames = <ui.Image>[];
      for (final name in ['home-en', 'home-ur', 'preview']) {
        final codec = await ui.instantiateImageCodec(
          await File('build/screens/$name.png').readAsBytes(),
        );
        frames.add((await codec.getNextFrame()).image);
        codec.dispose();
      }
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(1.55);
      canvas.drawColor(const Color(0xffeddfd7), BlendMode.src);
      for (int i = 0; i < 3; i++) {
        final r = Rect.fromLTWH(32.0 + i * 422, 32, 390, 844);
        final outline = RRect.fromRectAndRadius(r, const Radius.circular(30));
        canvas.drawShadow(
          Path()..addRRect(outline),
          const Color(0x66320b16),
          8,
          true,
        );
        canvas.save();
        canvas.clipRRect(outline, doAntiAlias: true);
        canvas.drawImageRect(
          frames[i],
          const Rect.fromLTWH(0, 0, 780, 1688),
          r,
          Paint()..filterQuality = FilterQuality.high,
        );
        canvas.restore();
        frames[i].dispose();
      }
      final pic = recorder.endRecording();
      final image = await pic.toImage(2012, 1407);
      await File('build/screens/studio.png').writeAsBytes(
        (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer
            .asUint8List(),
      );
      image.dispose();
      pic.dispose();
    });
  });
}
