import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [child] as a picture taken once and then reused, here and wherever
/// the same [id] appears again at the same size.
///
/// An invitation is hundreds of curves and several lines of shaped text.
/// Drawing all that again on every frame of a scroll, for every card on the
/// screen, made the home screen stutter. A picture costs one image draw.
/// Use it only for content that doesn't change while shown: [id] must change
/// whenever the child would look different.
class Snapshot extends StatefulWidget {
  const Snapshot({
    required this.id,
    required this.child,
    this.waitFor,
    super.key,
  });

  /// Identifies the pixels: equal ids must mean equal content.
  final Object id;
  final Widget child;

  /// An image inside [child], such as a couple photo, to load before the
  /// picture is taken.
  final ImageProvider? waitFor;

  /// Frees every stored picture.
  static void clear() => _cache.clear();

  @override
  State<Snapshot> createState() => _SnapshotState();
}

/// Recently used pictures, at most [limit]: about 1.5 MB each for a grid
/// card on a 3x screen.
class _Cache with WidgetsBindingObserver {
  _Cache() {
    WidgetsBinding.instance.addObserver(this);
  }
  static const limit = 30;
  // Kept in order of use, oldest first.
  final _images = <Object, ui.Image>{};

  /// A copy for the caller to dispose, or null.
  ui.Image? take(Object key) {
    final image = _images.remove(key);
    if (image == null) return null;
    _images[key] = image;
    return image.clone();
  }

  void put(Object key, ui.Image image) {
    _images.remove(key)?.dispose();
    _images[key] = image;
    while (_images.length > limit) {
      _images.remove(_images.keys.first)!.dispose();
    }
  }

  void clear() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }

  @override
  void didHaveMemoryPressure() => clear();
}

final _cache = _Cache();

class _SnapshotState extends State<Snapshot> {
  final _boundary = GlobalKey();
  ui.Image? _image;
  Object? _key;

  /// Whether the photo in [Snapshot.waitFor] has loaded for [_key].
  bool _ready = false;
  bool _scheduled = false;

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  void _use(Object key) {
    _image?.dispose();
    _image = _cache.take(key);
    _key = key;
    _ready = widget.waitFor == null;
    final photo = widget.waitFor;
    if (_image == null && photo != null) {
      // Wait for the photo, so the picture never misses it.
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted || _key != key) return;
        await precacheImage(photo, context);
        if (!mounted || _key != key) return;
        setState(() => _ready = true);
        // The live child may not paint again, so take the picture after
        // the next frame.
        _painted();
      });
    }
  }

  /// Called each time the live child is painted, and once its photo has
  /// loaded: takes the picture right after the frame.
  void _painted() {
    if (_scheduled || !_ready || _image != null) return;
    _scheduled = true;
    final key = _key!;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted || _key != key || _image != null) return;
      final boundary = _boundary.currentContext?.findRenderObject();
      if (boundary is! RenderRepaintBoundary) return;
      final ui.Image picture;
      try {
        picture = boundary.toImageSync(
          pixelRatio: MediaQuery.devicePixelRatioOf(context),
        );
      } catch (_) {
        return; // Keep drawing it live.
      }
      _cache.put(key, picture);
      setState(() => _image = picture.clone());
    });
  }

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final key = (widget.id, box.maxWidth, ratio);
        if (key != _key) _use(key);
        final image = _image;
        if (image != null) {
          return RawImage(
            image: image,
            width: image.width / ratio,
            height: image.height / ratio,
            filterQuality: FilterQuality.medium,
          );
        }
        return RepaintBoundary(
          key: _boundary,
          child: _OnPaint(_painted, child: widget.child),
        );
      },
    );
  }
}

/// Reports each time its child is painted.
class _OnPaint extends SingleChildRenderObjectWidget {
  const _OnPaint(this.painted, {super.child});
  final VoidCallback painted;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOnPaint(painted);

  @override
  void updateRenderObject(BuildContext context, _RenderOnPaint render) =>
      render.painted = painted;
}

class _RenderOnPaint extends RenderProxyBox {
  _RenderOnPaint(this.painted);
  VoidCallback painted;

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    painted();
  }
}
