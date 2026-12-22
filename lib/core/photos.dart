import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/invitation/model.dart';
import 'store.dart';

/// Couple photos, kept in the app's private storage: MainActivity.kt on
/// Android, StudioPhotos.swift on iOS.
///
/// Cards store only a file name. Without a folder, as in tests, there are no
/// photos and every operation does nothing.
class PhotoStore {
  const PhotoStore([this.dir]);
  final String? dir;

  /// The photo folder, or no photos where the native bridge is missing,
  /// as on a platform without one.
  static Future<PhotoStore> open() async {
    try {
      return PhotoStore(await deviceChannel.invokeMethod<String>('photoDir'));
    } on MissingPluginException {
      return const PhotoStore();
    } on PlatformException {
      return const PhotoStore();
    }
  }

  File? file(String? name) {
    if (dir == null || name == null || name.contains('/')) return null;
    return File('$dir/$name');
  }

  /// Opens the system photo picker. Returns the imported file name, or null
  /// when nothing was chosen.
  Future<String?> pick() => deviceChannel.invokeMethod<String>('pickPhoto');

  /// Keeps only the people in [name], on the device. Returns the new file
  /// name. Throws a PlatformException with code `noPerson` when the photo
  /// shows nobody.
  Future<String> removeBackground(String name) async =>
      (await deviceChannel.invokeMethod<String>('removeBackground', name))!;

  static bool isCutout(String? name) => name?.startsWith('cutout-') ?? false;

  Future<void> delete(String name) async {
    final target = file(name);
    if (target != null && await target.exists()) await target.delete();
  }

  /// Removes photos that no saved card refers to, such as a photo picked for
  /// a card that was then discarded.
  Future<void> sweep(Iterable<Invitation> cards) async {
    if (dir == null) return;
    final used = {for (final card in cards) card.photo};
    try {
      await for (final entry in Directory(dir!).list()) {
        final name = entry.uri.pathSegments.last;
        if (entry is File && !used.contains(name)) await entry.delete();
      }
    } on FileSystemException {
      // Leftover photos only take space; try again on the next launch.
    }
  }
}

/// Decodes at most 600 pixels wide: enough for a 1500 pixel export.
ImageProvider photoImage(File file) => ResizeImage(FileImage(file), width: 600);

final photoStoreProvider = Provider<PhotoStore>((ref) => const PhotoStore());
