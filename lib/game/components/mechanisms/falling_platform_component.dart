import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:hook_it/core/constants/collision_categories.dart';
import 'package:hook_it/core/constants/physics_constants.dart';
import 'package:hook_it/game/components/mechanisms/mechanism_component.dart';
import 'package:hook_it/game/level_geometry.dart';
import 'package:hook_it/game/render/falling_platform_art.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';
import 'package:hook_it/game/render/scene_art_rendering.dart';
import 'package:hook_it/levels/model/entity_defs.dart';
import 'package:material_ui/material_ui.dart';

/// A platform that gives way under a payload (docs/05 §3.6, docs/04 §8.2).
///
/// It starts as a static box of [FallingPlatformDef.size], centred on
/// [FallingPlatformDef.position] and rotated by [FallingPlatformDef.angle].
/// The world rules drive it, only in `postStep`:
///
/// 1. When a payload first starts touching it (a `ContactBegan` in the
///    contact log), [touch] records that tick.
/// 2. [updateFall] turns it dynamic [delayTicks] ticks later
///    (`round(fallDelay × 60)`, so a `fallDelay` of 0 falls in the tick of
///    the touch). From then on it collides with payloads only
///    ([kMaskFallingPlatform]), so it drops through the level.
/// 3. When its centre leaves the world bounds (plus the out-of-bounds
///    margin), [discard] destroys it. It is not a payload, so leaving is
///    not a fail.
///
/// The hook ray sees it as a solid while it exists, falling or not. A reset
/// builds a fresh world, so the platform starts static again.
///
/// Drawn as a flat placeholder box; the art pass can draw from [centre],
/// [currentAngle], [platformSize], [isTouched], [isFalling] and [isGone]
/// without touching the body.
class FallingPlatformComponent extends MechanismComponent
    with SceneArtRendering {
  /// Creates the falling platform of [def].
  FallingPlatformComponent(this.def)
    : angleRad = degToRad(def.angle),
      delayTicks = (def.fallDelay * kTicksPerSecond).round(),
      super(paint: Paint()..color = const Color(0xFF9A7A4E));

  @override
  final FallingPlatformDef def;

  /// The rest angle in radians.
  final double angleRad;

  /// The ticks between the first touch and the fall.
  final int delayTicks;

  /// The platform art, or `null` to draw the placeholder.
  ///
  /// Set from the game's atlas when it settles; tests may set it directly.
  FallingPlatformArt? art;

  @override
  void resolveArt(HookItAtlas? atlas) =>
      art ??= FallingPlatformArt.resolve(atlas);

  @override
  void render(Canvas canvas) {
    final a = art;
    if (a == null) {
      super.render(canvas);
      return;
    }
    final size = platformSize;
    a.render(canvas, Size(size.x, size.y), cracked: isTouched);
  }

  int? _touchedTick;
  int? _fellTick;
  bool _gone = false;

  /// The tick a payload first touched the platform, or `null`.
  int? get touchedTick => _touchedTick;

  /// The tick the platform turned dynamic, or `null`.
  int? get fellTick => _fellTick;

  /// Whether a payload has touched the platform.
  bool get isTouched => _touchedTick != null;

  /// Whether the platform is falling (dynamic) or gone.
  bool get isFalling => _fellTick != null;

  /// Whether the platform left the level and its body was destroyed.
  bool get isGone => _gone;

  /// The size in metres, `(width, height)`.
  Vector2 get platformSize => def.size.vector;

  /// The current centre in metres (the start position once gone).
  Vector2 get centre => body.isValid ? body.position : def.position.vector;

  /// The current angle in radians (the rest angle once gone).
  double get currentAngle => body.isValid ? body.angle : angleRad;

  /// Ticks left before the fall, or `null` before the first touch.
  int? ticksUntilFallAt(int tick) {
    final touched = _touchedTick;
    if (touched == null) return null;
    final left = touched + delayTicks - tick;
    return left < 0 ? 0 : left;
  }

  /// Records that a payload touched the platform at [tick]; only the first
  /// touch counts.
  void touch(int tick) => _touchedTick ??= tick;

  /// Turns the platform dynamic once [delayTicks] have passed since the
  /// first touch. Returns `true` in the tick it starts falling. Call only
  /// outside the physics step.
  bool updateFall(int tick) {
    final touched = _touchedTick;
    if (touched == null || _fellTick != null || _gone) return false;
    if (tick - touched < delayTicks) return false;
    _fellTick = tick;
    body
      ..type = BodyType.dynamic
      ..isAwake = true;
    for (final shape in body.shapes) {
      shape.filter = Filter(
        categoryBits: kCategoryMechanism,
        maskBits: kMaskFallingPlatform,
      );
    }
    return true;
  }

  /// Destroys the platform's body and removes the component. Call only
  /// outside the physics step.
  void discard() {
    if (_gone) return;
    _gone = true;
    world.destroyBody(body);
    removeFromParent();
  }

  @override
  Body buildBody() => world.createBody(
    BodyDef(
      position: def.position.vector,
      rotation: Rot.fromAngle(angleRad),
      userData: ref,
    ),
  )..createShape(Polygon.box(def.size.x / 2, def.size.y / 2), partShape());
}
