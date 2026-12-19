/// What a target accepts, as markers to draw over it
/// (docs/05-level-format-spec.md §3.4). Pure functions: no Flame, no
/// bodies.
library;

import 'package:flame/extensions.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/constants/ui_constants.dart';
import 'package:hook_it/simulation/entity_ref.dart';
import 'package:meta/meta.dart';

/// The tag prefix in `accepts` entries (`tag:<tag>`).
const String kAcceptsTagPrefix = 'tag:';

/// One thing a target accepts.
@immutable
sealed class TargetMarker {
  const TargetMarker();
}

/// The target accepts a payload of [kind] (an `accepts` payload id).
final class PayloadKindMarker extends TargetMarker {
  /// Creates the marker for [kind].
  const PayloadKindMarker(this.kind);

  /// The payload kind whose glyph is drawn.
  final PayloadKind kind;

  @override
  bool operator ==(Object other) =>
      other is PayloadKindMarker && other.kind == kind;

  @override
  int get hashCode => kind.hashCode;

  @override
  String toString() => 'PayloadKindMarker(${kind.name})';
}

/// The target accepts payloads tagged [tag] (an `accepts` `tag:<tag>`).
final class TagMarker extends TargetMarker {
  /// Creates the marker for [tag].
  const TagMarker(this.tag);

  /// The tag, without the `tag:` prefix.
  final String tag;

  /// The letter drawn on the chip: the tag's first character, upper case,
  /// or `?` for an empty tag.
  String get letter => tag.isEmpty ? '?' : tag.substring(0, 1).toUpperCase();

  @override
  bool operator ==(Object other) => other is TagMarker && other.tag == tag;

  @override
  int get hashCode => tag.hashCode;

  @override
  String toString() => 'TagMarker($tag)';
}

/// The target accepts [payloadId], which the level does not define.
final class UnknownPayloadMarker extends TargetMarker {
  /// Creates the marker for [payloadId].
  const UnknownPayloadMarker(this.payloadId);

  /// The `accepts` entry.
  final EntityId payloadId;

  @override
  bool operator ==(Object other) =>
      other is UnknownPayloadMarker && other.payloadId == payloadId;

  @override
  int get hashCode => payloadId.hashCode;

  @override
  String toString() => 'UnknownPayloadMarker($payloadId)';
}

/// The markers for a target's [accepts] list, in list order.
///
/// A payload id becomes a [PayloadKindMarker] of its kind in
/// [payloadKinds], or an [UnknownPayloadMarker] if it is not there; a
/// `tag:<t>` entry becomes a [TagMarker]. Equal markers (two payloads of
/// one kind, a repeated tag) are kept once. An empty [accepts] list
/// accepts every payload and gives no markers.
///
/// ```dart
/// targetMarkersFor(['p1', 'tag:iron'], {'p1': PayloadKind.woodBox});
/// // [PayloadKindMarker(woodBox), TagMarker(iron)]
/// ```
List<TargetMarker> targetMarkersFor(
  List<String> accepts,
  Map<EntityId, PayloadKind> payloadKinds,
) {
  final markers = <TargetMarker>{
    for (final entry in accepts)
      if (entry.startsWith(kAcceptsTagPrefix))
        TagMarker(entry.substring(kAcceptsTagPrefix.length))
      else if (payloadKinds[entry] case final kind?)
        PayloadKindMarker(kind)
      else
        UnknownPayloadMarker(entry),
  };
  return markers.toList(growable: false);
}

/// Centres of [count] markers for a target of [targetSize], in metres
/// relative to the target centre (target-local axes, y down).
///
/// The markers sit in one row, centred, [kTargetMarkerGap] above the
/// target's top edge.
List<Vector2> layoutTargetMarkers(int count, Vector2 targetSize) {
  final y = -targetSize.y / 2 - kTargetMarkerGap - kTargetMarkerRadius;
  final firstX = -(count - 1) * kTargetMarkerSpacing / 2;
  return [
    for (var i = 0; i < count; i++)
      Vector2(firstX + i * kTargetMarkerSpacing, y),
  ];
}
