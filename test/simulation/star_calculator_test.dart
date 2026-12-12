import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/simulation/star_calculator.dart';

void main() {
  group('calculateStars', () {
    int stars({
      bool won = true,
      int gearsCollected = 2,
      int gearsTotal = 2,
      int moves = 3,
      int maxMoves = 3,
    }) => calculateStars(
      won: won,
      gearsCollected: gearsCollected,
      gearsTotal: gearsTotal,
      moves: moves,
      maxMoves: maxMoves,
    );

    test('no stars when not won', () => expect(stars(won: false), 0));
    test('three stars for all gears within maxMoves', () {
      expect(stars(), 3);
    });
    test('missing a gear loses one star', () {
      expect(stars(gearsCollected: 1), 2);
    });
    test('too many moves loses one star', () => expect(stars(moves: 4), 2));
    test('only the completion star', () {
      expect(stars(gearsCollected: 0, moves: 9), 1);
    });
    test('gear star is automatic when the level has no gears', () {
      expect(stars(gearsCollected: 0, gearsTotal: 0), 3);
    });
  });
}
