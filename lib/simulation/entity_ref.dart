/// Identity of level entities, shared by the simulation, levels and game.
library;

import 'package:meta/meta.dart';

/// The id of an entity, unique within a level (validator L002).
typedef EntityId = String;

/// What kind of thing an entity is.
enum EntityKind {
  launcher,
  payload,
  anchor,
  target,
  hazard,
  handle,
  mechanism,
  gear,
  solid,
  zone,
}

/// A typed reference to an entity; the `userData` of every physics body and
/// shape (docs/03-low-level-design.md §2.3).
@immutable
final class EntityRef implements Comparable<EntityRef> {
  /// Creates a reference to the entity [id] of the given [kind].
  const EntityRef(this.kind, this.id);

  /// The kind of entity.
  final EntityKind kind;

  /// The entity id from the level file.
  final EntityId id;

  /// Orders by [id], then [kind], so contact processing is deterministic.
  @override
  int compareTo(EntityRef other) {
    final byId = id.compareTo(other.id);
    return byId != 0 ? byId : kind.index.compareTo(other.kind.index);
  }

  @override
  bool operator ==(Object other) =>
      other is EntityRef && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);

  @override
  String toString() => '${kind.name}:$id';
}
