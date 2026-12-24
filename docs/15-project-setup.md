# 15 — Project Setup (adapting your Flutter template)

These steps turn an existing Flutter template into the Hook It project. Run them from the template root. Anything that already exists in your template is kept; adjust only what's listed.

## 1. Where these docs go

Copy the doc pack into the template root:

```
<template-root>/
├── README.md                 # replace the template README (or merge the top section)
├── AGENTS.md                 # rules for AI agents
├── CLAUDE.md                 # same content, for Claude Code
├── CONTRIBUTING.md
├── CHANGELOG.md
├── docs/                     # all design docs + adr/
├── levels/briefs/README.md   # level brief template
├── tool/README.md            # dev tool scripts description
├── art/README.md             # Blender source pipeline
└── assets/CREDITS.md
```

## 2. Identity (change in the template)

| Item | Where | Value |
|---|---|---|
| App name | `pubspec.yaml` `name:` | `hook_it` (snake_case; changes all `package:` imports) |
| Display name | `android/app/src/main/AndroidManifest.xml` `android:label` | `Hook It` (working title) |
| Application ID | `android/app/build.gradle(.kts)` `applicationId` / `namespace` | `com.<you>.hookit` — **final before the first Play upload** |
| Kotlin package | `android/app/src/main/kotlin/...` folder + `MainActivity` package | Match the namespace |
| Orientation | `AndroidManifest.xml` activity `android:screenOrientation="portrait"` + `SystemChrome.setPreferredOrientations` in `main.dart` | Portrait |
| minSdk | `build.gradle` | 23 or higher (google_mobile_ads requirement may be higher; follow the plugin's README) |
| iOS (later) | `ios/Runner/Info.plist` | Portrait only |

If your template already uses another package name, run a project-wide replace of `package:<old_name>/` → `package:hook_it/`.

## 3. Dependencies

`forge2d` builds native Box2D v3 through Dart native-asset hooks, so every machine that builds or tests the app needs a C toolchain (Visual Studio Build Tools on Windows, clang/gcc on Linux, the NDK on Android, Xcode on Apple) (ADR-0017).

Use `flutter pub add` so you get current, compatible versions. Then **pin exact versions** in `pubspec.yaml` (remove `^`) for `flame`, `flame_forge2d` and `flame_bloc`, because physics behaviour must not change silently (ADR-0001, ADR-0004).

```bash
# engine
flutter pub add flame flame_forge2d flame_bloc flame_audio
# state, navigation, models
flutter pub add flutter_bloc bloc equatable go_router freezed_annotation json_annotation
# persistence & platform
flutter pub add shared_preferences package_info_plus
# animation (decide after M1 spike — add one)
flutter pub add flame_rive        # or: flame_spine
# services (add at M8)
# flutter pub add google_mobile_ads firebase_core firebase_analytics firebase_crashlytics

# dev
flutter pub add --dev build_runner freezed json_serializable bloc_test mocktail flame_test very_good_analysis
```

**Remove from the template** if present and unused: `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`, `provider` (Bloc is the state solution — ADR-0014). Keep `get_it` only if your template already uses it for DI; otherwise use `RepositoryProvider`.

## 4. `pubspec.yaml` assets section

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/levels/
    - assets/levels/w1/
    - assets/levels/w2/
    - assets/levels/w3/
    - assets/solutions/w1/
    - assets/solutions/w2/
    - assets/solutions/w3/
    - assets/config/
    - assets/images/common/
    - assets/images/hookie/
    - assets/images/ui/
    - assets/images/w1_workshop/
    - assets/images/w2_forest/
    - assets/images/w3_factory/
    - assets/audio/music/
    - assets/audio/sfx/
    - assets/rive/
  shaders:            # only when normal-mapped lighting is added (ADR-0015 §4)
    # - shaders/lit_sprite.frag
  fonts:
    - family: DisplayRounded
      fonts: [{ asset: assets/fonts/display_rounded.ttf }]
```

Flame's default image prefix is `assets/images/` and audio prefix is `assets/audio/`. Keep these folder names, or set `images.prefix` / `FlameAudio.updatePrefix` once in `HookItGame`.

Solution files are needed in release builds (for hints), so they stay in `assets/`.

## 5. Folder scaffold

Run once from the root. Existing folders are left alone.

```bash
mkdir -p lib/{app,app_state,core/{constants,utils},data/{models,repositories,services}} \
  lib/features/{home,world_map,gameplay,level_complete,shop,settings}/{bloc,view,widgets} \
  lib/game/{camera,input,effects,debug} \
  lib/game/components/{launcher,hook,payloads,anchors,targets,hazards,mechanisms,collectibles,solids,zones} \
  lib/simulation lib/levels/model \
  assets/{levels/{w1,w2,w3},solutions/{w1,w2,w3},config,images/{common,hookie,ui,w1_workshop,w2_forest,w3_factory},audio/{music,sfx},rive,fonts} \
  test/{simulation,levels/model,game/components,features,app_state,data,replay} tool/art levels/briefs art integration_test
```

**Move or replace** template code that clashes with this layout:

| Template usually has | Change to |
|---|---|
| `lib/main.dart` with `MaterialApp` | `main.dart` only boots; `MaterialApp.router` goes in `lib/app/app.dart` |
| `lib/screens/` or `lib/pages/` | `lib/features/<feature>/view/` |
| `lib/providers/` / `lib/controllers/` | `lib/features/<feature>/bloc/` or `lib/app_state/` |
| `lib/models/` | `lib/data/models/` (app models) or `lib/levels/model/` (level models) |
| `lib/services/` | `lib/data/services/` |
| `lib/routes.dart` | `lib/app/router.dart` |
| `lib/theme/` | `lib/app/theme.dart` |
| Template's counter/demo screen + test | Delete |

## 6. Entry point

```dart
// lib/main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final prefs = await SharedPreferences.getInstance();
  Bloc.observer = const AppBlocObserver();          // logs in debug only

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ProgressRepository>(create: (_) => PrefsProgressRepository(prefs)),
        RepositoryProvider<SettingsRepository>(create: (_) => PrefsSettingsRepository(prefs)),
        RepositoryProvider<LevelRepository>(create: (_) => AssetLevelRepository()),
        RepositoryProvider<AdsService>(create: (_) => kAdsEnabled ? AdMobAdsService() : NoopAdsService()),
        RepositoryProvider<AnalyticsService>(create: (_) => kAnalyticsEnabled ? FirebaseAnalyticsService() : NoopAnalyticsService()),
        RepositoryProvider<FeedbackDevice>.value(value: feedback) // DeviceFeedback, ADR-0023,
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (c) => AppCubit()..boot()),
          BlocProvider(create: (c) => SettingsCubit(c.read())..load()),
          BlocProvider(create: (c) => ProgressCubit(c.read())..load()),
          BlocProvider(create: (c) => WalletCubit(c.read())..load()),
          BlocProvider(create: (c) => CosmeticsCubit(c.read())..load()),
        ],
        child: const HookItApp(),
      ),
    ),
  );
}
```

```dart
// lib/core/constants/flags.dart
const kDebugTools = bool.fromEnvironment('DEBUG_TOOLS');
const kAdsEnabled = bool.fromEnvironment('ADS_ENABLED');
const kAnalyticsEnabled = bool.fromEnvironment('ANALYTICS_ENABLED');
```

## 7. Gameplay route wiring

```dart
// lib/app/router.dart (excerpt)
GoRoute(
  path: '/play/:levelId',
  builder: (context, state) => BlocProvider(
    create: (c) => GameplayBloc(
      levels: c.read(), progress: c.read<ProgressCubit>(), wallet: c.read<WalletCubit>(),
      cosmetics: c.read<CosmeticsCubit>(), settings: c.read<SettingsCubit>(), analytics: c.read(),
    )..add(GameplayStarted(state.pathParameters['levelId']!)),
    child: const GameplayScreen(),
  ),
),
```

```dart
// lib/features/gameplay/view/gameplay_screen.dart (excerpt)
BlocBuilder<GameplayBloc, GameplayState>(
  buildWhen: (a, b) => a.status != b.status,
  builder: (context, state) => switch (state.status) {
    GameplayStatus.loading => const LoadingView(),
    _ => Stack(children: [
      GameWidget(game: context.read<GameplayBloc>().controller.game),
      const GameplayHud(),          // Flutter overlay: BlocSelector-driven
    ]),
  },
)
```

**Planned, not built** (no game component uses `flame_bloc` yet; settings reach the game as a `GamePresentation`, 03-low-level-design.md §4.1). `FlameMultiBlocProvider` is a Flame **component**, not a widget. The cubits are passed in when the game is created, and the provider wraps the visual-only layer inside the game:

```dart
// GameplayBloc._onStarted
controller = HookItGameController(level,
    cosmetics: _cosmetics, settings: _settings);   // cubits passed to the GameplayBloc constructor

