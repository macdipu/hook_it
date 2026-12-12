/// Stars for a finished attempt (ADR-0011).
///
/// One star for winning, one for collecting every gear (automatic when the
/// level has none), and one for using at most [maxMoves] fire commands.
int calculateStars({
  required bool won,
  required int gearsCollected,
  required int gearsTotal,
  required int moves,
  required int maxMoves,
}) {
  if (!won) return 0;
  var stars = 1;
  if (gearsCollected >= gearsTotal) stars++;
  if (moves <= maxMoves) stars++;
  return stars;
}
