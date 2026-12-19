import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/game/components/payloads/payload_component.dart';
import 'package:hook_it/game/level_world.dart';
import 'package:hook_it/game/render/atlas_data.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/payload_art.dart';

import '../../render/atlas_fixture.dart';

/// A bare game with a settable atlas.
class _ArtGame extends Forge2DGame<LevelWorld> implements AtlasProvider {
  _ArtGame({this.atlas, this.atlasPending = false})
    : super(world: LevelWorld(), metersToPixels: 1);

  @override
  HookItAtlas? atlas;

  @override
  bool atlasPending;
}

void _renderOnce(Forge2DGame game) {
  final recorder = PictureRecorder();
  game.render(Canvas(recorder));
  recorder.endRecording().dispose();
}

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 64, height: 64);
  });

  HookItAtlas ballAtlas() => HookItAtlas(
    data: AtlasData.parse(
      atlasJson({
        'common_payload_rubber_ball_albedo': frameJson(),
        'common_payload_rubber_ball_shading': frameJson(blend: 'hardLight'),
        'common_payload_rubber_ball_shadow': frameJson(),
      }),
    ),
    image: image,
  );

  PayloadComponent ball() => PayloadComponent(
    id: 'p1',
    kind: PayloadKind.rubberBall,
    position: Vector2(5, 5),
  );

  testWithGame<_ArtGame>(
    'without an atlas the placeholder is drawn',
    _ArtGame.new,
    (game) async {
      final p = ball();
      await game.world.ensureAdd(p);
      game.update(1 / 60);
      expect(p.artResolved, isTrue);
      expect(p.art, isNull);
      _renderOnce(game);
      game.world.destroyPhysics();
    },
  );

  testWithGame<_ArtGame>(
    'a payload whose body was destroyed this tick draws nothing',
    _ArtGame.new,
    (game) async {
      final p = ball();
      await game.world.ensureAdd(p);
      game.update(1 / 60);
      // The rules destroy a lost payload's body in postStep; Flame removes
      // the component only on the next update.
      game.world.destroyBody(p.body);
      _renderOnce(game);
      game.world.destroyPhysics();
    },
  );

  testWithGame<_ArtGame>(
    'an atlas without frames for the kind falls back to the placeholder',
    () => _ArtGame(atlas: ballAtlas()),
    (game) async {
      final p = PayloadComponent(
        id: 'b1',
        kind: PayloadKind.woodBox,
        position: Vector2(5, 5),
      );
      await game.world.ensureAdd(p);
      expect(p.artResolved, isTrue);
      expect(p.art, isNull);
      _renderOnce(game);
      game.world.destroyPhysics();
    },
  );

  testWithGame<_ArtGame>(
    'waits for a pending atlas, then draws its sprites',
    () => _ArtGame(atlasPending: true),
    (game) async {
      final p = ball();
      await game.world.ensureAdd(p);
      game.update(1 / 60);
      expect(p.artResolved, isFalse);
      _renderOnce(game); // draws nothing yet, without errors

      game
        ..atlas = ballAtlas()
        ..atlasPending = false
        ..update(1 / 60);
      expect(p.artResolved, isTrue);
      expect(p.art, isA<RoundPayloadArt>());
      _renderOnce(game);
      game.world.destroyPhysics();
    },
  );

  testWithGame<_ArtGame>(
    'rendering never moves the body',
    () => _ArtGame(atlas: ballAtlas()),
    (game) async {
      final p = ball();
      await game.world.ensureAdd(p);
      game.update(1 / 60);
      final before = p.body.position.clone();
      final angle = p.body.angle;
      for (var i = 0; i < 5; i++) {
        _renderOnce(game);
      }
      expect(p.body.position, before);
      expect(p.body.angle, angle);
      game.world.destroyPhysics();
    },
  );
}
