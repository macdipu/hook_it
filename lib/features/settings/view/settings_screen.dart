import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/app_state/settings_cubit.dart';
import 'package:hook_it/features/common/widgets/game_panel.dart';
import 'package:hook_it/features/common/widgets/menu_bar.dart';
import 'package:hook_it/features/common/widgets/scene_backdrop.dart';
import 'package:hook_it/features/settings/widgets/graphics_quality_selector.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Audio, haptics, reduce motion, left-hand mode, graphics quality and
/// language (docs/06-controls-and-ux.md §3).
class SettingsScreen extends StatelessWidget {
  /// Creates the screen.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SettingsCubit>();
    final settings = context.watch<SettingsCubit>().state.settings;
    return Scaffold(
      body: SceneBackdrop(
        image: UiArt.home,
        child: SafeArea(
          child: Column(
            children: [
              GameMenuBar(title: l10n.settingsTitle),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: HookItSizes.maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: GamePanel(
                        padding: const EdgeInsets.all(4),
                        child: Theme(
                          data: _onPaper(context),
                          child: Material(
                            type: MaterialType.transparency,
                            child: ListView(
                              children: [
                                ListTile(
                                  title: Text(l10n.settingsSfx),
                                  subtitle: Slider(
                                    key: const Key('settings_sfx'),
                                    value: settings.sfxVolume,
                                    onChanged: cubit.setSfxVolume,
                                  ),
                                ),
                                ListTile(
                                  title: Text(l10n.settingsMusic),
                                  subtitle: Slider(
                                    key: const Key('settings_music'),
                                    value: settings.musicVolume,
                                    onChanged: cubit.setMusicVolume,
                                  ),
                                ),
                                SwitchListTile(
                                  key: const Key('settings_haptics'),
                                  title: Text(l10n.settingsHaptics),
                                  value: settings.haptics,
                                  onChanged: (v) =>
                                      cubit.setHaptics(enabled: v),
                                ),
                                SwitchListTile(
                                  key: const Key('settings_reduce_motion'),
                                  title: Text(l10n.settingsReduceMotion),
                                  value: settings.reduceMotion,
                                  onChanged: (v) =>
                                      cubit.setReduceMotion(enabled: v),
                                ),
                                SwitchListTile(
                                  key: const Key('settings_left_handed'),
                                  title: Text(l10n.settingsLeftHanded),
                                  value: settings.leftHanded,
                                  onChanged: (v) =>
                                      cubit.setLeftHanded(enabled: v),
                                ),
                                GraphicsQualitySelector(
                                  value: settings.graphicsQuality,
                                  onChanged: cubit.setGraphicsQuality,
                                ),
                                // Only English ships for now; the picker
                                // arrives with more locales.
                                ListTile(
                                  key: const Key('settings_language'),
                                  enabled: false,
                                  title: Text(l10n.settingsLanguage),
                                  trailing: Text(l10n.languageEnglish),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Light controls for the cream panel.
  static ThemeData _onPaper(BuildContext context) {
    final base = Theme.of(context);
    return base.copyWith(
      disabledColor: HookItColors.ink.withValues(alpha: 0.55),
      colorScheme: ColorScheme.fromSeed(
        seedColor: HookItColors.orange,
        primary: const Color(0xFFD96F0E),
        surface: HookItColors.panel,
        onSurface: HookItColors.ink,
        onSurfaceVariant: HookItColors.ink,
      ),
      listTileTheme: const ListTileThemeData(
        textColor: HookItColors.ink,
        titleTextStyle: TextStyle(
          fontFamily: HookItFonts.display,
          fontSize: 18,
          color: HookItColors.ink,
        ),
      ),
    );
  }
}
