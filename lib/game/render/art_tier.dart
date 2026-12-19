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
  /// [devicePixelRatio] physical pixels per logical pixel, and that has
  /// [ramMb] megabytes of physical RAM.
  ///
  /// The physical density is `devicePixelRatio × logicalPxPerMetre`. The
  /// density tier is the smallest tier whose [pxPerMetre] is at or above
  /// that density, so sprites are never magnified; denser screens than
  /// [high] get [high], and [low] is the floor. Non-finite or non-positive
  /// input selects [low].
  ///
  /// Low-RAM devices then cap the density tier at [ramCap]. A `null` or
  /// non-positive [ramMb] (web, desktop, a failed query) means unknown and
  /// leaves the density tier alone.
  ///
  /// A non-null [override] (the player's graphics-quality choice) wins over
  /// both rules; `null` means auto.
  static ArtTier select({
    required double devicePixelRatio,
    required double logicalPxPerMetre,
    int? ramMb,
    ArtTier? override,
  }) {
    if (override != null) return override;
    final byDensity = _forDensity(devicePixelRatio * logicalPxPerMetre);
    final cap = ramCap(ramMb);
    return cap != null && cap.index < byDensity.index ? cap : byDensity;
  }

  /// The highest tier that a device with [ramMb] megabytes of physical RAM
  /// loads on auto, or `null` for no cap (enough RAM, or RAM unknown).
  ///
  /// Below [kRamLowTierBelowMb] the cap is [low]; below
  /// [kRamStandardTierBelowMb] it is [standard].
  static ArtTier? ramCap(int? ramMb) {
    if (ramMb == null || ramMb <= 0) return null;
    if (ramMb < kRamLowTierBelowMb) return low;
    if (ramMb < kRamStandardTierBelowMb) return standard;
    return null;
  }

  static ArtTier _forDensity(double density) {
    if (!density.isFinite || density <= 0) return low;
    for (final tier in values) {
      if (tier.pxPerMetre >= density) return tier;
    }
    return high;
  }
}
