import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'model.dart';

/// Resolution-independent ornament, designed on a 400 x 560 point artboard.
class PaperArt extends CustomPainter {
  const PaperArt(this.d);
  final Design d;
  static const tau = math.pi * 2;
  @override
  bool shouldRepaint(PaperArt old) => old.d != d;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 400, size.height / 560);
    const area = Rect.fromLTWH(0, 0, 400, 560);
    c.clipRect(area);
    final bg = Paint()
      ..shader = RadialGradient(
        radius: .93,
        colors: [
          Color.lerp(d.paper, Colors.white, .065)!,
          d.paper,
          Color.lerp(d.paper, d.gold, .23)!,
        ],
      ).createShader(area);
    c.drawRect(area, bg);
    switch (d.motif) {
      case Motif.classic:
        classic(c, area);
      case Motif.jaali:
        jaali(c, area);
      case Motif.mandala:
        mandalaCard(c, area);
      case Motif.marigold:
        marigold(c);
      case Motif.paisley:
        paisleyCard(c, area);
      case Motif.star:
        starCard(c, area);
      case Motif.minimal:
        minimal(c, area);
    }
    c.restore();
  }

  Paint stroke(double width, [Color? color]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color ?? d.gold;

  /// Runs [draw] once per corner, mirrored so that it faces inward.
  static void corners(Canvas c, void Function(int corner) draw) {
    for (int i = 0; i < 4; i++) {
      c.save();
      c.translate(i.isOdd ? 400 : 0, i >= 2 ? 560 : 0);
      c.scale(i.isOdd ? -1 : 1, i >= 2 ? -1 : 1);
      draw(i);
      c.restore();
    }
  }

  /// The original six designs.
  void classic(Canvas c, Rect area) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..color = d.gold;
    final dot = Paint()..color = d.gold;
    for (int i = 0; i < 4; i++) {
      c.save();
      c.translate(i.isOdd ? 400 : 0, i >= 2 ? 560 : 0);
      c.scale(i.isOdd ? -1 : 1, i >= 2 ? -1 : 1);
      for (int j = 0; j < 16; j++) {
        c.drawCircle(Offset(28 + j * 10, 15), .95, dot);
      }
      for (int j = 0; j < 25; j++) {
        c.drawCircle(Offset(15, 28 + j * 10), .95, dot);
      }
      c.restore();
    }
    c.drawRect(area.deflate(10), pen);
    pen.strokeWidth = .68;
    c.drawRect(area.deflate(20), pen);
    if (d == Design.ivory || d == Design.ruby || d == Design.indigo) {
      final arch = Path()
        ..moveTo(33, 515)
        ..lineTo(33, 173)
        ..quadraticBezierTo(33, 143, 54, 140)
        ..cubicTo(45, 69, 163, 79, 200, 35)
        ..cubicTo(237, 79, 355, 69, 346, 140)
        ..quadraticBezierTo(367, 143, 367, 173)
        ..lineTo(367, 515)
        ..quadraticBezierTo(346, 515, 346, 535)
        ..lineTo(54, 535)
        ..quadraticBezierTo(54, 515, 33, 515)
        ..close();
      c.drawPath(arch, pen..strokeWidth = 2);
      c.save();
      c.translate(8, 10);
      c.scale(.96, .966);
      c.drawPath(arch, pen..strokeWidth = .9);
      c.restore();
      for (final x in [102.0, 298.0, 126.0, 274.0]) {
        final y = x == 102 || x == 298 ? 134.0 : 110.0;
        c.drawLine(Offset(x, 82), Offset(x, y), pen);
        jewel(c, Offset(x, y), 4, d.gold);
        c.drawCircle(Offset(x, y + 10), 1.7, dot);
      }
    } else {
      c.drawRRect(
        RRect.fromRectAndRadius(area.deflate(30), const Radius.circular(85)),
        pen..strokeWidth = 1.4,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(area.deflate(36), const Radius.circular(80)),
        pen..strokeWidth = .75,
      );
    }
    if (d == Design.midnight || d == Design.indigo) {
      for (int i = 0; i < 20; i++) {
        final x = 72 + (i * 57) % 251;
        final y = 41 + (i * 37) % 90;
        if ((x - 200).abs() > 33) {
          jewel(
            c,
            Offset(x.toDouble(), y.toDouble()),
            i.isOdd ? 2.2 : 4,
            d.gold,
          );
        }
      }
      final moon = Path.combine(
        PathOperation.difference,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(200, 95), radius: 24)),
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(209, 87), radius: 22)),
      );
      c.drawPath(moon, dot);
      jewel(c, const Offset(210, 89), 8, d.gold);
    } else {
      bloom(c, const Offset(200, 94), 22, d.gold, d.paper, 10);
      for (final x in [165.0, 235.0]) {
        jewel(c, Offset(x, 94), 5, d.gold);
      }
    }
    for (int i = 0; i < 4; i++) {
      c.save();
      c.translate(i.isOdd ? 400 : 0, i >= 2 ? 560 : 0);
      c.scale(i.isOdd ? -1 : 1, i >= 2 ? -1 : 1);
      if (d == Design.rose || d == Design.sage) {
        if (i == 1 || i == 2) c.scale(.58);
      } else if (i < 2) {
        c.scale(.78);
      }
      if (d == Design.ruby || d == Design.indigo) {
        rosette(c, Offset.zero, 93, d.gold);
        rosette(c, const Offset(32, 32), 28, d.gold);
      } else {
        bouquet(c);
      }
      c.restore();
    }
    for (final x in [62.0, 338.0]) {
      for (int i = 0; i < 3; i++) {
        jewel(c, Offset(x, 270.0 + i * 12), i == 1 ? 5 : 2.5, d.gold);
      }
    }
  }

  /// Mughal lattice border with a pointed arch.
  void jaali(Canvas c, Rect area) {
    final band = Path.combine(
      PathOperation.difference,
      Path()..addRect(area.deflate(9)),
      Path()..addRect(area.deflate(35)),
    );
    c.save();
    c.clipPath(band);
    final lattice = stroke(.8);
    final dot = Paint()..color = d.gold;
    for (double k = -560; k < 400; k += 13) {
      c.drawLine(Offset(k, 0), Offset(k + 560, 560), lattice);
      c.drawLine(Offset(k + 560, 0), Offset(k, 560), lattice);
    }
    for (double y = 0; y < 560; y += 13) {
      for (double x = (y / 13).floor().isEven ? 0 : 6.5; x < 400; x += 13) {
        c.drawCircle(Offset(x, y + 6.5), 1.5, dot);
      }
    }
    c.restore();
    c.drawRect(area.deflate(9), stroke(1.6));
    c.drawRect(area.deflate(35), stroke(1.3));
    c.drawRect(area.deflate(40), stroke(.6));
    final arch = Path()
      ..moveTo(52, 506)
      ..lineTo(52, 156)
      ..cubicTo(52, 108, 120, 112, 160, 92)
      ..cubicTo(184, 80, 194, 70, 200, 56)
      ..cubicTo(206, 70, 216, 80, 240, 92)
      ..cubicTo(280, 112, 348, 108, 348, 156)
      ..lineTo(348, 506)
      ..close();
    c.drawPath(arch, stroke(1.5));
    c.save();
    c.translate(200, 300);
    c.scale(.955, .975);
    c.translate(-200, -300);
    c.drawPath(arch, stroke(.7));
    c.restore();
    jewel(c, const Offset(200, 49), 5, d.gold);
    c.drawCircle(const Offset(200, 59), 2, dot);
    bloom(c, const Offset(200, 98), 15, d.flower, d.gold, 8);
    corners(c, (_) {
      rosette(c, const Offset(35, 35), 15, d.gold);
      c.drawCircle(const Offset(35, 35), 4, Paint()..color = d.flower);
    });
    for (double x = 76; x <= 324; x += 16) {
      if ((x - 200).abs() > 44) jewel(c, Offset(x, 514), 2.4, d.gold);
    }
  }

  /// A large faint mandala behind the text with a crowning medallion.
  void mandalaCard(Canvas c, Rect area) {
    c.drawRect(area.deflate(13), stroke(1.4));
    c.drawRect(area.deflate(18), stroke(.6));
    mandala(c, const Offset(200, 300), 168, d.gold.withValues(alpha: .14));
    corners(c, (_) {
      mandala(c, const Offset(18, 18), 74, d.gold);
      c.drawCircle(const Offset(18, 18), 9, Paint()..color = d.flower);
    });
    mandala(c, const Offset(200, 82), 40, d.gold);
    c.drawCircle(const Offset(200, 82), 8, Paint()..color = d.flower);
    c.drawCircle(const Offset(200, 82), 3, Paint()..color = d.paper);
    for (final x in [28.0, 372.0]) {
      for (int i = 0; i < 7; i++) {
        jewel(c, Offset(x, 214.0 + i * 22), i == 3 ? 5 : 2.5, d.gold);
      }
    }
  }

  static void mandala(Canvas c, Offset at, double r, Color color) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(.7, r / 110)
      ..color = color;
    c.save();
    c.translate(at.dx, at.dy);
    for (final (scale, count) in [(1.0, 16), (.74, 12), (.5, 8)]) {
      final outer = r * scale, inner = outer * .58;
      for (int i = 0; i < count; i++) {
        final w = outer * math.sin(math.pi / count) * .9;
        c.drawPath(
          Path()
            ..moveTo(inner, 0)
            ..quadraticBezierTo((inner + outer) / 2, -w, outer, 0)
            ..quadraticBezierTo((inner + outer) / 2, w, inner, 0),
          pen,
        );
        c.rotate(tau / count);
      }
      c.rotate(math.pi / count);
      c.drawCircle(Offset.zero, inner, pen);
    }
    c.drawCircle(Offset.zero, r * .2, pen);
    final dot = Paint()..color = color;
    for (int i = 0; i < 32; i++) {
      c.drawCircle(Offset(r * 1.07, 0), math.max(.8, r / 70), dot);
      c.rotate(tau / 32);
    }
    c.restore();
  }

  /// Marigold swags across the top and strands down the sides.
  void marigold(Canvas c) {
    final string = stroke(.8, Color.lerp(d.green, d.text, .3));
    for (double x0 = 0; x0 < 400; x0 += 100) {
      final swag = Path()
        ..moveTo(x0, 6)
        ..quadraticBezierTo(x0 + 50, 86, x0 + 100, 6);
      c.drawPath(swag, string);
      for (final metric in swag.computeMetrics()) {
        for (double t = 8; t < metric.length - 4; t += 9.5) {
          final at = metric.getTangentForOffset(t)!.position;
          flowerBall(c, at, 5.4, (t ~/ 9.5).isEven ? d.flower : d.gold);
        }
      }
    }
    for (final x in [100.0, 200.0, 300.0]) {
      final end = x == 200 ? 52.0 : 64.0;
      for (double y = 10; y <= end; y += 10) {
        flowerBall(c, Offset(x, y), 5, y ~/ 10 % 2 == 0 ? d.gold : d.flower);
      }
      leaf(c, Offset(x, end + 7), 9, math.pi / 2);
      jewel(c, Offset(x, end + 18), 4, d.gold);
    }
    for (final x in [24.0, 376.0]) {
      for (double y = 40; y <= 540; y += 10.5) {
        if ((y - 40) % 84 < 1) {
          leaf(c, Offset(x - 7, y), 8, math.pi);
          leaf(c, Offset(x + 7, y), 8, 0);
        }
        flowerBall(c, Offset(x, y), 5, y ~/ 10.5 % 3 == 0 ? d.gold : d.flower);
      }
    }
    c.drawRRect(
      RRect.fromLTRBR(44, 112, 356, 534, const Radius.circular(18)),
      stroke(1.1),
    );
    c.drawRRect(
      RRect.fromLTRBR(49, 117, 351, 529, const Radius.circular(14)),
      stroke(.5),
    );
    for (double x = 44; x <= 356; x += 12) {
      if ((x - 200).abs() > 40) {
        flowerBall(
          c,
          Offset(x, 546),
          4.2,
          (x ~/ 12).isEven ? d.flower : d.gold,
        );
      }
    }
  }

  void flowerBall(Canvas c, Offset at, double r, Color color) {
    c.drawCircle(at, r, Paint()..color = color);
    final ruffle = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .6
      ..color = Color.lerp(color, Colors.black, .22)!;
    c.drawCircle(at, r, ruffle);
    c.drawCircle(at, r * .62, ruffle);
    c.drawCircle(
      at.translate(-r * .2, -r * .2),
      r * .3,
      Paint()..color = Color.lerp(color, Colors.white, .35)!,
    );
  }

  void leaf(Canvas c, Offset at, double l, double angle) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(angle);
    c.drawPath(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(l * .45, -l * .4, l, 0)
        ..quadraticBezierTo(l * .45, l * .4, 0, 0),
      Paint()..color = d.green,
    );
    c.restore();
  }

  /// Henna paisleys and a vine border.
  void paisleyCard(Canvas c, Rect area) {
    c.drawRect(area.deflate(12), stroke(1.2));
    final vine = stroke(1.1, d.green);
    final inner = area.deflate(24);
    final sides = [
      (inner.topLeft, inner.topRight),
      (inner.topRight, inner.bottomRight),
      (inner.bottomRight, inner.bottomLeft),
      (inner.bottomLeft, inner.topLeft),
    ];
    for (final (a, b) in sides) {
      final length = (b - a).distance;
      final dir = (b - a) / length;
      final normal = Offset(-dir.dy, dir.dx);
      final path = Path()..moveTo(a.dx, a.dy);
      for (double t = 0; t <= length; t += 3) {
        final p = a + dir * t + normal * (3.2 * math.sin(t / 14 * math.pi));
        path.lineTo(p.dx, p.dy);
      }
      c.drawPath(path, vine);
      for (double t = 21; t < length - 14; t += 28) {
        final side = (t ~/ 28).isEven ? 1.0 : -1.0;
        final base = a + dir * t + normal * (3.2 * side);
        leaf(c, base, 7, math.atan2(dir.dy, dir.dx) + side * -.9);
      }
    }
    corners(c, (_) {
      paisley(c, const Offset(64, 74), 20, -.65);
      for (int i = 0; i < 4; i++) {
        c.drawCircle(
          Offset(96.0 + i * 7, 50.0 - i * 3),
          1.4 - i * .2,
          Paint()..color = d.gold,
        );
      }
    });
    c.save();
    paisley(c, const Offset(178, 100), 15, -1.1);
    c.translate(400, 0);
    c.scale(-1, 1);
    paisley(c, const Offset(178, 100), 15, -1.1);
    c.restore();
    jewel(c, const Offset(200, 70), 6, d.gold);
    for (int i = 0; i < 5; i++) {
      c.drawCircle(Offset(200, 82.0 + i * 7), 1.6, Paint()..color = d.gold);
    }
  }

  void paisley(Canvas c, Offset at, double size, double angle) {
    final body = Path()
      ..moveTo(0, 1)
      ..cubicTo(-.62, 1, -1, .55, -1, 0)
      ..cubicTo(-1, -.72, -.45, -1.12, .12, -1.3)
      ..cubicTo(.62, -1.46, .92, -1.78, .78, -2.15)
      ..cubicTo(1.28, -1.75, 1.12, -.95, 1, -.35)
      ..cubicTo(.95, .45, .58, 1, 0, 1)
      ..close();
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(angle);
    c.scale(size);
    c.drawPath(body, Paint()..color = Color.lerp(d.paper, d.flower, .18)!);
    c.drawPath(body, stroke(1.4 / size));
    c.save();
    c.translate(.02, .06);
    c.scale(.66);
    c.drawPath(body, stroke(1 / size, d.flower));
    c.restore();
    c.drawCircle(const Offset(.02, .1), .3, Paint()..color = d.flower);
    c.drawCircle(const Offset(.02, .1), .12, Paint()..color = d.paper);
    final dot = Paint()..color = d.gold;
    c.save();
    c.scale(1.22);
    for (final metric in body.computeMetrics()) {
      for (double t = 0; t < metric.length; t += .34) {
        c.drawCircle(metric.getTangentForOffset(t)!.position, 1.1 / size, dot);
      }
    }
    c.restore();
    c.restore();
  }

  /// Eight-pointed stars in bands and a crowning star.
  void starCard(Canvas c, Rect area) {
    c.drawRect(area.deflate(12), stroke(1.4));
    c.drawRect(area.deflate(18), stroke(.7));
    final pen = stroke(1);
    for (double x = 40; x <= 360; x += 26.6) {
      star(c, Offset(x, 38), 10, pen);
      if ((x - 200).abs() > 50) star(c, Offset(x, 522), 10, pen);
    }
    c.drawLine(const Offset(24, 56), const Offset(156, 56), stroke(.8));
    c.drawLine(const Offset(244, 56), const Offset(376, 56), stroke(.8));
    c.drawLine(const Offset(24, 504), const Offset(150, 504), stroke(.8));
    c.drawLine(const Offset(250, 504), const Offset(376, 504), stroke(.8));
    c.drawCircle(const Offset(200, 90), 34, Paint()..color = d.paper);
    star(c, const Offset(200, 90), 34, stroke(1.5));
    star(c, const Offset(200, 90), 25, stroke(.8));
    c.save();
    c.translate(200, 90);
    c.rotate(math.pi / 8);
    c.translate(-200, -90);
    star(c, const Offset(200, 90), 16, Paint()..color = d.flower);
    c.restore();
    c.drawCircle(const Offset(200, 90), 5, Paint()..color = d.gold);
    for (final x in [36.0, 364.0]) {
      for (double y = 96; y <= 470; y += 34) {
        star(c, Offset(x, y), 6, stroke(.9));
      }
    }
  }

  /// An eight-pointed star: two interlaced squares when stroked, a solid
  /// star when filled.
  static void star(Canvas c, Offset at, double r, Paint paint) {
    if (paint.style == PaintingStyle.stroke) {
      for (final turn in [0.0, math.pi / 4]) {
        final square = Path();
        for (int i = 0; i < 4; i++) {
          final angle = turn + i * math.pi / 2;
          final p = at + Offset(math.cos(angle), math.sin(angle)) * r;
          i == 0 ? square.moveTo(p.dx, p.dy) : square.lineTo(p.dx, p.dy);
        }
        c.drawPath(square..close(), paint);
      }
      c.drawCircle(at, r * .32, paint);
      return;
    }
    final inner = r * .62;
    final path = Path();
    for (int i = 0; i < 16; i++) {
      final radius = i.isEven ? r : inner;
      final angle = i * math.pi / 8 - math.pi / 2;
      final p = at + Offset(math.cos(angle), math.sin(angle)) * radius;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    c.drawPath(path..close(), paint);
  }

  /// A single fine frame with botanical line sprigs.
  void minimal(Canvas c, Rect area) {
    c.drawRect(area.deflate(22), stroke(.9));
    corners(c, (corner) {
      if (corner == 1 || corner == 2) return;
      c.translate(22, 22);
      c.rotate(.55);
      sprig(c, 112, 7);
    });
    c.save();
    c.translate(200, 118);
    c.rotate(-math.pi / 2);
    sprig(c, 54, 4);
    c.restore();
    bloom(c, const Offset(200, 62), 9, d.flower, d.gold, 7);
    c.drawCircle(const Offset(200, 498), 2.4, Paint()..color = d.gold);
  }

  void sprig(Canvas c, double length, int pairs) {
    final pen = stroke(1, d.green);
    final stem = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * .5, length * .08, length, 0);
    c.drawPath(stem, pen);
    for (int i = 1; i <= pairs; i++) {
      final t = i / (pairs + 1);
      final x = length * t, y = length * .08 * 2 * t * (1 - t);
      final l = 15.0 * (1.15 - t * .5);
      for (final side in [-1.0, 1.0]) {
        c.save();
        c.translate(x, y);
        c.rotate(side * .8);
        c.drawPath(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(l * .5, -l * .36, l, 0)
            ..quadraticBezierTo(l * .5, l * .36, 0, 0),
          pen,
        );
        c.restore();
      }
    }
    c.drawCircle(Offset(length + 3, 0), 2.6, Paint()..color = d.flower);
  }

  void bouquet(Canvas c) {
    for (int branch = 0; branch < 3; branch++) {
      c.save();
      c.translate(15, 16);
      c.rotate([-.10, .63, 1.38][branch]);
      final length = branch == 1 ? 93.0 : 148.0;
      final stem = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(82, 53, length, 19);
      c.drawPath(
        stem,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = d.green,
      );
      for (int i = 2; i < 10; i++) {
        final t = i / 10;
        c.save();
        c.translate(
          164 * t * (1 - t) + length * t * t,
          106 * t * (1 - t) + 19 * t * t,
        );
        c.rotate(.2 - t * .45 + (i.isEven ? -.93 : .75));
        final l = 33 - i * 1.5;
        final shape = Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(l * .45, -13, l, 0)
          ..quadraticBezierTo(l * .48, 13, 0, 0);
        c.drawPath(
          shape,
          Paint()
            ..color = i % 3 == 0
                ? d.gold
                : Color.lerp(d.green, d.paper, i % 4 * .1)!,
        );
        c.drawLine(
          Offset.zero,
          Offset(l * .82, 0),
          Paint()
            ..color = d.paper.withValues(alpha: .55)
            ..strokeWidth = .8,
        );
        c.restore();
      }
      c.restore();
    }
    bloom(c, const Offset(77, 26), 20, d.flower, d.gold, 8);
    bloom(
      c,
      const Offset(21, 72),
      23,
      Color.lerp(d.flower, d.paper, .38)!,
      d.gold,
      8,
    );
    bloom(c, const Offset(37, 34), 37, d.flower, d.gold, 9);
    bloom(c, const Offset(71, 67), 14, d.gold, d.paper, 7);
    for (int i = 0; i < 5; i++) {
      jewel(c, Offset(40 + i * 4, 100 + i * 10), 3, d.gold);
    }
  }

  static void rosette(Canvas c, Offset at, double radius, Color color) {
    c.save();
    c.translate(at.dx, at.dy);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (int i = 0; i < 24; i++) {
      final r = radius;
      c.drawPath(
        Path()
          ..moveTo(0, 0)
          ..cubicTo(r * .3, r * .15, r * .85, r * .15, r, 0)
          ..cubicTo(r * .85, -r * .15, r * .3, -r * .15, 0, 0),
        paint,
      );
      c.drawCircle(Offset(r + 6, 0), 2.1, paint);
      c.rotate(tau / 24);
    }
    c.drawCircle(Offset.zero, radius * .6, paint);
    c.restore();
  }

  static void bloom(
    Canvas c,
    Offset at,
    double r,
    Color color,
    Color center,
    int count,
  ) {
    c.save();
    c.translate(at.dx, at.dy);
    for (int layer = 0; layer < 3; layer++) {
      c.rotate(.32);
      for (int i = 0; i < count; i++) {
        final petal = Path()
          ..moveTo(0, 0)
          ..cubicTo(-r * .1, -r * .35, -r * .6, -r * .82, 0, -r)
          ..cubicTo(r * .57, -r * .83, r * .16, -r * .5, 0, 0);
        c.drawPath(
          petal,
          Paint()..color = Color.lerp(color, Colors.white, .2 * layer)!,
        );
        c.drawPath(
          petal,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = .75
            ..color = Color.lerp(color, Colors.black, .14)!,
        );
        c.rotate(tau / count);
      }
      c.scale(.72);
    }
    c.drawCircle(Offset.zero, r * .57, Paint()..color = center);
    c.drawCircle(Offset.zero, r * .25, Paint()..color = color);
    c.restore();
  }

  static void jewel(Canvas c, Offset at, double r, Color color) {
    final p = Path()
      ..moveTo(0, -r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..quadraticBezierTo(0, 0, 0, r)
      ..quadraticBezierTo(0, 0, -r, 0)
      ..quadraticBezierTo(0, 0, 0, -r);
    c.drawPath(p.shift(at), Paint()..color = color);
  }
}
