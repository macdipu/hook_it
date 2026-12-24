import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hook_it/app_state/progress_cubit.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/core/feedback/feedback_sink.dart';
import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/game/render/world_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the [FeedbackDevice] in step with the app: the volumes follow the
/// settings, the music follows the screen, and all is silent in the
/// background.
class FeedbackHost extends StatefulWidget {
  /// Creates the host above [child]; the music follows [router].
  const FeedbackHost({required this.router, required this.child, super.key});

  /// The app's router.
  final GoRouter router;

  /// The app.
  final Widget child;

  @override
  State<FeedbackHost> createState() => _FeedbackHostState();
}

class _FeedbackHostState extends State<FeedbackHost>
    with WidgetsBindingObserver {
  late final FeedbackDevice _device =
      context.read<FeedbackDevice?>() ?? const SilentFeedback();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.router.routerDelegate.addListener(_followRoute);
    _configure(context.read<SettingsCubit>().state.settings);
    WidgetsBinding.instance.addPostFrameCallback((_) => _followRoute());
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_followRoute);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _device.setActive(
    // `inactive` is only a passing dialog or the shade.
    active:
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive,
  );

  void _configure(Settings settings) => _device.configure(
    sfxVolume: settings.sfxVolume,
    musicVolume: settings.musicVolume,
    haptics: settings.haptics,
  );

  void _followRoute() {
    if (!mounted) return;
    final matches = widget.router.routerDelegate.currentConfiguration;
    if (matches.isEmpty) return;
    _device.playMusic(
      musicFor(
        matches.last.matchedLocation,
        context.read<ProgressCubit>().state,
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<SettingsCubit, SettingsState>(
        listenWhen: (a, b) => a.settings != b.settings,
        listener: (_, state) => _configure(state.settings),
        child: widget.child,
      );
}

/// The music of the screen at [location]: a level plays its world's theme,
/// everything else the menu music.
String musicFor(String location, ProgressState progress) {
  final parts = Uri.parse(location).pathSegments;
  if (parts.length < 2 || parts.first != 'play') return kMenuMusic;
  return resolveWorldTheme(
    levelId: parts[1],
    worldId: progress.worldOfLevel(parts[1])?.id,
    manifest: progress.manifest,
  ).name;
}

/// Sounds for screens. Without a sink above (previews, tests) they are silent.
extension ScreenFeedback on BuildContext {
  /// The app's sink.
  FeedbackSink get feedback =>
      read<FeedbackDevice?>() ?? const SilentFeedback();
}
