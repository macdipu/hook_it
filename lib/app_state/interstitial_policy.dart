import 'package:hook_it/core/constants/economy_constants.dart';

/// Whether an interstitial may show after the Level Complete sheet closes
/// (docs/09-economy-and-monetization.md §5).
///
/// - [levelsCompleted]: distinct levels the player has completed.
/// - [completionsSinceLast]: completions since the last interstitial (or
///   since install, if none was shown).
/// - [sinceLast]: time since the last interstitial, `null` if none yet.
/// - [sessionAge]: time since the session started.
/// - [afterFailOrReset]: whether the attempt that just ended followed a
///   fail or a reset; interstitials never follow those.
bool canShowInterstitial({
  required int levelsCompleted,
  required int completionsSinceLast,
  required Duration? sinceLast,
  required Duration sessionAge,
  required bool afterFailOrReset,
}) {
  if (afterFailOrReset) return false;
  if (levelsCompleted < kInterstitialMinLevelsCompleted) return false;
  if (sessionAge < kInterstitialSessionGrace) return false;
  if (completionsSinceLast < kInterstitialMinCompletionsBetween) return false;
  if (sinceLast != null && sinceLast < kInterstitialMinInterval) return false;
  return true;
}
