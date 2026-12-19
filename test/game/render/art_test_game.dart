import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';

import 'atlas_fixture.dart';

/// A bare game with a settable atlas, for scene art tests.
class ArtTestGame extends Forge2DGame<LevelWorld> implements AtlasProvider {
  /// Creates the game with [atlas], still loading when [atlasPending].
  ArtTestGame({this.atlas, this.atlasPending = false})
    : super(world: LevelWorld(), metersToPixels: 1);

  @override
  HookItAtlas? atlas;

  @override
  bool atlasPending;
}

/// Renders [game] once into a throwaway picture.
void renderOnce(Forge2DGame game) {
  final recorder = PictureRecorder();
  game.render(Canvas(recorder));
  recorder.endRecording().dispose();
}

/// An atlas at 128 px/m with a 1 m (128 px) square frame for each name in
/// [names]: trimmed rect 130 px with the 1 px border, pivot at the centre.
HookItAtlas sceneAtlas(Image image, Iterable<String> names) => HookItAtlas(
  data: AtlasData.parse(
    atlasJson({
      for (final n in names)
        n: frameJson(
          w: 130,
          h: 130,
          offsetX: 35,
          offsetY: 35,
          sourceW: 200,
          sourceH: 200,
          pivotX: 100,
          pivotY: 100,
        ),
    }),
  ),
  image: image,
);
