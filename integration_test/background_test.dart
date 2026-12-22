// Runs background removal on a device: the bundled LiteRT model on Android,
// Apple's Vision on a real iPhone or iPad (simulators cannot run Vision's
// segmentation).
// Run with: puro flutter test integration_test/background_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaadi_studio/core/photos.dart';

Future<ui.Image> decode(File file) async {
  final codec = await ui.instantiateImageCodec(await file.readAsBytes());
  final frame = await codec.getNextFrame();
  codec.dispose();
  return frame.image;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Background removal keeps the person and clears the rest', (
    tester,
  ) async {
    final photos = await PhotoStore.open();
    // A public sample portrait from MediaPipe's test assets. Copy it in
    // first, with adb on Android, to run offline; otherwise it is downloaded.
    final portrait = photos.file('test-portrait.jpg')!;
    if (!portrait.existsSync()) {
      final request = await HttpClient().getUrl(
        Uri.https('storage.googleapis.com', '/mediapipe-assets/portrait.jpg'),
      );
      final response = await request.close();
      final bytes = await response.fold<List<int>>([], (a, b) => a..addAll(b));
      await portrait.writeAsBytes(bytes);
    }

    final name = await photos.removeBackground('test-portrait.jpg');
    expect(PhotoStore.isCutout(name), isTrue);
    debugPrint('CUTOUT $name');
    final image = await decode(photos.file(name)!);
    final data = (await image.toByteData())!;
    int alpha(double fx, double fy) {
      final x = (image.width * fx).floor(), y = (image.height * fy).floor();
      return data.getUint8((y * image.width + x) * 4 + 3);
    }

    // Curtains and flags in the corners go; the face and suit stay.
    expect(alpha(.03, .03), lessThan(30));
    expect(alpha(.97, .1), lessThan(30));
    expect(alpha(.5, .25), greaterThan(225));
    expect(alpha(.5, .7), greaterThan(225));
    image.dispose();

    // A plain image has nobody in it.
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(const Color(0xff88aacc), BlendMode.src);
    final blank = await recorder.endRecording().toImage(400, 400);
    final png = await blank.toByteData(format: ui.ImageByteFormat.png);
    await photos
        .file('test-blank.png')!
        .writeAsBytes(png!.buffer.asUint8List());
    await expectLater(
      photos.removeBackground('test-blank.png'),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code', 'noPerson'),
      ),
    );
  });
}
