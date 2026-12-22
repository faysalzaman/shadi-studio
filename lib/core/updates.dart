import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'store.dart';
import 'theme.dart';

/// Store updates: Google Play's in-app updates on Android, the App Store on
/// iOS. Shorebird patches are separate and install by themselves on restart.
abstract final class StoreUpdate {
  /// Whether the store has a newer version than this one. False when it
  /// can't tell, such as offline, in tests, or when installed from outside
  /// the store.
  static Future<bool> available() async {
    try {
      return await deviceChannel.invokeMethod<bool>('checkUpdate') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Starts Play's update screen on Android, or opens the App Store page.
  static Future<void> start() =>
      deviceChannel.invokeMethod<void>('startUpdate');

  /// Asks the store once and, if there is a newer version, offers it.
  static Future<void> offer(BuildContext context) async {
    if (!await available() || !context.mounted) return;
    final s = Strings.of(context);
    final update = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        key: const Key('update'),
        icon: const Icon(Icons.system_update_rounded),
        title: Text(s.updateTitle),
        content: Text(s.updateBody),
        actions: [
          TextButton(
            key: const Key('update-later'),
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(s.later),
          ),
          FilledButton(
            key: const Key('update-now'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(s.updateNow),
          ),
        ],
      ),
    );
    if (update != true || !context.mounted) return;
    try {
      await start();
    } on PlatformException {
      if (context.mounted) notice(context, s.error);
    }
  }
}
