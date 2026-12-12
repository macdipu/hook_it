import 'package:material_ui/material_ui.dart';

/// Placeholder theme until the UI kit lands (M5, docs/08-art-and-audio.md §5).
/// Workshop palette: warm wood with a teal accent.
ThemeData buildTheme() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF2A8C8C),
      brightness: Brightness.dark,
    ),
  );
}
