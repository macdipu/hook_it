import 'package:flutter_test/flutter_test.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/fx/launcher_recoil.dart';

void main() {
  test('rests until kicked', () {
    final r = LauncherRecoil();
    expect(r.active, isFalse);
    expect(r.offset, 0);
    r.update(1);
    expect(r.offset, 0);
  });

  test('kicks back to the full distance, then settles and stops', () {
    final r = LauncherRecoil()..kick();
    expect(r.active, isTrue);
    expect(r.offset, 0);
    r.update(kLauncherRecoilSeconds * kLauncherRecoilKickFraction);
    expect(r.offset, closeTo(kLauncherRecoilDistance, 1e-9));
    r.update(kLauncherRecoilSeconds);
    expect(r.active, isFalse);
    expect(r.offset, 0);
  });

  test('a second kick restarts it', () {
    final r = LauncherRecoil()
      ..kick()
      ..update(kLauncherRecoilSeconds * 0.9)
      ..kick();
    expect(r.active, isTrue);
    r.update(kLauncherRecoilSeconds * kLauncherRecoilKickFraction);
    expect(r.offset, closeTo(kLauncherRecoilDistance, 1e-9));
  });
}
