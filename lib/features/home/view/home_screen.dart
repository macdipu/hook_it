import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';
import 'package:material_ui/material_ui.dart';

/// Home screen. Play, Shop and Settings buttons arrive with their routes (M5).
class HomeScreen extends StatelessWidget {
  const HomeScreen({this.debugTools = false, super.key});

  /// Shows the debug entry points (DEBUG_TOOLS builds only).
  final bool debugTools;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 24,
            children: [
              Text(
                'Hook It',
                key: const Key('home_title'),
                style: Theme.of(context).textTheme.displayMedium,
              ),
              if (debugTools)
                OutlinedButton(
                  key: const Key('home_sandbox'),
                  onPressed: () => context.push(Routes.sandbox),
                  child: const Text('Physics sandbox'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
