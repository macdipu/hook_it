import 'package:material_ui/material_ui.dart';

/// The game's look (docs/06-controls-and-ux.md §7): a warm workshop with
/// chunky brass and paint, set in Lilita One.
ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: HookItColors.orange,
    brightness: Brightness.dark,
    surface: HookItColors.wood,
    primary: HookItColors.orange,
    onPrimary: Colors.white,
    secondary: HookItColors.teal,
  );
  final base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: HookItColors.wood,
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
  TextStyle? display(TextStyle? style) =>
      style?.copyWith(fontFamily: HookItFonts.display, letterSpacing: 0.4);
  final text = base.textTheme;
  return base.copyWith(
    textTheme: text.copyWith(
      displayMedium: display(text.displayMedium),
      headlineMedium: display(text.headlineMedium),
      headlineSmall: display(text.headlineSmall),
      titleLarge: display(text.titleLarge),
      titleMedium: display(text.titleMedium),
      labelLarge: display(text.labelLarge),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: HookItColors.panel,
      titleTextStyle: TextStyle(
        fontFamily: HookItFonts.display,
        fontSize: 24,
        color: HookItColors.ink,
      ),
      contentTextStyle: TextStyle(fontSize: 16, color: HookItColors.ink),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: HookItColors.panel,
      contentTextStyle: TextStyle(fontSize: 16, color: HookItColors.ink),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

/// Font families.
abstract final class HookItFonts {
  /// Titles, buttons and numbers.
  static const display = 'LilitaOne';
}

/// Fixed game colours used by the HUD and result screens.
abstract final class HookItColors {
  /// Earned stars and a moves counter still within the three-star limit.
  static const gold = Color(0xFFFFC83D);

  /// A moves counter past the limit, and unearned stars.
  static const spent = Color(0xFF8A8A8A);

  /// Translucent backing behind HUD controls over the play field.
  static const hudScrim = Color(0x66000000);

  /// The primary action.
  static const orange = Color(0xFFFF9427);

  /// Go: next, start.
  static const green = Color(0xFF55B948);

  /// Secondary actions.
  static const teal = Color(0xFF23A09A);

  /// Tools and quiet actions.
  static const slate = Color(0xFF5C6B7E);

  /// Dark wood, behind everything.
  static const wood = Color(0xFF2A1A11);

  /// Cream paper of panels.
  static const panel = Color(0xFFFFF0D2);

  /// The frame of panels.
  static const panelEdge = Color(0xFF8C5A2B);

  /// Text on panels.
  static const ink = Color(0xFF4A2C14);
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
