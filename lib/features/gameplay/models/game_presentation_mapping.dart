/// Turns the saved settings and loadout into the game's [GamePresentation].
library;

import 'package:hook_it/data/models/player_progress.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/game_presentation.dart';

/// The atlas tier forced by [quality], or `null` for
/// [GraphicsQuality.auto] (pick it from the screen density and device RAM
/// with [ArtTier.select]).
ArtTier? artTierFor(GraphicsQuality quality) => switch (quality) {
  GraphicsQuality.auto => null,
  GraphicsQuality.low => ArtTier.low,
  GraphicsQuality.standard => ArtTier.standard,
  GraphicsQuality.high => ArtTier.high,
};

/// The [GamePresentation] for [settings] and the equipped [loadout] on a
/// device with [deviceRamMb] megabytes of RAM (`null`: unknown).
GamePresentation gamePresentationFrom({
  required Settings settings,
  required CosmeticLoadout loadout,
  int? deviceRamMb,
}) => GamePresentation(
  artTier: artTierFor(settings.graphicsQuality),
  deviceRamMb: deviceRamMb,
  reduceMotion: settings.reduceMotion,
  leftHanded: settings.leftHanded,
  loadout: GameLoadout(
    hook: loadout.hook,
    rope: loadout.rope,
    launcher: loadout.launcher,
    outfit: loadout.outfit,
    deliveryEffect: loadout.deliveryEffect,
  ),
);
