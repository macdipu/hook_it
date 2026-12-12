// PLACEHOLDER (WP E): replaced by WP F's real `HookItGameController`
// factory at integration. Remove this file then.
import 'package:hook_it/game/hook_it_game_controller.dart';
import 'package:hook_it/levels/model/level_definition.dart';

/// A [HookItGameControllerFactory] stand-in until WP F lands; always
/// throws [UnimplementedError], which `GameplayBloc` turns into its error
/// status.
HookItGameController placeholderGameControllerFactory(LevelDefinition level) =>
    throw UnimplementedError('The game controller arrives with WP F.');
