import 'package:go_router/go_router.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/app/theme.dart';
import 'package:material_ui/material_ui.dart';

class HookItApp extends StatefulWidget {
  const HookItApp({super.key});

  @override
  State<HookItApp> createState() => _HookItAppState();
}

class _HookItAppState extends State<HookItApp> {
  // Created once so rebuilds keep the navigation stack.
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Hook It',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: _router,
    );
  }
}
