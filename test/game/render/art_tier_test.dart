import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/art_tier.dart';

void main() {
  group('ArtTier.select', () {
    ArtTier pick(double dpr, double logical) =>
        ArtTier.select(devicePixelRatio: dpr, logicalPxPerMetre: logical);

    test('picks the smallest tier at or above the physical density', () {
      expect(pick(1, 40), ArtTier.low); // 40 px/m
      expect(pick(2, 32), ArtTier.low); // exactly 64
      expect(pick(2, 33), ArtTier.standard); // 66
      expect(pick(3, 32), ArtTier.standard); // exactly 96
      expect(pick(2.5, 40), ArtTier.high); // 100
      expect(pick(1, 128), ArtTier.high);
    });

    test('caps at high for denser screens', () {
      expect(pick(3, 108), ArtTier.high); // 1080 px wide phone = 324
    });

    test('an override (graphics quality) wins over the density', () {
      for (final tier in ArtTier.values) {
        expect(
          ArtTier.select(
            devicePixelRatio: 3,
            logicalPxPerMetre: 108,
            override: tier,
          ),
          tier,
        );
      }
      expect(
        ArtTier.select(
          devicePixelRatio: 1,
          logicalPxPerMetre: 40,
          override: ArtTier.high,
        ),
        ArtTier.high,
      );
    });

    test('falls back to low for bad input', () {
      expect(pick(0, 100), ArtTier.low);
      expect(pick(double.nan, 100), ArtTier.low);
      expect(pick(2, double.infinity), ArtTier.low);
    });

    test('tiers are 128 / 96 / 64 px per metre', () {
      expect(ArtTier.high.pxPerMetre, 128);
      expect(ArtTier.standard.pxPerMetre, 96);
      expect(ArtTier.low.pxPerMetre, 64);
      expect(ArtTier.standard.folder, 'standard');
    });
  });

  group('ArtTier.select with RAM', () {
    // A 1080 px phone: density 324 px/m, so high by density alone.
    ArtTier dense(int? ramMb, {ArtTier? override}) => ArtTier.select(
      devicePixelRatio: 3,
      logicalPxPerMetre: 108,
      ramMb: ramMb,
      override: override,
    );

    // density 80 px/m: standard by density alone.
    ArtTier mid(int? ramMb) => ArtTier.select(
      devicePixelRatio: 2,
      logicalPxPerMetre: 40,
      ramMb: ramMb,
    );

    const cases = <(int?, ArtTier, ArtTier)>[
      // (ramMb, dense screen, mid screen)
      (null, ArtTier.high, ArtTier.standard), // unknown: density only
      (0, ArtTier.high, ArtTier.standard), // bad reading: unknown
      (-5, ArtTier.high, ArtTier.standard),
      (1024, ArtTier.low, ArtTier.low), // 1 GB
      (1890, ArtTier.low, ArtTier.low), // 2 GB phone
      (2800, ArtTier.low, ArtTier.low), // 3 GB phone
      (3071, ArtTier.low, ArtTier.low),
      (3072, ArtTier.standard, ArtTier.standard),
      (3712, ArtTier.standard, ArtTier.standard), // 4 GB phone
      (5119, ArtTier.standard, ArtTier.standard),
      (5120, ArtTier.high, ArtTier.standard),
      (5600, ArtTier.high, ArtTier.standard), // 6 GB phone
      (11000, ArtTier.high, ArtTier.standard), // 12 GB phone
    ];

    for (final (ram, onDense, onMid) in cases) {
      test('$ram MB: $onDense on a dense screen, $onMid on a mid one', () {
        expect(dense(ram), onDense);
        expect(mid(ram), onMid);
      });
    }

    test('RAM only caps: it never raises the density tier', () {
      final sparse = ArtTier.select(
        devicePixelRatio: 1,
        logicalPxPerMetre: 40,
        ramMb: 16000,
      );
      expect(sparse, ArtTier.low);
    });

    test('the override wins over RAM in both directions', () {
      expect(dense(1024, override: ArtTier.high), ArtTier.high);
      expect(dense(16000, override: ArtTier.low), ArtTier.low);
      expect(dense(3712, override: ArtTier.standard), ArtTier.standard);
    });

    test('ramCap thresholds', () {
      expect(ArtTier.ramCap(null), isNull);
      expect(ArtTier.ramCap(kRamLowTierBelowMb - 1), ArtTier.low);
      expect(ArtTier.ramCap(kRamLowTierBelowMb), ArtTier.standard);
      expect(ArtTier.ramCap(kRamStandardTierBelowMb - 1), ArtTier.standard);
      expect(ArtTier.ramCap(kRamStandardTierBelowMb), isNull);
    });
  });
}
