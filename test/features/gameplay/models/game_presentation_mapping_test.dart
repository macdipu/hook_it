import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/data/models/player_progress.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/features/gameplay/models/game_presentation_mapping.dart';
import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/game_presentation.dart';

void main() {
  group('artTierFor', () {
    test('auto leaves the tier to the screen density', () {
      expect(artTierFor(GraphicsQuality.auto), isNull);
    });

    test('a fixed quality forces its tier', () {
      expect(artTierFor(GraphicsQuality.low), ArtTier.low);
      expect(artTierFor(GraphicsQuality.standard), ArtTier.standard);
      expect(artTierFor(GraphicsQuality.high), ArtTier.high);
    });

    test('the override reaches ArtTier.select', () {
      // A dense screen picks high on auto, low when the player chose low.
      ArtTier pick(GraphicsQuality q) => ArtTier.select(
        devicePixelRatio: 3,
        logicalPxPerMetre: 108,
        override: artTierFor(q),
      );
      expect(pick(GraphicsQuality.auto), ArtTier.high);
      expect(pick(GraphicsQuality.low), ArtTier.low);
    });
  });

  group('gamePresentationFrom', () {
    test('defaults map to the default presentation', () {
      expect(
        gamePresentationFrom(
          settings: const Settings(),
          loadout: const CosmeticLoadout(),
        ),
        const GamePresentation(),
      );
    });

    test('copies the visual settings and every loadout slot', () {
      final presentation = gamePresentationFrom(
        settings: const Settings(
          reduceMotion: true,
          leftHanded: true,
          graphicsQuality: GraphicsQuality.standard,
          // Not visual: must not matter.
          sfxVolume: 0.2,
        ),
        loadout: const CosmeticLoadout(
          hook: 'h',
          rope: 'r',
          launcher: 'l',
          outfit: 'o',
          deliveryEffect: 'd',
        ),
      );
      expect(
        presentation,
        const GamePresentation(
          artTier: ArtTier.standard,
          reduceMotion: true,
          leftHanded: true,
          loadout: GameLoadout(
            hook: 'h',
            rope: 'r',
            launcher: 'l',
            outfit: 'o',
            deliveryEffect: 'd',
          ),
        ),
      );
    });

    test('passes the device RAM through for the auto tier', () {
      final presentation = gamePresentationFrom(
        settings: const Settings(),
        loadout: const CosmeticLoadout(),
        deviceRamMb: 2800,
      );
      expect(presentation.deviceRamMb, 2800);
      expect(presentation.artTier, isNull);
      expect(
        presentation,
        isNot(
          gamePresentationFrom(
            settings: const Settings(),
            loadout: const CosmeticLoadout(),
          ),
        ),
      );
    });

    test('the setting still wins over a low-RAM device', () {
      final presentation = gamePresentationFrom(
        settings: const Settings(graphicsQuality: GraphicsQuality.high),
        loadout: const CosmeticLoadout(),
        deviceRamMb: 1024,
      );
      expect(
        ArtTier.select(
          devicePixelRatio: 3,
          logicalPxPerMetre: 108,
          ramMb: presentation.deviceRamMb,
          override: presentation.artTier,
        ),
        ArtTier.high,
      );
    });
  });
}
