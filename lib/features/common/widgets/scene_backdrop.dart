import 'package:hook_it/game/render/world_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Pictures rendered in Blender (`tool/art/`), for menus.
abstract final class UiArt {
  /// The key art of the home screen.
  static const home = 'assets/images/ui/home.jpg';

  /// The room of [theme], also the backdrop of its levels.
  static String room(WorldTheme theme) =>
      'assets/models/backdrops/${theme.name}.jpg';

  /// The icon of a model, by its file name.
  static String icon(String model) => 'assets/images/ui/$model.png';
}

/// A full-screen picture with a dark veil, behind a menu.
class SceneBackdrop extends StatelessWidget {
  /// Creates the backdrop showing [image] behind [child].
  const SceneBackdrop({
    required this.image,
    required this.child,
    this.veil = const [Color(0x99100804), Color(0xCC100804)],
    this.alignment = Alignment.center,
    super.key,
  });

  /// The asset path.
  final String image;

  /// The screen.
  final Widget child;

  /// Colours of the veil, top to bottom.
  final List<Color> veil;

  /// Which part of the picture stays in view.
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      image: DecorationImage(
        image: AssetImage(image),
        fit: BoxFit.cover,
        alignment: alignment,
      ),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: veil,
        ),
      ),
      child: child,
    ),
  );
}
