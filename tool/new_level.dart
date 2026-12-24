// Starts a new level (docs/07-level-design-guide.md §3): writes a playable
// starter level and its brief, and lists the level in the manifest. The first
// level of a new world also adds the world and its asset folders.
//
// Usage: dart run tool/new_level.dart <levelId> [options]
// Exit codes: 0 created, 1 not possible (for example it exists), 64 bad
// arguments.
import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import 'cli_args.dart';

const _usageHeader = '''
Starts a new level: level file, brief and manifest entry.

Usage: dart run tool/new_level.dart <levelId> [options]
Example: dart run tool/new_level.dart w4_001 --world-name=Harbour --theme=factory

Options:''';

/// The themes the game can draw; the same names as `WorldTheme`
/// (`test/tool/new_level_test.dart` compares them).
const List<String> kThemes = ['workshop', 'forest', 'factory'];

final ArgParser _parser = ArgParser(usageLineLength: 80)
  ..addOption('name', valueHelp: 'text', help: 'Level name (default: the id)')
  ..addOption(
    'world-name',
    valueHelp: 'text',
    help: 'Name of a new world (required for the first level of a world)',
  )
  ..addOption(
    'theme',
    allowed: kThemes,
    defaultsTo: kThemes.first,
    help: 'Look and music of a new world',
  )
  ..addOption(
    'unlock-stars',
    valueHelp: 'n',
    help: 'Stars that open a new world (default: 25 more than the last one)',
  )
  ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help');

/// Why a level could not be created.
class NewLevelException implements Exception {
  /// Creates the exception.
  const NewLevelException(this.message);

  /// The reason, for the user.
  final String message;

  @override
  String toString() => message;
}

/// What to create.
class NewLevelOptions {
  /// Creates the options.
  const NewLevelOptions({
    required this.levelId,
    this.name,
    this.worldName,
    this.theme = 'workshop',
    this.unlockStars,
    this.help = false,
  });

  /// Such as `w4_001`.
  final String levelId;

  /// The level's name.
  final String? name;

  /// The name of a new world.
  final String? worldName;

  /// The theme of a new world.
  final String theme;

  /// The stars that open a new world.
  final int? unlockStars;

  /// Whether only the help was asked for.
  final bool help;

  /// The world part of the id.
  String get worldId => levelId.split('_').first;

  /// The number of the level in its world, from 1.
  int get index => int.parse(levelId.split('_').last);
}

/// Parses [args]; throws a [FormatException] when they make no sense.
NewLevelOptions parseNewLevelArgs(List<String> args) {
  final r = parseArgs(_parser, args);
  if (r.flag('help')) return const NewLevelOptions(levelId: '', help: true);
  if (r.rest.length != 1) {
    throw const FormatException('Give one level id, such as w4_001');
  }
  final id = r.rest.single;
  if (!RegExp(r'^w[1-9]\d*_\d{3}$').hasMatch(id) || id.endsWith('_000')) {
    throw FormatException('Not a level id like w4_001: $id');
  }
  final stars = r.option('unlock-stars');
  final unlockStars = stars == null ? null : int.tryParse(stars);
  if (stars != null && (unlockStars == null || unlockStars < 0)) {
    throw FormatException('Not a number of stars: $stars');
  }
  return NewLevelOptions(
    levelId: id,
    name: r.option('name'),
    worldName: r.option('world-name'),
    theme: r.option('theme')!,
    unlockStars: unlockStars,
  );
}

/// Creates the level of [o] in the project at [root] and returns the paths it
/// wrote, relative to [root].
///
/// Throws a [NewLevelException], before it writes anything, when that is not
/// possible.
List<String> createLevel(NewLevelOptions o, Directory root) {
  File file(String path) => File(p.join(root.path, path));
  final (id, world) = (o.levelId, o.worldId);
  final levelPath = 'assets/levels/$world/$id.json';
  final briefPath = 'levels/briefs/$id.md';
  const manifestPath = 'assets/levels/manifest.json';
  for (final path in [levelPath, briefPath]) {
    if (file(path).existsSync()) {
      throw NewLevelException('$path already exists');
    }
  }

  final manifest =
      jsonDecode(file(manifestPath).readAsStringSync()) as Map<String, dynamic>;
  final worlds = (manifest['worlds'] as List).cast<Map<String, dynamic>>();
  final entry = worlds.where((w) => w['id'] == world).firstOrNull;
  final isNewWorld = entry == null;
  final before = (entry?['levels'] as List?)?.length ?? 0;
  if (o.index != before + 1) {
    final next = '${world}_${'${before + 1}'.padLeft(3, '0')}';
    throw NewLevelException('The next level of $world is $next, not $id');
  }
  String? pubspec;
  if (isNewWorld) {
    if (o.worldName == null) {
      throw NewLevelException('$world is a new world: give it a --world-name');
    }
    pubspec = withWorldAssets(file('pubspec.yaml').readAsStringSync(), world);
    worlds.add({
      'id': world,
      'name': o.worldName,
      'theme': o.theme,
      'unlockStars':
          o.unlockStars ??
          (worlds.lastOrNull?['unlockStars'] as int? ?? 0) + 25,
      'levels': [id],
    });
  } else {
    (entry['levels'] as List).add(id);
  }

  final name = o.name ?? id;
  file(levelPath)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(_levelJson(id, world, o.index, name));
  file(briefPath)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(_brief(id, name));
  Directory(p.join(root.path, 'assets/solutions', world))
      .createSync(recursive: true);
  file(manifestPath).writeAsStringSync(manifestText(manifest));
  if (pubspec != null) file('pubspec.yaml').writeAsStringSync(pubspec);
  return [levelPath, briefPath, manifestPath, if (isNewWorld) 'pubspec.yaml'];
}

