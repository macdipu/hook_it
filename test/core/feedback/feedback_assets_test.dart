import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';

void main() {
  test('every sound has its files, and every file a sound', () {
    final files = Directory('assets/audio/sfx')
        .listSync()
        .map((f) => f.uri.pathSegments.last)
        .where((name) => name.endsWith('.wav'));
    expect(files.toSet(), {
      for (final sfx in Sfx.values)
        for (final f in sfx.files) '$f.wav',
    });
  });

  test('the menu music exists', () {
    expect(File('assets/audio/music/$kMenuMusic.m4a').existsSync(), isTrue);
  });

  test('stars rise', () {
    expect([0, 1, 2, 9].map(Sfx.star), [
      Sfx.star1,
      Sfx.star2,
      Sfx.star3,
      Sfx.star3,
    ]);
  });
}
