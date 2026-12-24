import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:flame_3d/core.dart';
import 'package:flame_3d/resources.dart';
import 'package:hook_it/game3d/scene_constants.dart';
import 'package:hook_it/game3d/scene_material.dart';

/// Builds the meshes that depend on the level file.
abstract final class MeshBuilder {
  static final Map<String, Mesh> _cache = {};

  /// A bevelled box of [width] x [height] metres, tiled with whole tiles.
  ///
  /// With [grain] the texture runs along the longer side, like a sawn beam,
  /// and is stretched to twice its width.
  static Mesh box(
    double width,
    double height, {
    double front = kSceneSolidFront,
    double back = kSceneSolidBack,
    bool grain = false,
  }) => _cache.putIfAbsent('box $width $height $front $back $grain', () {
    final hw = width / 2;
    final hh = height / 2;
    // A tile is as wide as the thin side, so beams show whole tiles.
    final tile = math.min(width, height).clamp(0.3, 1.0);
    final upright = grain && height > width;
    final tileX = grain && !upright ? tile * 2 : tile;
    final tileY = upright ? tile * 2 : tile;
    final nx = math.max(1, (width / tileX).round()) / width;
    final ny = math.max(1, (height / tileY).round()) / height;
    return prism(
      [Vector2(-hw, -hh), Vector2(hw, -hh), Vector2(hw, hh), Vector2(-hw, hh)],
      front: front,
      back: back,
      uv: (p) {
        final u = (p.x + hw) * nx;
        final v = (hh - p.y) * ny;
        return upright ? Vector2(v, u) : Vector2(u, v);
      },
    );
  });

  /// Extrudes the convex outline [points] (scene axes, counter-clockwise)
  /// from [back] to [front] with a bevelled front edge.
  static Mesh prism(
    List<Vector2> points, {
    required Vector2 Function(Vector2 p) uv,
    double front = kSceneSolidFront,
    double back = kSceneSolidBack,
    double bevel = kSceneBevel,
  }) {
    final vertices = <Vertex>[];
    final indices = <int>[];
    void add(Vector3 p, Vector2 t, Vector3 n, double shade) => vertices.add(
      Vertex(
        position: p,
        texCoord: t,
        normal: n,
        color: Color.from(alpha: 1, red: shade, green: shade, blue: shade),
      ),
    );
    void quad(int a) => indices.addAll([a, a + 1, a + 2, a, a + 2, a + 3]);

    final n = points.length;
    final normals = [
      for (var i = 0; i < n; i++)
        () {
          final d = points[(i + 1) % n] - points[i];
          return Vector2(d.y, -d.x)..normalize();
        }(),
    ];
    // Mitred corners of the inset front face.
    final inset = [
      for (var i = 0; i < n; i++)
        () {
          final a = normals[(i + n - 1) % n];
          final b = normals[i];
          final m = (a + b)..normalize();
          final cos = math.max(m.dot(b), 0.3);
          return points[i] - m * (bevel / cos);
        }(),
    ];

    final z = Vector3(0, 0, 1);
    for (final p in inset) {
      add(Vector3(p.x, p.y, front), uv(p), z, 1);
    }
    for (var i = 1; i < n - 1; i++) {
      indices.addAll([0, i, i + 1]);
    }
    for (var i = 0; i < n; i++) {
      final j = (i + 1) % n;
      final side = Vector3(normals[i].x, normals[i].y, 0);
      final slope = (side + z)..normalize();
      final p = points[i];
      final q = points[j];
      quad(vertices.length);
      add(Vector3(inset[i].x, inset[i].y, front), uv(inset[i]), slope, 1);
      add(Vector3(inset[j].x, inset[j].y, front), uv(inset[j]), slope, 1);
      add(Vector3(q.x, q.y, front - bevel), uv(q), slope, 1);
      add(Vector3(p.x, p.y, front - bevel), uv(p), slope, 1);
      final length = p.distanceTo(q);
      final repeats = math.max(1, (length / 2).round()).toDouble();
      quad(vertices.length);
      // Darker towards the wall: cheap ambient occlusion.
      add(Vector3(p.x, p.y, front - bevel), Vector2(0, 0), side, 1);
      add(Vector3(q.x, q.y, front - bevel), Vector2(repeats, 0), side, 1);
      add(Vector3(q.x, q.y, back), Vector2(repeats, 1), side, 0.4);
      add(Vector3(p.x, p.y, back), Vector2(0, 1), side, 0.4);
    }
    return _mesh(vertices, indices);
  }

