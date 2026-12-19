import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/fx/fx_curves.dart';

void main() {
  group('easing', () {
    test('easeOutCubic runs 0 to 1, clamped, front-loaded', () {
      expect(easeOutCubic(-1), 0);
      expect(easeOutCubic(0), 0);
      expect(easeOutCubic(1), 1);
      expect(easeOutCubic(2), 1);
      expect(easeOutCubic(0.5), greaterThan(0.5));
    });

    test('easeInQuad runs 0 to 1, clamped, back-loaded', () {
      expect(easeInQuad(0), 0);
      expect(easeInQuad(1), 1);
      expect(easeInQuad(0.5), 0.25);
      expect(easeInQuad(3), 1);
    });
  });

  group('recoilFraction', () {
    test('is 0 at rest, peaks at the end of the kick, returns home', () {
      expect(recoilFraction(0), 0);
      expect(recoilFraction(1), 0);
      expect(recoilFraction(-0.1), 0);
      expect(recoilFraction(1.5), 0);
      expect(recoilFraction(kLauncherRecoilKickFraction), closeTo(1, 1e-12));
    });

    test('rises through the kick and falls after it', () {
      const k = kLauncherRecoilKickFraction;
      expect(recoilFraction(k / 2), inExclusiveRange(0, 1));
      var last = 1.0;
      for (var t = k + 0.05; t < 1; t += 0.05) {
        final f = recoilFraction(t);
        expect(f, lessThan(last));
        last = f;
      }
    });
  });

  test('puffFrame swells, drifts, rises and fades out', () {
    final start = puffFrame(0);
    final end = puffFrame(1);
    expect(start.radius, kSteamPuffStartRadius);
    expect(start.opacity, 1);
    expect(start.drift, 0);
    expect(end.radius, closeTo(kSteamPuffEndRadius, 1e-12));
    expect(end.opacity, 0);
    expect(end.drift, closeTo(kSteamPuffDrift, 1e-12));
    expect(end.rise, kSteamPuffRise);
    expect(puffFrame(0.5).opacity, inExclusiveRange(0, 1));
  });

  test('approach eases towards the target, independent of frame rate', () {
    expect(approach(0, 1, 8, 0), 0);
    expect(approach(0, 1, 8, 10), closeTo(1, 1e-9));
    var a = 0.0;
    for (var i = 0; i < 4; i++) {
      a = approach(a, 1, 8, 0.025);
    }
    expect(a, closeTo(approach(0, 1, 8, 0.1), 1e-12));
  });

  group('anchorGlowBrightness', () {
    test('is dark at level 0', () {
      expect(anchorGlowBrightness(0, 0.3), 0);
    });

    test('pulses between the floor and full brightness', () {
      const p = kAnchorGlowPeriodSeconds;
      expect(anchorGlowBrightness(1, p / 4), closeTo(1, 1e-12));
      expect(
        anchorGlowBrightness(1, 3 * p / 4),
        closeTo(kAnchorGlowPulseMin, 1e-12),
      );
    });

    test('holds steady with reduced motion', () {
      final steady = [
        for (var s = 0.0; s < 2; s += 0.1)
          anchorGlowBrightness(1, s, reduceMotion: true),
      ];
      expect(steady.toSet(), hasLength(1));
      expect(steady.first, inExclusiveRange(kAnchorGlowPulseMin, 1));
    });
  });

  group('gear pop', () {
    test('swells to the peak, then shrinks to nothing', () {
      expect(gearPopScale(0), 1);
      expect(
        gearPopScale(kGearPopGrowFraction),
        closeTo(kGearPopPeakScale, 1e-12),
      );
      expect(gearPopScale(1), closeTo(0, 1e-12));
    });

    test('keeps scale 1 with reduced motion', () {
      for (final t in [0.0, 0.3, 0.7, 1.0]) {
        expect(gearPopScale(t, reduceMotion: true), 1);
      }
    });

    test('opacity holds, then fades to 0', () {
      expect(gearPopOpacity(0), 1);
      expect(gearPopOpacity(0.5), 1);
      expect(gearPopOpacity(0.75), closeTo(0.5, 1e-12));
      expect(gearPopOpacity(1), 0);
    });

    test('sparkles spread evenly, fly out and shrink, deterministically', () {
      final s0 = gearSparkles(0);
      final s1 = gearSparkles(1);
      expect(s0, hasLength(kGearSparkleCount));
      for (final s in s0) {
        expect(math.sqrt(s.dx * s.dx + s.dy * s.dy), closeTo(0, 1e-12));
        expect(s.radius, kGearSparkleRadius);
      }
      for (final s in s1) {
        expect(
          math.sqrt(s.dx * s.dx + s.dy * s.dy),
          closeTo(kGearSparkleReach, 1e-12),
        );
        expect(s.radius, 0);
      }
      expect(gearSparkles(0.4, turn: 1), gearSparkles(0.4, turn: 1));
    });
  });
}
