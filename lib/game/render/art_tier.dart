import 'package:hook_it/core/constants/render_constants.dart';

/// The resolution tiers of the packed atlases (docs/14-art-pipeline.md,
/// ADR-0005 amendment), from smallest to largest.
enum ArtTier {
  /// 64 px per metre.
  low(kTierLowPxPerMetre),

  /// 96 px per metre.
  standard(kTierStandardPxPerMetre),

  /// 128 px per metre (the master renders).
  high(kTierHighPxPerMetre);

  ArtTier(this.pxPerMetre);

  /// Atlas pixels per world metre.
  final double pxPerMetre;

  /// The asset folder name of this tier (`assets/images/<atlas>/<name>/`).
  String get folder => name;

  /// Picks the tier for a screen that shows one metre as
  /// [logicalPxPerMetre] logical pixels on a device with
  /// [devicePixelRatio] physical pixels per logical pixel.
  ///
  /// The physical density is `devicePixelRatio × logicalPxPerMetre`. The
  /// result is the smallest tier whose [pxPerMetre] is at or above that
  /// density, so sprites are never magnified; denser screens than [high]
  /// get [high], and [low] is the floor. Non-finite or non-positive input
  /// selects [low].
  ///
  /// A non-null [override] (the player's graphics-quality choice) wins over
  /// the density formula; `null` means auto.
  static ArtTier select({
    required double devicePixelRatio,
    required double logicalPxPerMetre,
    ArtTier? override,
  }) {
    if (override != null) return override;
    final density = devicePixelRatio * logicalPxPerMetre;
    if (!density.isFinite || density <= 0) return low;
    for (final tier in values) {
      if (tier.pxPerMetre >= density) return tier;
    }
    return high;
  }
}
