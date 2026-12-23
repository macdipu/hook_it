import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hook_it/core/constants/render_constants.dart';
import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/atlas_data.dart';

/// A loaded atlas: its parsed frames and the packed image.
///
/// Sprites are drawn in metres (ADR-0005): a frame's size in world units is
/// its pixel size divided by [pxPerMetre], and it is placed relative to its
/// pivot, the physics centre.
class HookItAtlas {
  /// Wraps already-loaded [data] and [image], with an optional world
  /// [theme] atlas whose frames are looked up first ([owner]).
  HookItAtlas({required this.data, required this.image, this.theme});

  /// The parsed JSON.
  final AtlasData data;

  /// The packed atlas image.
  final ui.Image image;

  /// The world atlas loaded next to this one (for example `w2_forest` in
  /// forest levels), or `null`. Its frames have their own names and image;
  /// find them with [owner].
  final HookItAtlas? theme;

  /// This atlas with [theme] as its world atlas (same data and image).
  HookItAtlas withTheme(HookItAtlas? theme) =>
      HookItAtlas(data: data, image: image, theme: theme);

  /// The atlas that holds the frame [name]: the [theme] when it has it,
  /// else this atlas when it has it, else `null`.
  HookItAtlas? owner(String name) {
    final t = theme;
    if (t != null && t.has(name)) return t;
    return has(name) ? this : null;
  }

  /// Atlas pixels per metre.
  double get pxPerMetre => data.pxPerMetre;

  /// The frame called [name], or `null` when the atlas has none.
  AtlasFrame? frame(String name) => data.frames[name];

  /// Whether the atlas has a frame called [name].
  bool has(String name) => data.frames.containsKey(name);

  /// A Flame [Sprite] of the trimmed frame [name], or `null` when missing.
  ///
  /// The sprite is sized in metres; draw it at
  /// [AtlasFrame.destRelativeToPivot] to apply the trim offset and pivot.
  Sprite? sprite(String name) {
    final f = frame(name);
    if (f == null) return null;
    return Sprite(
      image,
      srcPosition: Vector2(f.x, f.y),
      srcSize: Vector2(f.w, f.h),
    );
  }

  /// Draws frame [f] on [canvas] with its pivot at the current origin.
  ///
  /// Uses [paint] (its blend mode and alpha) when given.
  void drawFrame(ui.Canvas canvas, AtlasFrame f, ui.Paint paint) {
    canvas.drawImageRect(
      image,
      f.src,
      f.destRelativeToPivot(pxPerMetre),
      paint,
    );
  }
}

/// Reads an asset file as text; `rootBundle.loadString` by default.
typedef AssetTextReader = Future<String> Function(String key);

/// Loads `hook_it_atlas/1` atlases from the asset bundle.
///
/// Atlases live at `assets/images/<atlas>/<tier>/<atlas>.atlas.json` with
/// the image named by `meta.image` next to the JSON. The image goes
/// through Flame's [Images] cache (prefix `assets/images/`).
class AtlasLoader {
  /// Creates a loader that decodes images with [images] and reads JSON
  /// with [readText].
  AtlasLoader({required this.images, AssetTextReader? readText})
    : readText = readText ?? rootBundle.loadString;

  /// The image cache used to decode atlas pages.
  final Images images;

  /// Reads the JSON text.
  final AssetTextReader readText;

  /// The JSON asset key of [atlas] at [tier].
  static String jsonKey(String atlas, ArtTier tier) =>
      'assets/images/$atlas/${tier.folder}/$atlas.atlas.json';

  /// Loads [atlas] at [tier].
  ///
  /// Throws a [FormatException] for malformed JSON, and whatever the bundle
  /// or the image decoder throws for a missing or broken file.
  Future<HookItAtlas> load(String atlas, ArtTier tier) async {
    final data = AtlasData.parse(await readText(jsonKey(atlas, tier)));
    final image = await images.load('$atlas/${tier.folder}/${data.image}');
    return HookItAtlas(data: data, image: image);
  }

  /// Like [load], but returns `null` instead of throwing, logging the
  /// failure in debug builds, so the game can fall back to placeholders.
  Future<HookItAtlas?> tryLoad(String atlas, ArtTier tier) async {
    try {
      return await load(atlas, tier);
    } on Object catch (e) {
      if (kDebugMode) debugPrint('Atlas $atlas/${tier.folder} not loaded: $e');
      return null;
    }
  }
}

