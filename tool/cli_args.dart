// Shared argument-parsing helpers for the `tool/*.dart` command-line tools.
// Not a tool itself.
import 'package:args/args.dart';

/// Exit code for success.
const int exitOk = 0;

/// Exit code for a failed check (validation errors, fuzz below target).
const int exitFailed = 1;

/// Exit code for bad command-line arguments (`EX_USAGE`).
const int exitUsage = 64;

/// Parses [args] with [parser], rewording [ArgParserException]s as plain
/// [FormatException]s via [usageErrorMessage].
ArgResults parseArgs(ArgParser parser, List<String> args) {
  try {
    return parser.parse(args);
  } on ArgParserException catch (e) {
    throw FormatException(usageErrorMessage(e));
  }
}

/// Rewords [e] in the tools' own terms: `Unknown argument: <arg>` and
/// `Missing value for <option>`, as before the switch to `package:args`.
String usageErrorMessage(ArgParserException e) {
  final name = e.argumentName;
  if (name == null) return e.message;
  if (e.message.startsWith('Could not find an option')) {
    return 'Unknown argument: $name';
  }
  if (e.message.startsWith('Missing argument for')) {
    return 'Missing value for $name';
  }
  return e.message;
}
