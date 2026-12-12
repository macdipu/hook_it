import 'package:flame/game.dart';
import 'package:hook_it/game/debug/sandbox_game.dart';
import 'package:material_ui/material_ui.dart';

/// Hosts the physics sandbox with reset, pause and single-tick step buttons
/// (docs/03-low-level-design.md §7). DEBUG_TOOLS only.
class SandboxScreen extends StatefulWidget {
  const SandboxScreen({super.key});

  @override
  State<SandboxScreen> createState() => _SandboxScreenState();
}

class _SandboxScreenState extends State<SandboxScreen> {
  // Created once so rebuilds never restart the game.
  final SandboxGame _game = SandboxGame();
  bool _paused = false;

  @override
  void dispose() {
    _game.world.destroyPhysics();
    super.dispose();
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    _game.world.debugTicksPerFrame = _paused ? 0 : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: _game),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    key: const Key('sandbox_reset'),
                    onPressed: _game.reset,
                    child: const Text('Reset'),
                  ),
                  FilledButton.tonal(
                    key: const Key('sandbox_pause'),
                    onPressed: _togglePause,
                    child: Text(_paused ? 'Play' : 'Pause'),
                  ),
                  if (_paused)
                    FilledButton.tonal(
                      key: const Key('sandbox_step'),
                      onPressed: _game.world.stepOneTick,
                      child: const Text('Step'),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
