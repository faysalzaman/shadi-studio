import 'package:material_ui/material_ui.dart';

import '../features/invitation/model.dart';

const wine = Color(0xff801f3c),
    ink = Color(0xff321b26),
    paper = Color(0xfffffaf6),
    roseTint = Color(0xfff9e5e8);
TextStyle heading(double size, {Color color = ink}) => TextStyle(
  fontFamily: 'Fraunces',
  fontFamilyFallback: fallbacks,
  fontSize: size,
  fontWeight: FontWeight.w500,
  color: color,
  height: 1.26,
  letterSpacing: -.35,
);
ThemeData studioTheme() {
  final colors = ColorScheme.fromSeed(
    seedColor: wine,
    primary: wine,
    surface: paper,
    onSurface: ink,
  );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: Color(0xffe9d9d6)),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'DM',
    fontFamilyFallback: fallbacks,
    scaffoldBackgroundColor: paper,
    colorScheme: colors,
    appBarTheme: AppBarThemeData(
      backgroundColor: paper,
      foregroundColor: ink,
      centerTitle: false,
      titleTextStyle: heading(21),
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      border: border,
      enabledBorder: border,
      filled: true,
      fillColor: Colors.white,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: wine, width: 1.4),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 50),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          fontFamily: 'DM',
          fontFamilyFallback: fallbacks,
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

void notice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<bool> confirm(
  BuildContext context,
  String message,
  String action,
  String cancel,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(message, style: heading(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
