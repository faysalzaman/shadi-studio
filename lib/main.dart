import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/photos.dart';
import 'core/store.dart';
import 'core/theme.dart';
import 'features/gallery/home.dart';
import 'l10n/generated/strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final family in [
      'fraunces',
      'dmsans',
      'greatvibes',
      'notonaskharabic',
      'notosansdevanagari',
    ]) {
      yield LicenseEntryWithLineBreaks([
        family,
      ], await rootBundle.loadString('assets/fonts/$family-LICENSE.txt'));
    }
    yield LicenseEntryWithLineBreaks(
      ['MediaPipe Selfie Segmenter'],
      await rootBundle.loadString('assets/models/selfie_segmenter-LICENSE.txt'),
    );
    yield LicenseEntryWithLineBreaks([
      'LiteRT',
    ], await rootBundle.loadString('assets/models/litert-LICENSE.txt'));
  });
  final initial = await LibraryState.load(const LocalStore());
  final photos = await PhotoStore.open();
  if (!initial.readError) unawaited(photos.sweep(initial.cards));
  runApp(
    ProviderScope(
      overrides: [
        initialProvider.overrideWithValue(initial),
        photoStoreProvider.overrideWithValue(photos),
      ],
      child: const StudioApp(),
    ),
  );
}

class StudioApp extends ConsumerWidget {
  const StudioApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(libraryProvider.select((state) => state.language));
    return MaterialApp(
      title: 'Shaadi Wedding Card Maker',
      debugShowCheckedModeBanner: false,
      theme: studioTheme(),
      locale: lang == null ? null : Locale(lang),
      supportedLocales: Strings.supportedLocales,
      localizationsDelegates: Strings.localizationsDelegates,
      localeListResolutionCallback: (preferred, supported) {
        for (final locale in preferred ?? const <Locale>[]) {
          if (supported.contains(Locale(locale.languageCode))) {
            return Locale(locale.languageCode);
          }
        }
        return const Locale('en');
      },
      home: const Home(),
    );
  }
}
