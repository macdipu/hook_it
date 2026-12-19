import 'package:hook_it/data/models/settings.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Picks the graphics quality tier: Auto, Low, Standard or High
/// (docs/14-art-pipeline.md §5).
///
/// One radio row per tier, each at least 48 dp tall, so the labels wrap
/// instead of overflowing at large text scales. The new tier applies from
/// the next level, which the hint under the heading says.
class GraphicsQualitySelector extends StatelessWidget {
  /// Creates the selector showing [value]; [onChanged] gets the new tier.
  const GraphicsQualitySelector({
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// The selected tier.
  final GraphicsQuality value;

  /// Called with the tier the player picks.
  final ValueChanged<GraphicsQuality> onChanged;

  /// The key of the row for [quality], for tests.
  static Key keyOf(GraphicsQuality quality) =>
      Key('settings_graphics_${quality.name}');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RadioGroup<GraphicsQuality>(
      groupValue: value,
      onChanged: (q) {
        if (q != null) onChanged(q);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text(l10n.settingsGraphics),
            subtitle: Text(l10n.settingsGraphicsHint),
          ),
          for (final quality in GraphicsQuality.values)
            RadioListTile<GraphicsQuality>(
              key: keyOf(quality),
              value: quality,
              title: Text(_label(l10n, quality)),
            ),
        ],
      ),
    );
  }

  static String _label(AppLocalizations l10n, GraphicsQuality quality) =>
      switch (quality) {
        GraphicsQuality.auto => l10n.settingsGraphicsAuto,
        GraphicsQuality.low => l10n.settingsGraphicsLow,
        GraphicsQuality.standard => l10n.settingsGraphicsStandard,
        GraphicsQuality.high => l10n.settingsGraphicsHigh,
      };
}
