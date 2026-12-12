/// Body components whose bodies are created eagerly by the level factory.
///
/// `BodyComponent` normally creates its body in `onLoad`, which runs
/// asynchronously when the component mounts. The factory instead creates
/// every body synchronously, in level-file order, so body creation is
/// deterministic and headless simulations (tests, replays) work without a
/// mounted game. When the component later loads, it reuses that body.
library;

import 'package:flame_forge2d/flame_forge2d.dart';

/// A [BodyComponent] whose body the level factory builds with [buildIn].
abstract class LevelBodyComponent extends BodyComponent {
  /// Creates the component; [paint] and [renderBody] are visual only.
  LevelBodyComponent({super.paint, super.renderBody, super.priority});

  Body? _built;

  /// Creates the physics body (and any extra bodies or joints) in [world].
  ///
  /// Called once, by [buildIn] or, for components that were not prebuilt,
  /// by [createBody].
  Body buildBody();

  /// Builds the body in [target] now and keeps it for [onLoad].
  Body buildIn(Forge2DWorld target) {
    world = target;
    return body = _built = buildBody();
  }

  /// Whether [buildIn] already created the body.
  bool get isBuilt => _built != null;

  @override
  Body createBody() {
    final built = _built;
    return built != null && built.isValid ? built : buildBody();
  }
}

/// Adds factory prebuilding to an existing [BodyComponent] subclass, such
/// as `AnchorComponent` or `LauncherComponent`.
mixin PrebuiltBody on BodyComponent {
  Body? _prebuilt;

  /// Builds the body in [target] now, with the superclass's `createBody`,
  /// and keeps it for [onLoad].
  Body buildIn(Forge2DWorld target) {
    world = target;
    return body = _prebuilt = super.createBody();
  }

  @override
  Body createBody() {
    final built = _prebuilt;
    return built != null && built.isValid ? built : super.createBody();
  }
}
