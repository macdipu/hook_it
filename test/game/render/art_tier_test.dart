import 'package:flutter_test/flutter_test.dart';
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
}
