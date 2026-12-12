import 'package:material_ui/material_ui.dart';

/// Placeholder theme until the UI kit lands (M5, docs/08-art-and-audio.md §5).
/// Workshop palette: warm wood with a teal accent.
ThemeData buildTheme() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF2A8C8C),
      brightness: Brightness.dark,
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}

/// Fixed game colours used by the HUD and result screens.
abstract final class HookItColors {
  /// Earned stars and a moves counter still within the three-star limit.
  static const gold = Color(0xFFFFC83D);

  /// A moves counter past the limit, and unearned stars.
  static const spent = Color(0xFF8A8A8A);

  /// Translucent backing behind HUD controls over the play field.
  static const hudScrim = Color(0x66000000);
}

/// Layout sizes shared by screens (docs/06-controls-and-ux.md §2, §6).
abstract final class HookItSizes {
  /// The smallest touch target, in logical pixels.
  static const minTapTarget = 48.0;

  /// The widest a level tile in the level grid grows.
  static const levelTile = 112.0;

  /// The Reel button's side.
  static const reelButton = 88.0;

  /// The widest a content column grows on large screens.
  static const maxContentWidth = 480.0;

  /// The largest text scale the layouts are built for.
  static const maxTextScale = 1.3;
}