/// A game that holds a loaded atlas for its components.
///
/// Visual components look for it with `findGame()` in `onLoad`.
abstract interface class AtlasProvider {
  /// The common atlas, or `null` while loading or when it failed to load.
  HookItAtlas? get atlas;

  /// Whether the atlas is still loading. Components draw nothing for
  /// themselves until it is done, then use [atlas] or their placeholder.
  bool get atlasPending;
}

/// Gives a game one common atlas, loaded once and kept for every level
/// reset.
///
/// Either hand the game an atlas preloaded before it is mounted
/// ([useAtlas], so sprites never pop in), or call [loadAtlasOnce] at the
/// start of `onLoad`, before building the level. In the second case loading
/// runs alongside the build rather than blocking it, so the fixed tick
/// simulation starts the same way with or without art.
mixin HasCommonAtlas on Game implements AtlasProvider {
  @override
  HookItAtlas? atlas;

  @override
  bool get atlasPending => _loading != null && !_done;

  Future<HookItAtlas?>? _loading;
  bool _done = false;

  /// Completes when the atlas has loaded or failed; `null` before
  /// [loadAtlasOnce] or [useAtlas].
  Future<HookItAtlas?>? get atlasLoaded => _loading;

  /// Uses [preloaded] (already loaded, or `null` when loading failed) as
  /// the common atlas, so [loadAtlasOnce] does not load another one.
  ///
  /// Returns `false` and changes nothing when an atlas was already given or
  /// is loading.
  bool useAtlas(HookItAtlas? preloaded) {
    if (_loading != null) return false;
    atlas = preloaded;
    _done = true;
    _loading = Future.syncValue(preloaded);
    return true;
  }

  /// Starts loading the common atlas for a level of [worldSize] metres, at
  /// the tier for the current canvas size and [ramMb] (or at [tier] when
  /// given); later calls, and calls after [useAtlas], return the same
  /// future.
  Future<HookItAtlas?> loadAtlasOnce(
    Vector2 worldSize,
    Images images, {
    int? ramMb,
    ArtTier? tier,
  }) => _loading ??=
      loadCommonAtlas(
        images: images,
        canvasSize: size,
        worldSize: worldSize,
        ramMb: ramMb,
        tier: tier,
      ).then((loaded) {
        atlas = loaded;
        _done = true;
        return loaded;
      });
}

/// Loads the common atlas at the tier that suits the current screen.
///
/// The camera shows a world of [worldSize] metres letterboxed into a canvas
/// of [canvasSize] logical pixels, so one metre is
/// `min(canvas.x / world.x, canvas.y / world.y)` logical pixels; the tier
/// comes from [ArtTier.select] with [devicePixelRatio] (by default the
/// implicit view's) and the device's [ramMb] (low-RAM devices cap the
/// tier; `null` means unknown), unless [tier] overrides it (the
/// graphics-quality setting). Returns `null` when loading fails.
///
/// When [themeAtlas] is given (the world atlas, `WorldTheme.atlas`), it is
/// loaded at the same tier and attached as [HookItAtlas.theme]; if only it
/// fails, the common atlas comes back without a theme.
Future<HookItAtlas?> loadCommonAtlas({
  required Images images,
  required Vector2 canvasSize,
  required Vector2 worldSize,
  double? devicePixelRatio,
  int? ramMb,
  ArtTier? tier,
  AssetTextReader? readText,
  String? themeAtlas,
}) {
  final logical = math.min(
    canvasSize.x / worldSize.x,
    canvasSize.y / worldSize.y,
  );
  final selected = ArtTier.select(
    devicePixelRatio:
        devicePixelRatio ??
        ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ??
        1,
    logicalPxPerMetre: logical,
    ramMb: ramMb,
    override: tier,
  );
  final loader = AtlasLoader(images: images, readText: readText);
  final common = loader.tryLoad(kCommonAtlas, selected);
  if (themeAtlas == null) return common;
  return common.then(
    (base) async => base?.withTheme(await loader.tryLoad(themeAtlas, selected)),
  );
}
