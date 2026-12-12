import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/game/render/atlas_data.dart';

import 'atlas_fixture.dart';

void main() {
  group('AtlasData.parse', () {
    test('reads meta and every frame field', () {
      final data = AtlasData.parse(
        atlasJson({
          'a': frameJson(x: 1, y: 2, blend: 'hardLight', pass: 'shading'),
        }, pxPerMetre: 96),
      );
      expect(data.tier, 'high');
      expect(data.pxPerMetre, 96);
      expect(data.image, 'test.atlas.png');
      final f = data.frames['a']!;
      expect(f.src, const Rect.fromLTWH(1, 2, 10, 10));
      expect(f.pass, 'shading');
      expect(f.blendMode, BlendMode.hardLight);
    });

    test('places the trimmed rect relative to the pivot, in metres', () {
      final f = AtlasData.parse(atlasJson({'a': frameJson()})).frames['a']!;
      // offset (3, 5) - pivot (8, 10) = (-5, -5) px; 10 px wide at 10 px/m.
      expect(f.destRelativeToPivot(10), const Rect.fromLTWH(-0.5, -0.5, 1, 1));
    });

    test('sprite size in metres is source size / px per metre', () {
      final f = AtlasData.parse(atlasJson({'a': frameJson()})).frames['a']!;
      expect(f.widthMetres(16), 1);
      expect(f.heightMetres(16), 1.25);
    });

    test('reads the committed common atlas of each tier', () {
      for (final (tier, ppm) in [
        ('high', 128.0),
        ('standard', 96.0),
        ('low', 64.0),
      ]) {
        final data = AtlasData.parse(
          File('assets/images/common/$tier/common.atlas.json')
              .readAsStringSync(),
        );
        expect(data.pxPerMetre, ppm, reason: tier);
        expect(data.frames, contains('common_payload_wood_box_00'));
        expect(data.frames, contains('common_payload_rubber_ball_albedo'));
      }
    });

    final bad = <String, String>{
      'not JSON': '{nope',
      'a list': '[]',
      'no meta': jsonEncode({'frames': <String, Object?>{}}),
      'wrong format': atlasJson({}, format: 'other/2'),
      'zero px per metre': atlasJson({}, pxPerMetre: 0),
      'frame missing a field': atlasJson({
        'a': {...frameJson()}..remove('pivotX'),
      }),
      'frame field of the wrong type': atlasJson({
        'a': {...frameJson(), 'w': 'ten'},
      }),
    };
    for (final MapEntry(key: name, value: source) in bad.entries) {
      test('throws FormatException for $name', () {
        expect(() => AtlasData.parse(source), throwsFormatException);
      });
    }
  });
}
