import 'package:go_router/go_router.dart';
import 'package:hook_it/app/feedback_host.dart';
import 'package:hook_it/app/router.dart';
import 'package:hook_it/app/theme.dart';
import 'package:hook_it/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The root widget. Expects the repositories and app cubits above it
/// (see `AppScope`).
class HookItApp extends StatefulWidget {
  /// Creates the app; [router] replaces the default router in tests.
  const HookItApp({this.router, super.key});

  /// An optional router; when `null` the app creates its own.
  final GoRouter? router;

  @override
  State<HookItApp> createState() => _HookItAppState();
}

class _HookItAppState extends State<HookItApp> {
  // Created once so rebuilds keep the navigation stack.
  late final GoRouter _router = widget.router ?? createRouter();

  @override
  void dispose() {
    if (widget.router == null) _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // Layouts are built for text up to 1.3× (docs/06 §6).
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: HookItSizes.maxTextScale,
        child: FeedbackHost(
          router: _router,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      routerConfig: _router,
    );
  }
}