/// [manifest] as text with one world per line, as the file is kept.
String manifestText(Map<String, dynamic> manifest) {
  String field(String key, Object? value) {
    final text = value is List
        ? '[${value.map(jsonEncode).join(', ')}]'
        : jsonEncode(value);
    return '"$key": $text';
  }

  final worlds = [
    for (final w in (manifest['worlds'] as List).cast<Map<String, dynamic>>())
      [for (final e in w.entries) field(e.key, e.value)].join(', '),
  ];
  return '{\n'
      '  "schemaVersion": ${manifest['schemaVersion']},\n'
      '  "worlds": [\n'
      '${worlds.map((w) => '    { $w }').join(',\n')}\n'
      '  ]\n'
      '}\n';
}

/// [pubspec] with the asset folders of [world] after those of the last world.
String withWorldAssets(String pubspec, String world) {
  final folder = RegExp(
    r'^( *)- assets/(?:levels|solutions)/w\d+/ *$',
    multiLine: true,
  );
  final last = folder.allMatches(pubspec).lastOrNull;
  if (last == null) {
    throw NewLevelException(
      'pubspec.yaml lists no level folders to add $world to',
    );
  }
  final indent = last.group(1)!;
  return pubspec.replaceRange(
    last.end,
    last.end,
    '\n$indent- assets/levels/$world/\n$indent- assets/solutions/$world/',
  );
}

/// A room with a ball over a pad: valid, playable, and quick to change.
String _levelJson(String id, String world, int index, String name) =>
    '''
{
  "schemaVersion": 1,
  "id": "$id",
  "worldId": "$world",
  "index": $index,
  "name": ${jsonEncode(name)},
  "world": { "width": 10, "height": 17.78, "gravity": [0, 10] },

  "launcher": { "position": [1.2, 1.5], "minAngle": -10, "maxAngle": 120 },

  "payloads": [
    { "id": "p1", "kind": "rubberBall", "position": [3.0, 7.0] }
  ],

  "anchors": [
    { "id": "a1", "position": [5.0, 4.0] }
  ],

  "targets": [
    { "id": "t1", "kind": "pad", "position": [7.6, 16.7], "size": [2.4, 1.0], "accepts": ["p1"] }
  ],

  "solids": [
    { "id": "floor", "type": "box", "position": [5, 17.5], "size": [10, 0.6], "material": "wood" },
    { "id": "wallL", "type": "box", "position": [0.15, 8.89], "size": [0.3, 17.78], "material": "wood" },
    { "id": "wallR", "type": "box", "position": [9.85, 8.89], "size": [0.3, 17.78], "material": "wood" },
    { "id": "shelf", "type": "box", "position": [3.0, 7.75], "size": [1.8, 0.4], "material": "wood" }
  ],

  "mechanisms": [],
  "hazards": [],
  "zones": [],
  "gears": [],

  "deliveries": [
    { "payloadId": "p1", "targetId": "t1" }
  ],

  "stars": { "maxMoves": 3 }
}
''';

String _brief(String id, String name) =>
    '''
# $id — $name
- World / slot:
- Variant of: none
- Aha:
- New element:
- Intended solution (moves):
- Alternative solutions accepted?:
- Gears: none
- maxMoves: 3
- Risks / tuning notes:
- Playtest notes: —
''';

/// Runs the tool on the project at [root] and returns its exit code.
int run(List<String> args, Directory root) {
  final NewLevelOptions options;
  try {
    options = parseNewLevelArgs(args);
  } on FormatException catch (e) {
    stderr
      ..writeln(e.message)
      ..writeln(_usageHeader)
      ..writeln(_parser.usage);
    return exitUsage;
  }
  if (options.help) {
    stdout
      ..writeln(_usageHeader)
      ..writeln(_parser.usage);
    return exitOk;
  }
  try {
    final written = createLevel(options, root);
    final id = options.levelId;
    stdout.writeln('''
Wrote:
${written.map((path) => '  $path').join('\n')}

Next (docs/07-level-design-guide.md §3):
  1. Fill in the brief and build the level in its JSON file.
  2. Play it: flutter run --dart-define=DEBUG_TOOLS=true
     Win it, then save the printed solution as
     assets/solutions/${options.worldId}/$id.solution.json
  3. dart run tool/validate_levels.dart --require-solutions
  4. flutter test test/replay
  5. dart run tool/fuzz_solution.dart $id''');
    return exitOk;
  } on NewLevelException catch (e) {
    stderr.writeln(e.message);
    return exitFailed;
  }
}

void main(List<String> args) => exitCode = run(args, Directory.current);
