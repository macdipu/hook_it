import 'dart:async';

import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:hook_it/game/render/art_tier.dart';
import 'package:hook_it/game/render/hook_it_atlas.dart';

/// Adds a world atlas (for example `w2_forest`) to a game's common atlas.
///
/// When [themeAtlasName] is not `null`, the world atlas is loaded at the
/// common atlas's tier as soon as the common one is there (from [useAtlas]
/// or [loadAtlasOnce]) and [atlas] returns the common atlas with it as
/// [HookItAtlas.theme]. Until it has loaded or failed, [atlasPending]
/// stays `true`, so scene art resolves once, with both atlases. If it fails
/// the game keeps the common art. A common atlas handed over with a theme
/// already attached (`loadCommonAtlas(themeAtlas: …)`) is used as it is.
///
/// With a `null` [themeAtlasName] nothing changes (World 1). Visual only.
mixin HasThemeAtlas on HasCommonAtlas {
  /// The world atlas to load with the common atlas, or `null` for none.
  String? get themeAtlasName;

  HookItAtlas? _theme;
  HookItAtlas? _compositeBase;
  HookItAtlas? _composite;
  Future<HookItAtlas?>? _themeLoading;
  bool _themeDone = false;

  /// The loaded world atlas, or `null` (none, loading or failed).
  HookItAtlas? get themeAtlas => _theme;

  /// The common atlas with the world atlas attached once it has loaded.
  ///
  /// The same object is returned until the common atlas changes, so level
  /// resets keep it.
  @override
  HookItAtlas? get atlas {
    final base = super.atlas;
    final theme = _theme;
    if (base == null || theme == null) return base;
    if (!identical(base, _compositeBase)) {
      _compositeBase = base;
      _composite = base.withTheme(theme);
    }
    return _composite;
  }

  @override
  bool get atlasPending =>
      super.atlasPending || (_themeLoading != null && !_themeDone);

  @override
  Future<HookItAtlas?>? get atlasLoaded => _themeLoading ?? super.atlasLoaded;

  @override
  bool useAtlas(HookItAtlas? preloaded) {
    final used = super.useAtlas(preloaded);
    if (used) _loadThemeAfter(Future.syncValue(preloaded));
    return used;
  }

  @override
  Future<HookItAtlas?> loadAtlasOnce(
    Vector2 worldSize,
    Images images, {
    int? ramMb,
    ArtTier? tier,
  }) {
    final common = super.loadAtlasOnce(
      worldSize,
      images,
      ramMb: ramMb,
      tier: tier,
    );
    _loadThemeAfter(common);
    return _themeLoading ?? common;
  }

  void _loadThemeAfter(Future<HookItAtlas?> common) {
    final name = themeAtlasName;
    if (name == null || _themeLoading != null) return;
    _themeLoading = common.then((base) async {
      if (base != null && base.theme == null) {
        final tier =
            ArtTier.values.asNameMap()[base.data.tier] ?? ArtTier.standard;
        _theme = await AtlasLoader(images: images).tryLoad(name, tier);
      }
      _themeDone = true;
      return atlas;
    });
  }
}