// lib/game/hook_it_game.dart
@override
Future<void> onLoad() async {
  await world.add(
    FlameMultiBlocProvider(
      providers: [
        FlameBlocProvider<CosmeticsCubit, CosmeticsState>.value(value: cosmetics),
        FlameBlocProvider<SettingsCubit, SettingsState>.value(value: settings),
      ],
      children: [VisualLayer()],   // rope renderer, launcher skin, screen-shake, FX
    ),
  );
  await LevelFactory.build(level, world);  // physics components: NOT under the bloc provider
}
```

Check the exact constructor names against the `flame_bloc` README for the version you pin.

## 8. Analysis options

```yaml
# analysis_options.yaml
include: package:very_good_analysis/analysis_options.yaml   # or keep your template's lints
analyzer:
  exclude: ["**/*.g.dart", "**/*.freezed.dart"]
  language:
    strict-casts: true
    strict-raw-types: true
linter:
  rules:
    public_member_api_docs: false
    lines_longer_than_80_chars: false
```

Add an import boundary check to CI with `tool/check_imports.dart` (`-h` for usage), which fails if `lib/simulation/**` imports `package:flutter/`, `package:flame`, or `package:bloc`/`flutter_bloc`.

## 9. Build commands and flavors

```bash
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define=DEBUG_TOOLS=true
flutter run --release --dart-define=ADS_ENABLED=true --dart-define=ANALYTICS_ENABLED=true
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols \
  --dart-define=ADS_ENABLED=true --dart-define=ANALYTICS_ENABLED=true
```

Optional flavors (`dev` / `prod`) if your template already has them: map `DEBUG_TOOLS` to dev and test ad unit IDs, and production IDs to prod.

## 10. First-run checklist

- [ ] `flutter analyze` clean after removing template demo code
- [ ] App boots to an empty Home screen in portrait
- [ ] `flutter test` passes (template tests replaced)
- [ ] CI workflow from 10-testing-strategy.md §6 added to `.github/workflows/ci.yml`
- [x] Asset validation workflow `.github/workflows/assets.yml` (`validate_assets.py --skip-renders`, numpy only) on art and asset changes
- [x] `args` and `path` dev dependencies for the `tool/` CLIs
- [ ] `flame`, `flame_forge2d`, `flame_bloc` versions pinned
- [ ] Git LFS set up (or a separate art repo) before any `.blend`/large PNG is committed

**Every fresh clone or worktree** (including `git worktree add` for a work package): run `git lfs install` once per machine, then `git lfs pull` before `flutter test`. Without it the atlas PNGs under `assets/images/` are LFS pointer text and the atlas tests fail (10-testing-strategy.md §6).
