import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdf;

import '../../core/photos.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../l10n/generated/strings.dart';
import '../invitation/card.dart';
import '../invitation/model.dart';

Future<Uint8List> invitationPdf(Uint8List png) async {
  final document = pdf.Document();
  final image = pdf.MemoryImage(png);
  document.addPage(
    pdf.Page(
      pageFormat: const PdfPageFormat(360, 504, marginAll: 0),
      build: (context) =>
          pdf.Image(image, width: 360, height: 504, fit: pdf.BoxFit.fill),
    ),
  );
  return document.save();
}

enum Output { png, document, share }

/// A file name for one guest's card, numbered to keep the guest list order.
String guestFileName(int index, String guest) {
  final safe = guest
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '-')
      .characters
      .take(60)
      .toString()
      .trim();
  return '${index + 1} $safe.png';
}

class Preview extends ConsumerStatefulWidget {
  const Preview(this.card, {super.key});
  final Invitation card;
  @override
  ConsumerState<Preview> createState() => _PreviewState();
}

class _PreviewState extends ConsumerState<Preview> {
  final boundary = GlobalKey();
  bool busy = false;

  /// The guest the card is personalised for, or null for everyone.
  String? guest;

  /// Index of the guest card being saved in a batch.
  int? saving;

  Future<Uint8List> capture() async {
    final photo = ref.read(photoStoreProvider).file(widget.card.photo);
    if (photo != null) {
      await precacheImage(photoImage(photo), context, onError: (_, _) {});
    }
    await WidgetsBinding.instance.endOfFrame;
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 1500 / render.size.width);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  Future<void> export(Output action) async {
    if (busy) return;
    final s = Strings.of(context);
    setState(() => busy = true);
    try {
      final png = await capture();
      if (!mounted) return;
      if (action == Output.share) {
        await deviceChannel.invokeMethod<void>('share', {'bytes': png});
      } else {
        final asPdf = action == Output.document;
        final bytes = asPdf ? await compute(invitationPdf, png) : png;
        if (!mounted) return;
        final saved = await deviceChannel.invokeMethod<bool>('save', {
          'bytes': bytes,
          'pdf': asPdf,
        });
        if (saved == true && mounted) notice(context, s.fileSaved);
      }
    } catch (_) {
      if (mounted) notice(context, s.error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// Saves one personalised PNG per guest into a folder the person picks.
  Future<void> saveAll() async {
    if (busy) return;
    final s = Strings.of(context);
    final guests = widget.card.guests;
    final selected = guest;
    setState(() => busy = true);
    try {
      final folder = await deviceChannel.invokeMethod<String>('pickFolder');
      if (folder == null || !mounted) return;
      for (final (i, name) in guests.indexed) {
        setState(() {
          guest = name;
          saving = i;
        });
        final png = await capture();
        if (!mounted) return;
        await deviceChannel.invokeMethod<void>('saveToFolder', {
          'folder': folder,
          'name': guestFileName(i, name),
          'bytes': png,
        });
        if (!mounted) return;
      }
      notice(context, s.savedAll(guests.length));
    } catch (_) {
      if (mounted) notice(context, s.error);
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          saving = null;
          guest = selected;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.ready)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 490),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x3364402a),
                          blurRadius: 16,
                          offset: Offset(0, 9),
                        ),
                      ],
                    ),
                    child: RepaintBoundary(
                      key: boundary,
                      child: InvitationCard(widget.card, guest: guest),
                    ),
                  ),
                  if (widget.card.guests.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      s.forGuest,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final name in [null, ...widget.card.guests])
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: ChoiceChip(
                                label: Text(name ?? s.everyone),
                                selected: name == guest,
                                onSelected: busy
                                    ? null
                                    : (_) => setState(() => guest = name),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 26),
                  FilledButton.icon(
                    key: const Key('share'),
                    onPressed: busy ? null : () => export(Output.share),
                    icon: const Icon(Icons.share_outlined),
                    label: Text(s.share),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('png'),
                          onPressed: busy ? null : () => export(Output.png),
                          icon: const Icon(Icons.image_outlined, size: 18),
                          label: Text(s.saveImage),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('pdf'),
                          onPressed: busy
                              ? null
                              : () => export(Output.document),
                          icon: const Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 18,
                          ),
                          label: Text(s.savePdf),
                        ),
                      ),
                    ],
                  ),
                  if (widget.card.guests.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      key: const Key('saveAll'),
                      onPressed: busy ? null : saveAll,
                      icon: const Icon(Icons.collections_outlined, size: 18),
                      label: Text(s.saveAll),
                    ),
                  ],
                  if (saving != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        s.savingProgress(
                          saving! + 1,
                          widget.card.guests.length,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  if (busy) const LinearProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
