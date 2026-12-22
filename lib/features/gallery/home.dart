import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/links.dart';
import '../../core/photos.dart';
import '../../core/snapshot.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../core/updates.dart';
import '../../l10n/generated/strings.dart';
import '../editor/editor.dart';
import '../invitation/art.dart';
import '../invitation/card.dart';
import '../invitation/model.dart';

class Home extends ConsumerStatefulWidget {
  const Home({super.key});
  @override
  ConsumerState<Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home> {
  int page = 0;
  Occasion event = Occasion.wedding;

  @override
  void initState() {
    super.initState();
    // Home lives for the whole session, so this asks the store once a launch.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) StoreUpdate.offer(context);
    });
  }

  void open(Invitation card) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => Editor(card)),
    );
    if (saved == true && mounted) setState(() => page = 1);
  }

  Future<void> languagePicker() async {
    final s = Strings.of(context);
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.language, style: heading(22)),
              const SizedBox(height: 8),
              for (final e in languages.entries)
                ListTile(
                  key: ValueKey('language-${e.key}'),
                  title: Text(e.value, style: const TextStyle(fontSize: 19)),
                  trailing: e.key == s.localeName
                      ? const Icon(Icons.check_circle, color: wine)
                      : null,
                  onTap: () => Navigator.pop(sheet, e.key),
                ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || !mounted) return;
    try {
      await ref.read(libraryProvider.notifier).setLanguage(selected);
    } catch (_) {
      if (mounted) notice(context, s.error);
    }
  }

  Future<void> about() async {
    final s = Strings.of(context);
    Future<void> open(String url) async {
      try {
        await deviceChannel.invokeMethod<void>('openUrl', url);
      } catch (_) {
        if (mounted) notice(context, s.error);
      }
    }

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.about, style: heading(22)),
            const SizedBox(height: 8),
            ListTile(
              key: const Key('privacy'),
              leading: const Icon(Icons.privacy_tip_outlined, color: wine),
              title: Text(s.privacyPolicy),
              onTap: () {
                Navigator.pop(sheet);
                open(privacyPolicyUrl);
              },
            ),
            ListTile(
              leading: const Icon(Icons.mail_outline, color: wine),
              title: Text(s.contact),
              subtitle: const Text(contactEmail),
              onTap: () {
                Navigator.pop(sheet);
                open('mailto:$contactEmail');
              },
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined, color: wine),
              title: Text(s.licenses),
              onTap: () {
                Navigator.pop(sheet);
                showLicensePage(context: context, applicationName: s.title);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  /// A design in the gallery, as a picture of the card with its name.
  Widget designTile(Design d, Strings s, void Function(Design) create) =>
      Semantics(
        button: true,
        label: '${d.label(s)} · ${event.label(s)}',
        excludeSemantics: true,
        child: InkWell(
          key: ValueKey(d.name),
          borderRadius: BorderRadius.circular(12),
          onTap: () => create(d),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: cardShadow,
                child: Snapshot(
                  id: ('design', d, event, s.localeName),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: InvitationCard(
                      Invitation(
                        id: 'sample',
                        language: s.localeName,
                        design: d,
                        occasion: event,
                      ),
                      example: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      d.label(s),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(Icons.arrow_forward, size: 17, color: wine),
                ],
              ),
            ],
          ),
        ),
      );

  /// A saved card in My cards.
  Widget draftTile(Invitation card, Strings s) {
    final photo = ref.read(photoStoreProvider).file(card.photo);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xfff0e3dd)),
        ),
        child: InkWell(
          onTap: () => open(card),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SizedBox(
                  width: 69,
                  child: Snapshot(
                    id: jsonEncode(card.toJson()),
                    waitFor: photo == null ? null : photoImage(photo),
                    child: InvitationCard(card, example: true),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.names.isEmpty ? s.untitled : card.names,
                        style: heading(18),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        card.occasion.label(s),
                        style: const TextStyle(color: wine),
                      ),
                      if (card.date.isNotEmpty)
                        Text(
                          card.date,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: s.options,
                  onSelected: (action) async {
                    if (action == 'copy') {
                      open(card.copyWith(id: Invitation.newId()));
                      return;
                    }
                    if (await confirm(
                          context,
                          s.confirmDelete,
                          s.delete,
                          s.cancel,
                        ) &&
                        mounted) {
                      try {
                        await ref
                            .read(libraryProvider.notifier)
                            .remove(card.id);
                      } catch (_) {
                        if (mounted) notice(context, s.error);
                      }
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'copy', child: Text(s.copy)),
                    PopupMenuItem(value: 'delete', child: Text(s.delete)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final state = ref.watch(libraryProvider);
    void create([Design d = Design.ivory]) => open(
      Invitation(
        id: Invitation.newId(),
        language: s.localeName,
        design: d,
        occasion: event,
        lettering: s.localeName == 'en' ? Lettering.script : Lettering.classic,
      ),
    );
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 20,
        title: Row(
          children: [
            const _Seal(),
            const SizedBox(width: 10),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(s.title, style: heading(25, color: wine)),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('about'),
            tooltip: s.about,
            onPressed: about,
            icon: const Icon(Icons.info_outline),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: TextButton.icon(
              key: const Key('language'),
              onPressed: languagePicker,
              icon: const Icon(Icons.language, size: 19),
              label: Text(s.localeName.toUpperCase()),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xfff5ebe7),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            // Built lazily, a row at a time, so only cards near the screen
            // exist. Each card is drawn once into a picture: see Snapshot.
            child: CustomScrollView(
              key: PageStorageKey(page),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  sliver: SliverList.list(
                    children: [
                      if (state.readError)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(s.loadFailed),
                        ),
                      if (page == 0) ...[
                        _HeroBanner(
                          onCreate: () => create(),
                          language: s.localeName,
                          event: event,
                        ),
                        const SizedBox(height: 24),
                        Text(s.collection, style: heading(23)),
                        const SizedBox(height: 13),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final e in Occasion.values)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: 8,
                                  ),
                                  child: ChoiceChip(
                                    label: Text(e.label(s)),
                                    selected: e == event,
                                    showCheckmark: false,
                                    selectedColor: wine,
                                    shape: const StadiumBorder(),
                                    side: BorderSide(
                                      color: e == event
                                          ? wine
                                          : const Color(0xffdecfc9),
                                    ),
                                    labelStyle: TextStyle(
                                      color: e == event ? Colors.white : ink,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    onSelected: (_) =>
                                        setState(() => event = e),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ] else ...[
                        Text(s.drafts, style: heading(28)),
                        const SizedBox(height: 20),
                        if (state.cards.isEmpty && !state.readError) ...[
                          const SizedBox(height: 70),
                          const Icon(
                            Icons.mail_outline_rounded,
                            size: 60,
                            color: wine,
                          ),
                          const SizedBox(height: 15),
                          Text(
                            s.empty,
                            textAlign: TextAlign.center,
                            style: heading(19),
                          ),
                          const SizedBox(height: 24),
                          Center(
                            child: FilledButton.icon(
                              onPressed: () => create(),
                              icon: const Icon(Icons.add),
                              label: Text(s.start),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  sliver: page == 0
                      ? SliverLayoutBuilder(
                          builder: (context, box) {
                            final width = box.crossAxisExtent;
                            final n = width > 630 ? 3 : 2;
                            final tile = (width - 16 * (n - 1)) / n;
                            final designs = Design.forOccasion(event);
                            final rows = (designs.length / n).ceil();
                            return SliverList.builder(
                              itemCount: rows,
                              itemBuilder: (context, row) => Padding(
                                padding: EdgeInsets.only(
                                  bottom: row == rows - 1 ? 0 : 20,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (var i = 0; i < n; i++) ...[
                                      if (i > 0) const SizedBox(width: 16),
                                      SizedBox(
                                        width: tile,
                                        child: row * n + i < designs.length
                                            ? designTile(
                                                designs[row * n + i],
                                                s,
                                                create,
                                              )
                                            : null,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        )
                      : SliverList.builder(
                          itemCount: state.cards.length,
                          itemBuilder: (context, i) =>
                              draftTile(state.cards[i], s),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: paper,
        indicatorColor: roseTint,
        height: 72,
        selectedIndex: page,
        onDestinationSelected: (i) => setState(() => page = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard_rounded, color: wine),
            label: s.browse,
          ),
          NavigationDestination(
            icon: const Icon(Icons.folder_open_outlined),
            selectedIcon: const Icon(Icons.folder_rounded, color: wine),
            label: s.drafts,
          ),
        ],
      ),
    );
  }
}

const cardShadow = BoxDecoration(
  borderRadius: BorderRadius.all(Radius.circular(12)),
  boxShadow: [
    BoxShadow(color: Color(0x1e6b4539), offset: Offset(0, 4), blurRadius: 12),
  ],
);

class _Seal extends StatelessWidget {
  const _Seal();
  @override
  Widget build(BuildContext context) => Container(
    width: 35,
    height: 35,
    decoration: const BoxDecoration(shape: BoxShape.circle, color: wine),
    child: const Icon(
      Icons.local_florist_outlined,
      color: Color(0xffffd8a2),
      size: 23,
    ),
  );
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.onCreate,
    required this.language,
    required this.event,
  });
  final VoidCallback onCreate;
  final String language;
  final Occasion event;
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff671731), Color(0xff942a42), Color(0xffaf4850)],
          ),
        ),
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Positioned.fill(
              child: Transform.flip(
                flipX: rtl(language),
                child: const Snapshot(
                  id: 'medallion',
                  child: CustomPaint(painter: _Medallion()),
                ),
              ),
            ),
            PositionedDirectional(
              end: 16,
              width: 108,
              child: Transform.rotate(
                angle: .15,
                child: DecoratedBox(
                  decoration: cardShadow,
                  child: Snapshot(
                    id: ('hero', language, event),
                    child: InvitationCard(
                      Invitation(
                        id: 'example',
                        language: language,
                        design: Design.ivory,
                        occasion: event,
                      ),
                      example: true,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(19, 23, 133, 23),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.hero, style: heading(23, color: Colors.white)),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    key: const Key('create'),
                    onPressed: onCreate,
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(s.start),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xffffefda),
                      foregroundColor: wine,
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      textStyle: const TextStyle(
                        fontFamily: 'DM',
                        fontFamilyFallback: fallbacks,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Medallion extends CustomPainter {
  const _Medallion();
  @override
  void paint(Canvas c, Size s) {
    for (final r in [90.0, 122.0, 167.0]) {
      PaperArt.rosette(
        c,
        Offset(s.width - 23, s.height * .8),
        r,
        const Color(0x40ffdfa6),
      );
    }
    PaperArt.rosette(c, Offset.zero, 65, const Color(0x28ffdfa6));
  }

  @override
  bool shouldRepaint(_Medallion old) => false;
}
