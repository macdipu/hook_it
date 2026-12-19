import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/fx/fx_curves.dart';

/// The launcher turret's recoil: a short kick back along the barrel
/// ([recoilFraction]) over [kLauncherRecoilSeconds], started by [kick].
///
/// Plain state advanced by frame time; visual only.
final class LauncherRecoil {
  double _elapsed = kLauncherRecoilSeconds;

  /// Whether the turret is still recoiling.
  bool get active => _elapsed < kLauncherRecoilSeconds;

  /// How far the turret sits back from its rest pose, in metres (0 at
  /// rest, up to [kLauncherRecoilDistance]).
  double get offset =>
      kLauncherRecoilDistance *
      recoilFraction(_elapsed / kLauncherRecoilSeconds);

  /// Starts (or restarts) the recoil.
  void kick() => _elapsed = 0;

  /// Advances the recoil by [dt] seconds.
  void update(double dt) {
    if (active) _elapsed += dt;
  }
}
