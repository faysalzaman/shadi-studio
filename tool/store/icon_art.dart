import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:shaadi_studio/features/invitation/art.dart';

/// The app icon, drawn on Android's 108 × 108 adaptive icon grid.
///
/// Launchers show the middle 72 units and may cut the corners of that area
/// into a circle or a squircle, so the foreground stays inside a circle of
/// radius 33 around (54, 54).
abstract final class IconArt {
  static const wine = Color(0xff801f3c),
      deepWine = Color(0xff5c1128),
      cream = Color(0xfffff4dc),
      gold = Color(0xffc99a4c),
      lightGold = Color(0xfff2d18e),
      rose = Color(0xffc24a68);

  static void background(Canvas c) {
    const area = Rect.fromLTWH(0, 0, 108, 108);
    c.drawRect(
      area,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -.25),
          radius: .8,
          colors: [Color(0xffa3304f), wine, deepWine],
          stops: [0, .55, 1],
        ).createShader(area),
    );
    PaperArt.rosette(c, const Offset(54, 54), 47, const Color(0x1af2d18e));
    PaperArt.rosette(c, const Offset(54, 54), 30, const Color(0x12f2d18e));
  }

  /// The card and wax seal. With [mono], a single opaque shape with the
  /// details cut out, for Android 13 themed icons.
  static void foreground(Canvas c, {bool mono = false}) {
    final solid = Paint()..color = mono ? Colors.white : cream;
    final cut = Paint()..blendMode = BlendMode.clear;
    Paint line(double width, Color color) => mono
        ? (Paint()
            ..blendMode = BlendMode.clear
            ..style = PaintingStyle.stroke
            ..strokeWidth = width * 1.3)
        : (Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round
            ..color = color);
    c.saveLayer(const Rect.fromLTWH(0, 0, 108, 108), Paint());

    // The invitation, tilted slightly.
    c.save();
    c.translate(52, 51);
    c.rotate(-7 * math.pi / 180);
    c.translate(-52, -51);
    final card = RRect.fromLTRBR(36, 27, 68, 75, const Radius.circular(2.6));
    if (!mono) {
      c.drawRRect(
        card.shift(const Offset(1.2, 2.4)),
        Paint()
          ..color = const Color(0x55210510)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
      );
    }
    c.drawRRect(card, solid);
    c.drawRRect(card.deflate(2.4), line(.8, gold));
    final arch = Path()
      ..moveTo(40.6, 71)
      ..lineTo(40.6, 43)
      ..cubicTo(40.6, 37, 49, 37.5, 52, 31.5)
      ..cubicTo(55, 37.5, 63.4, 37, 63.4, 43)
      ..lineTo(63.4, 71)
      ..close();
    c.drawPath(arch, line(.65, gold));
    if (mono) {
      c.drawCircle(const Offset(52, 45), 6, cut);
    } else {
      PaperArt.bloom(c, const Offset(52, 45), 6.2, rose, lightGold, 8);
    }
    c.drawLine(const Offset(46, 56.5), const Offset(58, 56.5), line(1.7, wine));
    c.drawLine(const Offset(47.5, 61), const Offset(56.5, 61), line(1, gold));
    c.drawLine(
      const Offset(45.5, 65),
      const Offset(58.5, 65),
      line(.8, wine.withValues(alpha: .55)),
    );
    c.restore();

    // The wax seal.
    const seal = Offset(66.5, 72);
    final wax = mono
        ? (Paint()..color = Colors.white)
        : (Paint()
            ..shader = const RadialGradient(
              center: Alignment(-.3, -.35),
              colors: [lightGold, gold, Color(0xff9c6f2c)],
            ).createShader(Rect.fromCircle(center: seal, radius: 9)));
    for (int i = 0; i < 14; i++) {
      final a = i * math.pi * 2 / 14;
      c.drawCircle(seal + Offset(math.cos(a), math.sin(a)) * 7.6, 1.9, wax);
    }
    c.drawCircle(seal, 8, wax);
    c.drawCircle(
      seal,
      5.6,
      mono
          ? (Paint()
              ..blendMode = BlendMode.clear
              ..style = PaintingStyle.stroke
              ..strokeWidth = .9)
          : (Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = .6
              ..color = const Color(0xff8a5f22)),
    );
    final heart = Path()
      ..moveTo(0, 1.9)
      ..cubicTo(-3.4, -.4, -2.2, -3.4, 0, -1.5)
      ..cubicTo(2.2, -3.4, 3.4, -.4, 0, 1.9)
      ..close();
    c.drawPath(
      heart.shift(seal.translate(0, .3)),
      mono ? cut : (Paint()..color = wine),
    );
    c.restore();
  }

  /// Background and foreground together, showing the 108-unit square
  /// window [view] (centred on the icon) in a [size] pixel square.
  static void composite(Canvas c, double size, {double view = 72}) {
    c.save();
    c.scale(size / view);
    c.translate(-(108 - view) / 2, -(108 - view) / 2);
    background(c);
    foreground(c);
    c.restore();
  }
}
