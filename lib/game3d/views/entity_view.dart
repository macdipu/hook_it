import 'package:hook_it/game3d/scene_assets.dart';
import 'package:hook_it/game3d/scene_node.dart';

/// What a view can read each frame.
class SceneFrame {
  /// Creates the frame at [seconds] since the level opened.
  const SceneFrame({
    required this.seconds,
    required this.dt,
    required this.reduceMotion,
  });

  /// Seconds since the level opened, for idle animation.
  final double seconds;

  /// Seconds since the last frame.
  final double dt;

  /// Whether to leave decorative motion out.
  final bool reduceMotion;
}

/// The models and tiles one level uses, loaded up front.
class SceneKit {
  /// Creates the kit from loaded [models].
  const SceneKit(this.models);

  /// Models by file name.
  final Map<String, SceneModel> models;

  /// The model called [name]; it must have been loaded.
  SceneModel operator [](String name) => models[name]!;
}

/// The 3D look of one level entity.
///
/// Reads the entity's component and body, never changes them. [sync] moves
/// the nodes; it is not called once the entity is [isGone].
abstract class EntityView {
  /// The meshes of this view.
  List<SceneNode> get nodes;

  /// Whether the entity has left the level (destroyed, collected).
  bool get isGone;

  /// Moves [nodes] to where the entity is now.
  void sync(SceneFrame frame);
}
