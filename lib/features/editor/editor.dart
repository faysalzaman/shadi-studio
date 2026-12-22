import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/photos.dart';
import '../../core/snapshot.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../l10n/generated/strings.dart';
import '../invitation/card.dart';
import '../invitation/model.dart';
import 'preview.dart';

class Editor extends ConsumerStatefulWidget {
  const Editor(this.initial, {super.key});
  final Invitation initial;
  @override
  ConsumerState<Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<Editor> {
  final form = GlobalKey<FormState>();
  late Invitation card = widget.initial;
  bool saving = false, dirty = false, canLeave = false, wasSaved = false;
  bool picking = false;

  /// The photo before its background was removed in this session.
  String? original;

  /// What the design thumbnails show. Typing updates only the large
  /// preview at once; the thumbnails follow when typing pauses, so a
  /// keystroke never redraws all of them.
  late Invitation shown = widget.initial;
  Timer? settle;

  void change(Invitation next) => setState(() {
    final typed =
        next.first != card.first ||
        next.second != card.second ||
        next.date != card.date ||
        next.venue != card.venue ||
        next.message != card.message;
    card = next;
    dirty = true;
    settle?.cancel();
    if (typed) {
      settle = Timer(const Duration(milliseconds: 600), () {
        if (mounted) setState(() => shown = card);
      });
    } else {
      shown = next;
    }
  });

  @override
  void dispose() {
    settle?.cancel();
    super.dispose();
  }

  void close() {
    setState(() => canLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, wasSaved);
    });
  }

  Future<bool> save({bool leave = false}) async {
    final s = Strings.of(context);
    if (saving) return false;
    setState(() => saving = true);
    final current = card;
    try {
      await ref.read(libraryProvider.notifier).save(current);
      if (!mounted) return false;
      wasSaved = true;
      dirty = card != current;
      if (leave && !dirty) {
        notice(context, s.saved);
        close();
      }
      return !dirty;
    } catch (_) {
      if (mounted) notice(context, s.error);
      return false;
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> pickPhoto() async {
    final s = Strings.of(context);
    setState(() => picking = true);
    try {
      final name = await ref.read(photoStoreProvider).pick();
      if (name != null && mounted) {
        original = null;
        change(card.copyWith(photo: name));
      }
    } catch (_) {
      if (mounted) notice(context, s.error);
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Future<void> removeBackground() async {
    final s = Strings.of(context);
    final before = card.photo;
    if (before == null) return;
    setState(() => picking = true);
    try {
      final cutout = await ref
          .read(photoStoreProvider)
          .removeBackground(before);
      if (mounted && card.photo == before) {
        original = before;
        change(card.copyWith(photo: cutout));
      }
    } on PlatformException catch (e) {
      if (mounted) notice(context, e.code == 'noPerson' ? s.noPerson : s.error);
    } catch (_) {
      if (mounted) notice(context, s.error);
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Future<void> preview() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!form.currentState!.validate()) return;
    if (!await save() || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => Preview(card)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final c = lookupStrings(Locale(card.language));
    final canScript = card.language == 'en';
    final photo = ref.watch(photoStoreProvider).file(card.photo);
    // Everything a design thumbnail shows apart from its design. Guests
    // never appear on it.
    final look = jsonEncode(
      shown.copyWith(design: Design.ivory, guests: const []).toJson(),
    );
    Widget field(
      String key,
      String title,
      String value,
      String hint,
      ValueChanged<String> onChanged, {
      int limit = 40,
      bool required = true,
      int lines = 1,
    }) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          key: Key(key),
          initialValue: value,
          onChanged: onChanged,
          maxLength: limit,
          maxLines: lines,
          textDirection: rtl(card.language)
              ? TextDirection.rtl
              : TextDirection.ltr,
          textInputAction: lines == 1
              ? TextInputAction.next
              : TextInputAction.newline,
          decoration: InputDecoration(
            labelText: required ? title : '$title (${s.optional})',
            hintText: hint,
            counterText: '',
          ),
          validator: (value) =>
              required && (value ?? '').trim().isEmpty ? s.requiredField : null,
        ),
      );
    }

    return PopScope<bool>(
      canPop: canLeave || (!dirty && !wasSaved && !saving),
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || saving || canLeave) return;
        if (!dirty ||
            await confirm(context, s.discard, s.discardButton, s.cancel)) {
          if (mounted) close();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.edit),
          actions: [
            TextButton(
              key: const Key('save'),
              onPressed: saving ? null : () => save(leave: true),
              child: Text(s.save),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Form(
                key: form,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          color: const Color(0xfff4e9e2),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          child: SizedBox(
                            width: 166,
                            child: DecoratedBox(
                              decoration: const BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x3364402a),
                                    blurRadius: 10,
                                    offset: Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: InvitationCard(card, example: true),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 19),
                      Text(s.details, style: heading(21)),
                      const SizedBox(height: 15),
                      DropdownButtonFormField<Occasion>(
                        initialValue: card.occasion,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: s.event),
                        items: [
                          for (final e in Occasion.values)
                            DropdownMenuItem(value: e, child: Text(e.label(s))),
                        ],
                        onChanged: (x) {
                          if (x != null) change(card.copyWith(occasion: x));
                        },
                      ),
                      const SizedBox(height: 16),
                      field(
                        'first',
                        s.first,
                        card.first,
                        c.sampleOne,
                        (v) => change(card.copyWith(first: v)),
                        limit: 36,
                      ),
                      field(
                        'second',
                        s.second,
                        card.second,
                        c.sampleTwo,
                        (v) => change(card.copyWith(second: v)),
                        limit: 36,
                      ),
                      field(
                        'date',
                        s.date,
                        card.date,
                        c.sampleDate,
                        (v) => change(card.copyWith(date: v)),
                        limit: 50,
                      ),
                      field(
                        'venue',
                        s.venue,
                        card.venue,
                        c.sampleVenue,
                        (v) => change(card.copyWith(venue: v)),
                        limit: 86,
                        lines: 2,
                      ),
                      field(
                        'message',
                        s.message,
                        card.message,
                        c.invite,
                        (v) => change(card.copyWith(message: v)),
                        limit: 86,
                        lines: 2,
                        required: false,
                      ),
                      Row(
                        children: [
                          if (photo != null) ...[
                            CircleAvatar(
                              radius: 26,
                              backgroundImage: photoImage(photo),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                OutlinedButton.icon(
                                  key: const Key('photo'),
                                  onPressed: picking ? null : pickPhoto,
                                  icon: const Icon(
                                    Icons.add_a_photo_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    card.photo == null
                                        ? s.addPhoto
                                        : s.changePhoto,
                                  ),
                                ),
                                if (card.photo != null &&
                                    !PhotoStore.isCutout(card.photo))
                                  TextButton(
                                    key: const Key('removeBackground'),
                                    onPressed: picking
                                        ? null
                                        : removeBackground,
                                    child: Text(s.removeBackground),
                                  ),
                                if (PhotoStore.isCutout(card.photo) &&
                                    original != null)
                                  TextButton(
                                    key: const Key('restoreBackground'),
                                    onPressed: picking
                                        ? null
                                        : () {
                                            final photo = original;
                                            original = null;
                                            change(card.copyWith(photo: photo));
                                          },
                                    child: Text(s.restoreBackground),
                                  ),
                                if (card.photo != null)
                                  TextButton(
                                    key: const Key('removePhoto'),
                                    onPressed: picking
                                        ? null
                                        : () {
                                            original = null;
                                            change(card.copyWith(photo: null));
                                          },
                                    child: Text(s.removePhoto),
                                  ),
                                if (picking)
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (card.photo != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            s.photoNote,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      const SizedBox(height: 4),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.qr),
                        subtitle: card.qr ? Text(s.qrNote) : null,
                        value: card.qr,
                        onChanged: (v) => change(card.copyWith(qr: v)),
                      ),
                      const SizedBox(height: 10),
                      field(
                        'guests',
                        s.guests,
                        card.guests.join('\n'),
                        s.guestsHint,
                        (v) => change(
                          card.copyWith(guests: Invitation.parseGuests(v)),
                        ),
                        limit: 6000,
                        lines: 4,
                        required: false,
                      ),
                      const Divider(height: 30),
                      Text(s.style, style: heading(21)),
                      const SizedBox(height: 18),
                      DropdownButtonFormField<String>(
                        key: const Key('cardLanguage'),
                        isExpanded: true,
                        initialValue: card.language,
                        decoration: InputDecoration(labelText: s.cardLang),
                        items: [
                          for (final lang in languages.entries)
                            DropdownMenuItem(
                              value: lang.key,
                              child: Text(lang.value),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            change(
                              card.copyWith(
                                language: v,
                                lettering:
                                    v != 'en' &&
                                        card.lettering == Lettering.script
                                    ? Lettering.classic
                                    : card.lettering,
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      Text(
                        s.lettering,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Wrap(
                        spacing: 9,
                        children: [
                          for (final font in Lettering.values)
                            if (canScript || font != Lettering.script)
                              ChoiceChip(
                                selected: font == card.lettering,
                                label: Text(
                                  [s.classic, s.script, s.bold][font.index],
                                ),
                                onSelected: (_) =>
                                    change(card.copyWith(lettering: font)),
                              ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        s.collection,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final d in Design.forOccasion(shown.occasion))
                            Semantics(
                              button: true,
                              selected: card.design == d,
                              label: d.label(s),
                              excludeSemantics: true,
                              child: GestureDetector(
                                onTap: () => change(card.copyWith(design: d)),
                                child: Container(
                                  width: 88,
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      width: 2,
                                      color: card.design == d
                                          ? wine
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: Snapshot(
                                    id: (d, look),
                                    waitFor: photo == null
                                        ? null
                                        : photoImage(photo),
                                    child: InvitationCard(
                                      shown.copyWith(design: d),
                                      example: true,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: FilledButton.icon(
              key: const Key('preview'),
              onPressed: saving ? null : preview,
              icon: const Icon(Icons.visibility_outlined),
              label: Text(s.preview),
            ),
          ),
        ),
      ),
    );
  }
}
