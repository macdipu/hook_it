import 'package:bloc/bloc.dart';
import 'package:flutter/services.dart';
import 'package:hook_it/app/app.dart';
import 'package:hook_it/app/app_bloc_observer.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  Bloc.observer = const AppBlocObserver();

  // Repositories and app-wide cubits (Progress, Settings, Wallet, Cosmetics)
  // are added here in M5; see docs/15-project-setup.md §6.
  runApp(const HookItApp());
}
