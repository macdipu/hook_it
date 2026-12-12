import 'package:meta/meta.dart';

/// An immutable 2D point or size in metres, written as `[x, y]` in level
/// files (docs/05-level-format-spec.md).
@immutable
final class Vec2 {
  /// Creates a vector.
  const Vec2(this.x, this.y);

  /// Reads `[x, y]`.
  ///
  /// Throws a [FormatException] unless [json] is a list of two numbers.
  factory Vec2.fromJson(List<dynamic> json) => switch (json) {
    [final num x, final num y] => Vec2(x.toDouble(), y.toDouble()),
    _ => throw FormatException('Expected [x, y], got $json'),
  };

  /// The origin.
  static const zero = Vec2(0, 0);

  /// The x coordinate (m), +x is right.
  final double x;

  /// The y coordinate (m), +y is down.
  final double y;

  /// Writes `[x, y]`.
  List<double> toJson() => [x, y];

  @override
  bool operator ==(Object other) =>
      other is Vec2 && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '[$x, $y]';
}
