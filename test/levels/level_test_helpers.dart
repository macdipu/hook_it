import 'dart:convert';
import 'dart:io';

/// Reads a fresh, mutable copy of the valid level fixture.
Map<String, dynamic> validLevelJson() =>
    jsonDecode(File('test/levels/fixtures/valid_level.json').readAsStringSync())
        as Map<String, dynamic>;

/// The list [key] of [json], typed for mutation.
List<dynamic> listOf(Map<String, dynamic> json, String key) =>
    json[key] as List<dynamic>;

/// The entity with [id] in the list [key] of [json].
Map<String, dynamic> entity(Map<String, dynamic> json, String key, String id) =>
    listOf(
      json,
      key,
    ).cast<Map<String, dynamic>>().firstWhere((e) => e['id'] == id);
