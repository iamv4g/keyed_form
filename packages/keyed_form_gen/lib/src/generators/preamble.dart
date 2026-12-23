/// The `// ignore_for_file:` comment shared by every generated part file.
///
/// Placed in the file *header* — before `part of`, the same slot generators
/// like `freezed` use — rather than in the generated body: past `part of`,
/// `dart format` is free to reflow the blank line separating it from
/// whatever comes next, since it no longer sits at a fixed spot relative to
/// the file's very first directive.
///
/// The helpers [generatedPreamble] emits are unconditional (regardless of
/// whether the file's schema actually has a `List`/`Map` field), which is
/// why this suppresses `unused_element`.
const generatedIgnoreComment =
    '// ignore_for_file: type=lint, unused_element, sort_constructors_first, avoid_equals_and_hash_code_on_mutable_classes, specify_nonobvious_property_types';

/// The block emitted at the top of every generated part file's body: the
/// `_listEquals`/`_mapEquals`/`_mapHash` helpers used by generated
/// `operator ==`/`hashCode`, and the `_unset` sentinel used inside every
/// generated `_XCopyWithImpl.call()`.
///
/// Both the real `PartBuilder` ([KeyedFormGenerator], `lib/src/keyed_form_generator.dart`)
/// and the standalone `tool/regen_schema.dart` must emit byte-identical
/// output, so both call this instead of duplicating the string — the prior
/// duplication was itself the cause of one generator fix landing in only one
/// of the two places.
String generatedPreamble() {
  final buffer = StringBuffer();

  // List-field equality — order-sensitive (a List's identity includes order).
  buffer.writeln('bool _listEquals<T>(List<T>? a, List<T>? b) {');
  buffer.writeln('  if (identical(a, b)) return true;');
  buffer.writeln('  if (a == null || b == null) return false;');
  buffer.writeln('  if (a.length != b.length) return false;');
  buffer.writeln('  for (var i = 0; i < a.length; i++) {');
  buffer.writeln('    if (a[i] != b[i]) return false;');
  buffer.writeln('  }');
  buffer.writeln('  return true;');
  buffer.writeln('}');
  buffer.writeln();

  // Map-field equality/hash — order-independent (a Map's identity is its
  // key/value pairs, not their insertion order), so the hash combines
  // per-entry hashes with XOR rather than `Object.hashAll`, which would be
  // order-sensitive and break the equals/hashCode contract.
  buffer.writeln('bool _mapEquals<K, V>(Map<K, V>? a, Map<K, V>? b) {');
  buffer.writeln('  if (identical(a, b)) return true;');
  buffer.writeln('  if (a == null || b == null) return false;');
  buffer.writeln('  if (a.length != b.length) return false;');
  buffer.writeln('  for (final entry in a.entries) {');
  buffer.writeln(
    '    if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {',
  );
  buffer.writeln('      return false;');
  buffer.writeln('    }');
  buffer.writeln('  }');
  buffer.writeln('  return true;');
  buffer.writeln('}');
  buffer.writeln();
  buffer.writeln('int _mapHash(Map<Object?, Object?>? map) {');
  buffer.writeln('  if (map == null) return 0;');
  buffer.writeln('  var hash = 0;');
  buffer.writeln('  for (final entry in map.entries) {');
  buffer.writeln('    hash ^= Object.hash(entry.key, entry.value);');
  buffer.writeln('  }');
  buffer.writeln('  return hash;');
  buffer.writeln('}');
  buffer.writeln();

  // The copyWith sentinel — used only inside each generated
  // `_XCopyWithImpl.call()` override to distinguish "not passed" from
  // "explicitly passed null"; the public `XCopyWith.call()` interface each
  // class exposes is fully typed and never sees `_unset`.
  buffer.writeln('const _unset = Object();');
  buffer.writeln();

  // Wire-format readers for `fromMap`: a nested object decoded from JSON is a
  // `Map<String, dynamic>` (returned as is); an enum arrives by `name`.
  buffer.writeln('Map<String, Object?> _ksMap(Object? value) =>');
  buffer.writeln(
    '    value is Map<String, Object?> ? value : '
    'Map<String, Object?>.from(value! as Map);',
  );
  buffer.writeln();
  buffer.writeln('E _ksEnum<E extends Enum>(List<E> values, Object? value) =>');
  buffer.writeln('    value is E ? value : values.byName(value! as String);');
  buffer.writeln();
  return buffer.toString();
}
