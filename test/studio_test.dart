import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaadi_studio/core/links.dart';
import 'package:shaadi_studio/core/photos.dart';
import 'package:shaadi_studio/core/store.dart';
import 'package:shaadi_studio/features/editor/preview.dart';
import 'package:shaadi_studio/features/invitation/model.dart';
import 'package:shaadi_studio/features/invitation/card.dart';
import 'package:shaadi_studio/l10n/generated/strings.dart';
import 'package:shaadi_studio/main.dart';

class MemoryStore extends LocalStore {
  final data = <String, String>{};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async {
    data[key] = value;
  }
}

Future<MemoryStore> launch(
  WidgetTester tester, {
  String lang = 'en',
  double width = 390,
  List<Invitation> cards = const [],
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 844);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final store = MemoryStore();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        storeProvider.overrideWithValue(store),
        initialProvider.overrideWithValue(
          LibraryState(language: lang, cards: cards),
        ),
      ],
      child: const StudioApp(),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

void main() {
  const card = Invitation(
    id: '1',
    language: 'ur',
    design: Design.midnight,
    first: 'عائشہ',
    second: 'زین',
    date: 'شام ۷ بجے',
    venue: 'DHA & Garden, لاہور',
    message: 'دعوت',
    qr: true,
    occasion: Occasion.nikah,
  );
  test('Invitation and map location are lossless', () {
    expect(
      Invitation.fromJson(jsonDecode(jsonEncode(card))).toJson(),
      card.toJson(),
    );
    expect(card.mapLink.queryParameters['query'], card.venue);
    expect(card.mapLink.host, 'www.google.com');
  });
  test(
    'Library persists edits, language and deletion across restarts',
    () async {
      final store = MemoryStore();
      final scope = ProviderContainer(
        overrides: [storeProvider.overrideWithValue(store)],
      );
      addTearDown(scope.dispose);
      final library = scope.read(libraryProvider.notifier);
      await library.save(card);
      await library.save(card.copyWith(first: 'Mina'));
      await library.setLanguage('hi');
      final saved = await LibraryState.load(store);
      expect(saved.cards.single.first, 'Mina');
      expect(saved.language, 'hi');
      await library.remove(card.id);
      expect((await LibraryState.load(store)).cards, isEmpty);
    },
  );
  test('Corrupt local data is preserved', () async {
    final store = MemoryStore()..data['cards.v1'] = '{';
    final state = await LibraryState.load(store);
    expect(state.readError, isTrue);
    final scope = ProviderContainer(
      overrides: [
        storeProvider.overrideWithValue(store),
        initialProvider.overrideWithValue(state),
      ],
    );
    addTearDown(scope.dispose);
    await expectLater(
      scope.read(libraryProvider.notifier).save(card),
      throwsStateError,
    );
    expect(store.data['cards.v1'], '{');
  });
  test('PNG can be embedded into a PDF', () async {
    final Uint8List sample = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
    );
    final bytes = await invitationPdf(sample);
    expect(ascii.decode(bytes.take(4).toList()), '%PDF');
  });
  testWidgets('Language picker updates direction and persists choice', (
    tester,
  ) async {
    final store = await launch(tester);
    await tester.tap(find.byKey(const Key('language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-ur')));
    await tester.pumpAndSettle();
    expect(find.text('شادی اسٹوڈیو'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('شادی اسٹوڈیو'))),
      TextDirection.rtl,
    );
    expect(store.data['language'], 'ur');
  });
  for (final lang in languages.keys) {
    testWidgets('Gallery and editor fit a small phone in $lang', (
      tester,
    ) async {
      await launch(tester, lang: lang, width: 320);
      final s = lookupStrings(Locale(lang));
      await tester.tap(find.text(s.nikah).first);
      await tester.pumpAndSettle();
      // Rows are built only as they scroll into view.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('midnight')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('midnight')));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(6));
      final invite = tester
          .widgetList<InvitationCard>(find.byType(InvitationCard))
          .first;
      expect(invite.card.design, Design.midnight);
      expect(invite.card.occasion, Occasion.nikah);
      expect(invite.card.language, lang);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Validating, previewing and saving an invitation', (
    tester,
  ) async {
    final store = await launch(tester);
    await tester.tap(find.byKey(const Key('create')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('preview')));
    await tester.pumpAndSettle();
    expect(find.text('Please fill in this field'), findsNWidgets(4));
    for (final e in {
      'first': 'Amal',
      'second': 'Bilal',
      'date': '8 June · 7 PM',
      'venue': 'Lahore',
    }.entries) {
      final field = find.byKey(Key(e.key));
      await tester.ensureVisible(field);
      await tester.enterText(field, e.value);
    }
    await tester.tap(find.byKey(const Key('preview')));
    await tester.pumpAndSettle();
    expect(find.byType(Preview), findsOneWidget);
    expect(find.text('Amal'), findsOneWidget);
    expect(find.byKey(const Key('pdf')), findsOneWidget);
    expect((await LibraryState.load(store)).cards.single.first, 'Amal');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Amal & Bilal'), findsOneWidget);
  });
  test('Drafts saved before photos and guests still load', () {
    final old = card.toJson()
      ..remove('photo')
      ..remove('guests');
    final loaded = Invitation.fromJson(old);
    expect(loaded.photo, isNull);
    expect(loaded.guests, isEmpty);
    final full = card.copyWith(photo: 'photo-1.jpg', guests: ['Khan family']);
    expect(
      Invitation.fromJson(jsonDecode(jsonEncode(full))).toJson(),
      full.toJson(),
    );
    expect(full.copyWith(photo: null).photo, isNull);
    expect(full.copyWith(first: 'Mina').photo, 'photo-1.jpg');
  });
  test('Guest lists ignore blank lines and stay within the limit', () {
    expect(Invitation.parseGuests(' Khan family \n\n Ali '), [
      'Khan family',
      'Ali',
    ]);
    final many = List.generate(300, (i) => 'Guest $i').join('\n');
    expect(Invitation.parseGuests(many), hasLength(Invitation.maxGuests));
    expect(
      guestFileName(0, 'Khan / Ali: "family"'),
      '1 Khan - Ali- -family-.png',
    );
  });
  test('Every occasion lists every design once, suited designs first', () {
    for (final occasion in Occasion.values) {
      final designs = Design.forOccasion(occasion);
      expect(designs.toSet(), Design.values.toSet());
      expect(designs, hasLength(Design.values.length));
      final suited = designs.takeWhile((d) => d.suits.contains(occasion));
      expect(suited, isNotEmpty, reason: occasion.name);
      expect(
        designs.skip(suited.length).any((d) => d.suits.contains(occasion)),
        isFalse,
      );
    }
    for (final motif in Motif.values) {
      expect(Design.values.where((d) => d.motif == motif), isNotEmpty);
    }
  });
  test('Deleting a card removes its photo unless a copy uses it', () async {
    final dir = await Directory.systemTemp.createTemp('photos');
    addTearDown(() => dir.delete(recursive: true));
    final photos = PhotoStore(dir.path);
    await File('${dir.path}/a.jpg').writeAsString('a');
    await File('${dir.path}/stray.jpg').writeAsString('b');
    final scope = ProviderContainer(
      overrides: [
        storeProvider.overrideWithValue(MemoryStore()),
        photoStoreProvider.overrideWithValue(photos),
      ],
    );
    addTearDown(scope.dispose);
    final library = scope.read(libraryProvider.notifier);
    final original = card.copyWith(photo: 'a.jpg');
    await library.save(original);
    await library.save(original.copyWith(id: '2'));
    await photos.sweep(scope.read(libraryProvider).cards);
    expect(File('${dir.path}/stray.jpg').existsSync(), isFalse);
    await library.remove('1');
    expect(File('${dir.path}/a.jpg').existsSync(), isTrue);
    await library.remove('2');
    expect(File('${dir.path}/a.jpg').existsSync(), isFalse);
    expect(photos.file('../cards.json'), isNull);
  });
  testWidgets('A picked photo can be added and removed in the editor', (
    tester,
  ) async {
    var found = true;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      deviceChannel,
      (call) async => switch (call.method) {
        'pickPhoto' => 'photo-9.jpg',
        'removeBackground' when found => 'cutout-9.png',
        'removeBackground' => throw PlatformException(code: 'noPerson'),
        _ => null,
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        deviceChannel,
        null,
      ),
    );
    await launch(tester);
    await tester.tap(find.byKey(const Key('create')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('photo')));
    await tester.tap(find.byKey(const Key('photo')));
    await tester.pumpAndSettle();
    InvitationCard preview() =>
        tester.widgetList<InvitationCard>(find.byType(InvitationCard)).first;
    expect(preview().card.photo, 'photo-9.jpg');
    await tester.tap(find.byKey(const Key('removeBackground')));
    await tester.pumpAndSettle();
    expect(preview().card.photo, 'cutout-9.png');
    expect(find.byKey(const Key('removeBackground')), findsNothing);
    await tester.tap(find.byKey(const Key('restoreBackground')));
    await tester.pumpAndSettle();
    expect(preview().card.photo, 'photo-9.jpg');
    found = false;
    await tester.tap(find.byKey(const Key('removeBackground')));
    await tester.pumpAndSettle();
    expect(
      find.text(lookupStrings(const Locale('en')).noPerson),
      findsOneWidget,
    );
    expect(preview().card.photo, 'photo-9.jpg');
    await tester.tap(find.byKey(const Key('removePhoto')));
    await tester.pumpAndSettle();
    expect(preview().card.photo, isNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Preview personalises the card for each guest', (tester) async {
    const invite = Invitation(
      id: 'g',
      language: 'en',
      first: 'Amal',
      second: 'Bilal',
      date: '8 June',
      venue: 'Lahore',
      guests: ['Khan family', 'Ali'],
    );
    await launch(tester, cards: [invite]);
    await tester.tap(find.text('My cards'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Amal & Bilal'));
    await tester.pumpAndSettle();
    final guests = find.byKey(const Key('guests'));
    await tester.ensureVisible(guests);
    expect(find.text('Khan family\nAli'), findsOneWidget);
    await tester.tap(find.byKey(const Key('preview')));
    await tester.pumpAndSettle();
    expect(find.text('Dear Khan family'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Khan family'));
    await tester.pumpAndSettle();
    expect(find.text('Dear Khan family'), findsOneWidget);
    expect(find.byKey(const Key('saveAll')), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Everyone'));
    await tester.pumpAndSettle();
    expect(find.text('Dear Khan family'), findsNothing);
  });
  testWidgets('About opens the privacy policy', (tester) async {
    final opened = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      deviceChannel,
      (call) async {
        if (call.method == 'openUrl') opened.add(call.arguments);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        deviceChannel,
        null,
      ),
    );
    await launch(tester, width: 320);
    await tester.tap(find.byKey(const Key('about')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('privacy')));
    await tester.pumpAndSettle();
    expect(opened, [privacyPolicyUrl]);
    expect(Uri.parse(privacyPolicyUrl).scheme, 'https');
  });
  for (final choice in ['update-now', 'update-later']) {
    testWidgets('A store update is offered at launch: $choice', (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        deviceChannel,
        (call) async {
          calls.add(call.method);
          return call.method == 'checkUpdate' ? true : null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          deviceChannel,
          null,
        ),
      );
      await launch(tester, lang: 'ur');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('update')), findsOneWidget);
      expect(find.text('اپ ڈیٹ دستیاب ہے'), findsOneWidget);
      await tester.tap(find.byKey(Key(choice)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('update')), findsNothing);
      expect(calls, ['checkUpdate', if (choice == 'update-now') 'startUpdate']);
    });
  }
  testWidgets('No update dialog without a newer version', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      deviceChannel,
      (call) async => call.method == 'checkUpdate' ? false : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        deviceChannel,
        null,
      ),
    );
    await launch(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('update')), findsNothing);
  });
  testWidgets('Home draws each card once, then scrolls pictures', (
    tester,
  ) async {
    var built = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [storeProvider.overrideWithValue(MemoryStore())],
        child: const StudioApp(),
      ),
    );
    // Rows are built lazily: the first frame has the banner and the rows
    // near the screen, not all 18 designs.
    built = find.byType(InvitationCard).evaluate().length;
    expect(built, lessThan(10));
    await tester.pumpAndSettle();
    // Once drawn, every card is shown as a picture.
    expect(find.byType(InvitationCard), findsNothing);
    expect(find.byType(RawImage), findsWidgets);
    final list = find.byType(Scrollable).first;
    for (final dy in [-1500.0, -1500.0, 3000.0]) {
      await tester.drag(list, Offset(0, dy));
      await tester.pumpAndSettle();
      expect(find.byType(InvitationCard), findsNothing);
    }
    // Coming back reuses the stored pictures instead of drawing again.
    await tester.tap(find.text('Nikah'));
    await tester.pump();
    expect(find.byType(InvitationCard), findsWidgets);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wedding'));
    await tester.pump();
    expect(find.byType(InvitationCard), findsNothing);
  });
  testWidgets('Typing redraws only the large preview, not every design', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.byKey(const Key('create')));
    await tester.pumpAndSettle();
    // The design thumbnails are pictures; only the preview is live.
    expect(find.byType(InvitationCard), findsOneWidget);
    await tester.enterText(find.byKey(const Key('first')), 'Amal');
    await tester.pump();
    Finder onCards(String name) => find.descendant(
      of: find.byType(InvitationCard),
      matching: find.text(name),
    );
    expect(find.byType(InvitationCard), findsOneWidget);
    expect(onCards('Amal'), findsOneWidget);
    // After a pause, the thumbnails are drawn once with the new name.
    await tester.pump(const Duration(milliseconds: 700));
    expect(onCards('Amal').evaluate().length, greaterThan(1));
    await tester.pumpAndSettle();
    expect(find.byType(InvitationCard), findsOneWidget);
  });
  test('Startup works without the native bridge', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final photos = await PhotoStore.open();
    expect(photos.dir, isNull);
    expect(photos.file('a.jpg'), isNull);
    await photos.sweep(const []);
    expect((await LibraryState.load(const LocalStore())).readError, isTrue);
  });
}
