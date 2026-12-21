import 'dart:ui';

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/components/mechanisms/button_component.dart';
import 'package:hook_it/game/components/mechanisms/gate_component.dart';
import 'package:hook_it/game/components/mechanisms/lever_component.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/components/mechanisms/platform_component.dart';
import 'package:hook_it/game/components/mechanisms/seesaw_component.dart';
import 'package:hook_it/game/components/mechanisms/spring_component.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:hook_it/levels/model/vec2.dart';

import '../../render/art_test_game.dart';

const List<String> _allFrames = [
  kLeverBaseFrame,
  kLeverArmFrame,
  kLeverHandleFrame,
  kGateFrame,
  kPlatformFrame,
  '${kButtonFrameBase}_00',
  '${kButtonFrameBase}_01',
  kSeesawPlankFrame,
  kSeesawPivotFrame,
  '${kSpringFrameBase}_00',
  '${kSpringFrameBase}_01',
  '${kSpringFrameBase}_02',
];

List<MechanismComponent> _mechanisms() => [
  LeverComponent(
    const LeverDef(
      id: 'lever',
      position: Vec2(3, 6.5),
      handleLength: 1.2,
      restAngle: -30,
      triggerAngle: 30,
    ),
  ),
  GateComponent(
    const GateDef(
      id: 'gate',
      position: Vec2(7.6, 15.9),
      size: Vec2(0.3, 2.2),
      openOffset: Vec2(0, -2.4),
      speed: 3,
    ),
  ),
  PlatformComponent(
    const PlatformDef(
      id: 'platform',
      position: Vec2(4, 4),
      size: Vec2(2, 0.3),
      movement: MovementDef(path: [Vec2(4, 4), Vec2(6, 4)], period: 2),
    ),
  ),
  ButtonComponent(
    const ButtonDef(
      id: 'button',
      position: Vec2(2, 10),
      size: Vec2(1, 0.3),
      massThreshold: 1,
    ),
  ),
  SeesawComponent(
    const SeesawDef(
      id: 'seesaw',
      position: Vec2(5, 12),
      size: Vec2(3, 0.2),
      pivot: Vec2(5, 12.1),
    ),
  ),
  SpringComponent(
    const SpringDef(id: 'spring', position: Vec2(8, 14), power: 5),
  ),
];

Object? _artOf(MechanismComponent m) => switch (m) {
  LeverComponent(:final art) => art,
  GateComponent(:final art) => art,
  PlatformComponent(:final art) => art,
  ButtonComponent(:final art) => art,
  SeesawComponent(:final art) => art,
  SpringComponent(:final art) => art,
  _ => throw StateError('no art for $m'),
};

void main() {
  late Image image;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    image = await createTestImage(width: 256, height: 256);
  });

  testWithGame<ArtTestGame>(
    'draws every mechanism from the atlas without moving bodies',
    () => ArtTestGame(atlas: sceneAtlas(image, _allFrames)),
    (game) async {
      final mechanisms = _mechanisms();
      await game.world.ensureAddAll(mechanisms);
      for (final m in mechanisms) {
        expect(_artOf(m), isNotNull, reason: m.id);
      }
      final before = [
        for (final m in mechanisms)
          (
            m.body.position.clone(),
            m.body.angle,
            m.body.linearVelocity.clone(),
          ),
      ];
      final button = mechanisms.whereType<ButtonComponent>().single;
      renderOnce(game);
      button.pressed = true;
      // Advance only the cosmetic clocks: a game update would step physics.
      for (final m in mechanisms) {
        m.update(0.1);
      }
      renderOnce(game);
      for (var i = 0; i < mechanisms.length; i++) {
        final m = mechanisms[i];
        expect(m.body.position, before[i].$1, reason: m.id);
        expect(m.body.angle, before[i].$2, reason: m.id);
        expect(m.body.linearVelocity, before[i].$3, reason: m.id);
      }
      game.world.destroyPhysics();
    },
  );

  testWithGame<ArtTestGame>(
    'without the frames every mechanism keeps its placeholder',
    () => ArtTestGame(atlas: sceneAtlas(image, [kLeverBaseFrame])),
    (game) async {
      final mechanisms = _mechanisms();
      await game.world.ensureAddAll(mechanisms);
      for (final m in mechanisms) {
        expect((m as SceneArtRendering).artResolved, isTrue, reason: m.id);
        expect(_artOf(m), isNull, reason: m.id);
      }
      renderOnce(game);
      game.world.destroyPhysics();
    },
  );

  testWithGame<ArtTestGame>(
    'nothing is drawn while the atlas is loading',
    () => ArtTestGame(atlasPending: true),
    (game) async {
      final lever = _mechanisms().first as LeverComponent;
      await game.world.ensureAdd(lever);
      expect(lever.artResolved, isFalse);
      game
        ..atlasPending = false
        ..update(0);
      expect(lever.artResolved, isTrue);
      expect(lever.art, isNull);
      game.world.destroyPhysics();
    },
  );

  testWithGame<ArtTestGame>(
    'the spring bounce restarts on each fire and is cosmetic',
    () => ArtTestGame(atlas: sceneAtlas(image, _allFrames)),
    (game) async {
      final spring = _mechanisms().last as SpringComponent;
      await game.world.ensureAdd(spring);
      expect(spring.secondsSinceFire, isNull);
      expect(spring.fire(10), isNotNull);
      game.update(0);
      expect(spring.secondsSinceFire, 0);
      game.update(0.1);
      expect(spring.secondsSinceFire, closeTo(0.1, 1e-9));
      expect(spring.lastFiredTick, 10);
      expect(spring.canFire(11), isFalse);
      game.world.destroyPhysics();
    },
  );

  test('the seesaw pivot is fixed in the plank frame', () {
    final seesaw = _mechanisms()[4] as SeesawComponent;
    expect(seesaw.localPivot.dx, closeTo(0, 1e-9));
    expect(seesaw.localPivot.dy, closeTo(0.1, 1e-9));
  });
}
