import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/scene3d_host.dart';
import 'package:meta/meta.dart';

/// Picks atlas art for a static scene body (launcher, anchor, gear, solid)
/// once the game's atlas has settled.
///
/// Visual only: it never reads or changes the body. While the atlas is
/// still loading nothing is drawn, so placeholders never flash; once it has
/// loaded (or failed, or the game has none) [resolveArt] is called once
/// with the atlas or `null`, and the component draws its art or its
/// placeholder from then on.
mixin SceneArtRendering on BodyComponent {
  bool _artSettled = false;

  /// Whether the 3D scene draws this component, so it draws nothing itself
  /// while that scene is on (ADR-0022). Flat effects return `false`.
  @protected
  bool get hasSceneModel => true;

  /// Whether [resolveArt] has run.
  bool get artResolved => _artSettled;

  /// Chooses the art from [atlas] (`null` when there is none).
  @protected
  void resolveArt(HookItAtlas? atlas);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _settle();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _settle();
  }

  void _settle() {
    if (_artSettled) return;
    final Object g = game;
    if (g is AtlasProvider && g.atlasPending) return;
    _artSettled = true;
    resolveArt(g is AtlasProvider ? g.atlas : null);
  }

  // A body destroyed in this tick (a falling platform or broken branch
  // leaving the level, a collected gear) is removed from the tree only at
  // the next update; reading its transform meanwhile crashes Box2D.
  @override
  void renderTree(Canvas canvas) {
    if (!_artSettled || (isLoaded && !body.isValid)) return;
    if (hasSceneModel && Scene3dHost.isOn(this)) return;
    super.renderTree(canvas);
  }
}