  /// A flat picture of [width] x [height] metres facing the player.
  static Mesh picture(double width, double height) =>
      _cache.putIfAbsent('picture $width $height', () {
        final z = Vector3(0, 0, 1);
        final hw = width / 2;
        final hh = height / 2;
        return _mesh(
          [
            Vertex(
              position: Vector3(-hw, -hh, 0),
              texCoord: Vector2(0, 1),
              normal: z,
            ),
            Vertex(
              position: Vector3(hw, -hh, 0),
              texCoord: Vector2(1, 1),
              normal: z,
            ),
            Vertex(
              position: Vector3(hw, hh, 0),
              texCoord: Vector2(1, 0),
              normal: z,
            ),
            Vertex(
              position: Vector3(-hw, hh, 0),
              texCoord: Vector2(0, 0),
              normal: z,
            ),
          ],
          [0, 1, 2, 0, 2, 3],
        );
      });

  /// A unit cylinder along x: radius 1, from x = 0 to x = 1.
  static Mesh cylinder({int sides = 8}) =>
      _cache.putIfAbsent('cylinder $sides', () {
        final vertices = <Vertex>[];
        final indices = <int>[];
        for (var i = 0; i <= sides; i++) {
          final a = i / sides * 2 * math.pi;
          final n = Vector3(0, math.cos(a), math.sin(a));
          for (final x in const [0.0, 1.0]) {
            vertices.add(
              Vertex(
                position: Vector3(x, n.y, n.z),
                texCoord: Vector2(0.1, 0.5),
                normal: n,
              ),
            );
          }
          if (i < sides) {
            final k = i * 2;
            indices.addAll([k, k + 1, k + 3, k, k + 3, k + 2]);
          }
        }
        return _mesh(vertices, indices);
      });

  /// A row of [count] spikes, [width] x [height] metres, standing on
  /// `-height / 2`.
  static Mesh spikes(double width, double height, int count) =>
      _cache.putIfAbsent('spikes $width $height $count', () {
        final vertices = <Vertex>[];
        final indices = <int>[];
        final step = width / count;
        const rows = 2;
        for (var row = 0; row < rows; row++) {
          final z = 0.05 - row * 0.34;
          for (var i = 0; i < count; i++) {
            final cx = -width / 2 + (i + 0.5) * step;
            final r = step * 0.5;
            const depth = 0.17;
            final base = -height / 2;
            final tip = Vector3(cx, height / 2, z);
            final ring = [
              Vector3(cx - r, base, z),
              Vector3(cx, base, z + depth),
              Vector3(cx + r, base, z),
              Vector3(cx, base, z - depth),
            ];
            for (var k = 0; k < 4; k++) {
              final a = ring[k];
              final b = ring[(k + 1) % 4];
              final n = (b - a).cross(tip - a)..normalize();
              final s = vertices.length;
              Vertex v(Vector3 p, double shade) => Vertex(
                position: p,
                texCoord: Vector2(0.1, 0.5),
                normal: n,
                color: Color.from(
                  alpha: 1,
                  red: shade,
                  green: shade,
                  blue: shade,
                ),
              );
              vertices.addAll([v(a, 0.5), v(b, 0.5), v(tip, 1)]);
              indices.addAll([s, s + 1, s + 2]);
            }
          }
        }
        return _mesh(vertices, indices);
      });

  static Mesh _mesh(List<Vertex> vertices, List<int> indices) => Mesh()
    ..addSurface(
      Surface(
        vertices: vertices,
        indices: indices,
        material: SceneMaterial.shared,
      ),
    );
}
