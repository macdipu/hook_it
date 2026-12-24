import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:hook_it/core/cosmetics/cosmetic_catalogue.dart';
import 'package:hook_it/game/components/launcher/launcher_component.dart';

/// Hookie, in the equipped outfit, sitting on the launcher of the 2D picture
/// (the 3D scene has a model instead). Visual only.
class HookieSprite extends Component {
  /// Creates Hookie on [launcher] wearing [outfit].
  HookieSprite({required this.launcher, required this.outfit});

  /// The seat.
  final LauncherComponent launcher;

  /// The equipped outfit's id.
  final String outfit;

  static const double _size = 1.15;

  Image? _image;

  @override
  Future<void> onLoad() async {
    final item = cosmeticItem(CosmeticSlot.outfit, outfit);
    try {
      // The outfit's picture shows Hookie wearing it.
      _image = await Flame.images.load(
        'ui/${item.isFree ? 'hookie' : item.id}.png',
      );
    } on Object {
      // Without the picture the launcher simply has no rider.
    }
  }

  @override
  void render(Canvas canvas) {
    final image = _image;
    if (image == null) return;
    final p = launcher.pivot;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromCenter(
        center: Offset(p.x + math.cos(launcher.aimAngle) * 0.03, p.y - 0.7),
        width: _size,
        height: _size,
      ),
      Paint()..filterQuality = FilterQuality.medium,
    );
  }
}
