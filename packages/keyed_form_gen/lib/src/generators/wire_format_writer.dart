/// Emits the wire-format members of a generated model: `fromMap`, `toJson`
/// and the static `parse` / `parseAsync`.
///
/// `fromMap` builds a model from a map that already passed the schema, so it
/// reads each field as the type its validator accepts, including the wire
/// forms `KSValidator.coerce` allows: an enum by name, a `double` from an
/// `int`, an `int` from an integral `double`, and lists and maps decoded as
/// `List<dynamic>` / `Map<String, dynamic>`. `toJson` is `toMap` with enums
/// written by name, so `jsonEncode(model.toJson())` round-trips through
/// `parse`.
library;

import '../models/schema_model.dart';

/// `factory Name.fromMap(Map<String, Object?> map)` for a plain class or a
/// union variant.
void writeFromMap(StringBuffer buffer, String name, ParsedClass parsedClass) {
  buffer.writeln(
    '  /// Builds a [$name] from [map], its `toMap()` or `toJson()` form.',
  );
  buffer.writeln(
    '  /// [map] must already satisfy the schema: use `parse` for untrusted',
  );
  buffer.writeln('  /// input.');
  buffer.writeln('  factory $name.fromMap(Map<String, Object?> map) => $name(');
  if (parsedClass.isListItem) {
    buffer.writeln(
      "    clientId: (map['clientId'] as String?) ?? const Uuid().v4(),",
    );
  }
  for (final f in parsedClass.fields) {
    buffer.writeln('    ${f.name}: ${_readField(f)},');
  }
  buffer.writeln('  );');
  buffer.writeln();
}

/// `factory Base.fromMap(...)` for a union base: dispatches on the
/// discriminator to the variant's `fromMap`.
void writeUnionFromMap(StringBuffer buffer, ParsedClass parsedClass) {
  final name = parsedClass.name;
  final disc = parsedClass.unionDiscriminator!;
  buffer.writeln(
    '  /// Builds the [$name] variant that `map[\'$disc\']` names. The map must',
  );
  buffer.writeln(
    '  /// already satisfy the schema: use `parse` for untrusted input.',
  );
  buffer.writeln(
    '  factory $name.fromMap(Map<String, Object?> map) => '
    "switch (map['$disc']?.toString()) {",
  );
  for (final v in (parsedClass.unionVariants ?? const {}).values) {
    buffer.writeln(
      "    '${v.unionDiscriminatorValue}' => ${v.name}.fromMap(map),",
    );
  }
  buffer.writeln(
    "    final other => throw ArgumentError.value(other, '$disc', "
    "'No $name variant'),",
  );
  buffer.writeln('  };');
  buffer.writeln();
}

/// `Map<String, Object?> toJson()` for a plain class or a union variant.
void writeToJson(
  StringBuffer buffer,
  String name,
  ParsedClass parsedClass, {
  String? discriminator,
}) {
  buffer.writeln(
    '  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse',
  );
  buffer.writeln('  /// of `fromMap` and `parse`.');
  if (discriminator != null) buffer.writeln('  @override');
  buffer.writeln('  Map<String, Object?> toJson() => {');
  if (discriminator != null) {
    buffer.writeln("    '$discriminator': $discriminator,");
  }
  if (parsedClass.isListItem) {
    buffer.writeln("    'clientId': clientId,");
  }
  for (final f in parsedClass.fields) {
    buffer.writeln("    '${f.name}': ${_writeField(f)},");
  }
  buffer.writeln('  };');
  buffer.writeln();
}

/// `toJson()` for a union base: dispatches to the variant.
void writeUnionToJson(StringBuffer buffer, ParsedClass parsedClass) {
  buffer.writeln(
    '  /// [toMap] in JSON-safe form: enums are written by `name`.',
  );
  buffer.writeln('  Map<String, Object?> toJson() => switch (this) {');
  for (final v in (parsedClass.unionVariants ?? const {}).values) {
    buffer.writeln('    ${v.name} x => x.toJson(),');
  }
  buffer.writeln('  };');
  buffer.writeln();
}

/// The static `parse` / `parseAsync` of a class with a schema.
void writeParse(StringBuffer buffer, String name, String schemaCall) {
  buffer.writeln(
    '  /// Validates [input], such as a decoded JSON body, against the schema',
  );
  buffer.writeln(
    '  /// and builds a [$name] when it passes. A wrongly typed field is a',
  );
  buffer.writeln('  /// field error, never a thrown `TypeError`.');
  buffer.writeln(
    '  static KSParseResult<$name> parse(Object? input) => '
    '$schemaCall.parse(input, $name.fromMap);',
  );
  buffer.writeln();
  buffer.writeln('  /// [parse] with async refinements.');
  buffer.writeln(
    '  static Future<KSParseResult<$name>> parseAsync(Object? input) => '
    '$schemaCall.parseAsync(input, $name.fromMap);',
  );
  buffer.writeln();
}

const _numberTypes = {'int', 'double', 'num'};

/// The expression reading [f] out of `map`.
String _readField(ParsedField f) {
  final raw = "map['${f.name}']";
  final nullable = f.dartType.endsWith('?');
  final fallback = f.defaultValue ?? (nullable ? 'null' : null);
  final convert = _convert(f, raw);
  if (fallback == null) return convert;
  // A plain cast already yields null for a missing nullable value.
  if (fallback == 'null' && convert == '$raw as ${f.nonNullDartType}') {
    return '$raw as ${f.dartType}';
  }
  return '$raw == null ? $fallback : $convert';
}

/// The expression converting the non-null wire value [x] of [f].
String _convert(ParsedField f, String x) {
  final nested = f.nestedClass;
  if (f.isList) {
    final item = nested != null
        ? '${nested.name}.fromMap(_ksMap(e))'
        : _convertScalar(f.listItemType ?? 'Object', 'e', f.listItemIsEnum);
    return '[for (final e in $x as List) $item]';
  }
  if (f.isNestedObject && nested != null) {
    return '${nested.name}.fromMap(_ksMap($x))';
  }
  final type = f.nonNullDartType;
  if (type.startsWith('Map<')) return '$type.from($x as Map)';
  return _convertScalar(type, x, f.isEnum);
}

String _convertScalar(String type, String x, bool isEnum) {
  if (isEnum) return '_ksEnum($type.values, $x)';
  if (type == 'int') return '($x as num).toInt()';
  if (type == 'double') return '($x as num).toDouble()';
  if (_numberTypes.contains(type)) return '$x as num';
  return '$x as $type';
}

/// The JSON-safe expression writing [f].
String _writeField(ParsedField f) {
  final nested = f.nestedClass;
  if (f.isList && nested != null) {
    return '${f.name}.map((e) => e.toJson()).toList()';
  }
  if (f.isNestedObject && nested != null) {
    final access = f.dartType.endsWith('?') ? '?.' : '.';
    return '${f.name}${access}toJson()';
  }
  if (f.isList && f.listItemIsEnum) {
    return '${f.name}.map((e) => e.name).toList()';
  }
  if (f.isEnum) {
    return f.dartType.endsWith('?') ? '${f.name}?.name' : '${f.name}.name';
  }
  return f.name;
}
