import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/invitation/model.dart';
import 'photos.dart';

const deviceChannel = MethodChannel('com.sairatec.shaadistudio/files');

class LocalStore {
  const LocalStore();
  Future<String?> read(String key) =>
      deviceChannel.invokeMethod<String>('read', key);
  Future<void> write(String key, String value) =>
      deviceChannel.invokeMethod<void>('write', {'key': key, 'value': value});
}

class LibraryState {
  const LibraryState({
    this.cards = const [],
    this.language,
    this.readError = false,
  });
  final List<Invitation> cards;
  final String? language;
  final bool readError;

  static Future<LibraryState> load(LocalStore store) async {
    try {
      final data = jsonDecode(await store.read('cards.v1') ?? '[]') as List;
      final language = await store.read('language');
      return LibraryState(
        cards: data.map((e) => Invitation.fromJson(e)).toList(),
        language: languages.containsKey(language) ? language : null,
      );
    } catch (_) {
      // Leave unreadable data untouched. Never replace it with an empty list.
      return const LibraryState(readError: true);
    }
  }
}

final initialProvider = Provider<LibraryState>((ref) => const LibraryState());
final storeProvider = Provider<LocalStore>((ref) => const LocalStore());
final libraryProvider = NotifierProvider<Library, LibraryState>(Library.new);

class Library extends Notifier<LibraryState> {
  @override
  LibraryState build() => ref.watch(initialProvider);

  Future<void> setLanguage(String code) async {
    if (!languages.containsKey(code)) throw ArgumentError.value(code);
    await ref.read(storeProvider).write('language', code);
    state = LibraryState(
      cards: state.cards,
      language: code,
      readError: state.readError,
    );
  }

  Future<void> _persist(List<Invitation> cards) async {
    if (state.readError) throw StateError('Cannot overwrite unreadable data');
    await ref.read(storeProvider).write('cards.v1', jsonEncode(cards));
    state = LibraryState(
      cards: List.unmodifiable(cards),
      language: state.language,
    );
  }

  Future<void> save(Invitation card) =>
      _persist([card, ...state.cards.where((item) => item.id != card.id)]);
  Future<void> remove(String id) async {
    final photo = state.cards.where((item) => item.id == id).firstOrNull?.photo;
    await _persist(state.cards.where((item) => item.id != id).toList());
    // A copy of the card may still use the same photo.
    if (photo != null && !state.cards.any((item) => item.photo == photo)) {
      try {
        await ref.read(photoStoreProvider).delete(photo);
      } on Exception {
        // The next launch removes photos that no card uses.
      }
    }
  }
}
