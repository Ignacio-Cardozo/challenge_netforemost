import 'dart:convert';
import 'dart:io';

/// Reads and decodes the JSON fixture `test/fixtures/[name]`.
Object? fixture(String name) =>
    jsonDecode(File('test/fixtures/$name').readAsStringSync());

/// Reads a fixture whose root is a JSON object.
Map<String, Object?> fixtureMap(String name) =>
    fixture(name) as Map<String, Object?>;

/// Reads a fixture whose root is a JSON array.
List<Object?> fixtureList(String name) => fixture(name) as List<Object?>;
