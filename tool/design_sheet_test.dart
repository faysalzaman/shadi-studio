// Renders every design into build/screens/designs-<language>.png for review.
// Run with: puro flutter test tool/design_sheet_test.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaadi_studio/core/photos.dart';
import 'package:shaadi_studio/features/invitation/card.dart';
import 'package:shaadi_studio/features/invitation/model.dart';

void main() {
  testWidgets('Render the design sheet', (tester) async {
    const columns = 6, cell = 200.0;
    final rows = (Design.values.length / columns).ceil();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(columns * cell, rows * cell * 1.4);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() async {
      final manifest =
          jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      for (final item in manifest) {
        final loader = FontLoader(item['family']);
        loader.addFont(rootBundle.load(item['fonts'][0]['asset']));
        await loader.load();
      }
      await Directory('build/screens').create(recursive: true);
      // A stand-in couple photo: a warm gradient with two silhouettes.
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      const box = Rect.fromLTWH(0, 0, 300, 300);
      canvas.drawRect(
        box,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xfff6c28b), Color(0xffc0566b)],
          ).createShader(box),
      );
      for (final x in [115.0, 185.0]) {
        final paint = Paint()..color = const Color(0xff3b1d2a);
        canvas.drawCircle(Offset(x, 120), 32, paint);
        canvas.drawOval(Rect.fromLTWH(x - 55, 160, 110, 180), paint);
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(300, 300);
      await File('build/screens/sample-photo.png').writeAsBytes(
        (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer
            .asUint8List(),
      );
      image.dispose();
      picture.dispose();
    });
    final photos = PhotoStore(Directory('build/screens').absolute.path);
    // Decode the photo outside the fake test clock, so the cards find it in
    // the image cache instead of waiting on a file read that never finishes.
    await tester.runAsync(() async {
      final done = Completer<void>();
      final stream = photoImage(photos.file('sample-photo.png')!)
          .resolve(ImageConfiguration.empty);
      final listener = ImageStreamListener(
        (_, _) => done.complete(),
        onError: (e, _) => done.completeError(e),
      );
      stream.addListener(listener);
      await done.future;
      // Keep the listener so the cache holds the decoded image.
    });
    for (final lang in ['en', 'ur']) {
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(lang),
          overrides: [photoStoreProvider.overrideWithValue(photos)],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: key,
              child: Wrap(
                children: [
                  for (final (i, d) in Design.values.indexed)
                    SizedBox(
                      width: cell,
                      child: InvitationCard(
                        Invitation(
                          id: 'sheet',
                          language: lang,
                          design: d,
                          occasion: Occasion.values[i % Occasion.values.length],
                          qr: i.isOdd,
                          venue: i.isOdd ? 'Rosewood Gardens, Lahore' : '',
                          photo: i % 4 == 1 ? 'sample-photo.png' : null,
                        ),
                        example: true,
                        guest: i % 3 == 0 ? 'Khan family' : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final render =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 2);
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!
            .buffer
            .asUint8List();
        image.dispose();
        await File('build/screens/designs-$lang.png').writeAsBytes(bytes);
      });
    }
  });
}
