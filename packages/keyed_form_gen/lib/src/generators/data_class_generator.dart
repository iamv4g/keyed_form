import '../models/schema_model.dart';
import '../naming.dart';
import 'optics_wrapper_generator.dart';
import 'value_semantics_writer.dart';
import 'wire_format_writer.dart';

/// `?.` for a nullable field, `.` otherwise (a `?.` on a non-nullable
/// receiver is an analyzer warning in the generated file).
String _access(ParsedField f) => f.dartType.endsWith('?') ? '?.' : '.';

class DataClassGenerator {
  const DataClassGenerator();

  /// Emits `_validationValues`, this class's field values in schema-declared
  /// order — what `KSObject.validateValues` reads instead of a materialised
  /// `toMap()` (a list literal: no per-key hashing, O(1) access). Nested
  /// objects / lists are still mapped (the schema engine recurses on maps);
  /// scalars are passed directly, so a flat form allocates no map per
  /// keystroke. Order must match the schema's `fields` iteration order — both
  /// come from the same `ks.object({...})` literal.
  void _writeValidationValues(StringBuffer buffer, ParsedClass parsedClass) {
    buffer.writeln('  List<Object?> get _validationValues => [');
    for (final f in parsedClass.fields) {
      if (f.isList && f.nestedClass != null) {
        buffer.writeln('    ${f.name}.map((e) => e.toMap()).toList(),');
      } else if (f.isNestedObject && f.nestedClass != null) {
        buffer.writeln('    ${f.name}${_access(f)}toMap(),');
      } else {
        buffer.writeln('    ${f.name},');
      }
    }
    buffer.writeln('  ];');
    buffer.writeln();
  }

  String generate(
    ParsedClass parsedClass, {
    List<ParsedClass> allClasses = const [],
    String suffix = 'Schema',
  }) {
    final String code;
    if (parsedClass.isUnion) {
      code = _generateUnionBaseClass(
        parsedClass,
        allClasses: allClasses,
        suffix: suffix,
      );
    } else if (parsedClass.unionBaseClass != null) {
      code = _generateUnionVariantClass(
        parsedClass,
        allClasses: allClasses,
        suffix: suffix,
      );
    } else {
      code = _generateNormalClass(
        parsedClass,
        allClasses: allClasses,
        suffix: suffix,
      );
    }
    return _dropEmptyNamedParameters(code);
  }

  /// A class with no fields (a union base whose variants share none, or an
  /// empty variant, outside a list so without `clientId`) would get
  /// `({\n})`, an empty named-parameter list, which is a syntax error, in
  /// its constructor, `create` and `copyWith`. Generated code never passes an
  /// empty map literal positionally, so this only ever matches those.
  static final _emptyNamedParameters = RegExp(r'\(\{\s*\}\)');

  static String _dropEmptyNamedParameters(String code) =>
      code.replaceAll(_emptyNamedParameters, '()');

  String _generateUnionBaseClass(
    ParsedClass parsedClass, {
    List<ParsedClass> allClasses = const [],
    String suffix = 'Schema',
  }) {
    final buffer = StringBuffer();
    final name = parsedClass.name;
    final disc = parsedClass.unionDiscriminator!;

    final allFields = <FieldDef>[];
    if (parsedClass.isListItem) {
      allFields.add(
        FieldDef(
          name: 'clientId',
          type: 'String',
          isRequired: true,
          isClientId: true,
        ),
      );
    }
    for (final f in parsedClass.fields) {
      allFields.add(
        FieldDef(
          name: f.name,
          type: f.dartType,
          defaultValue: f.defaultValue,
          isRequired:
              !f.isNullable &&
              f.defaultValue == null &&
              !f.isOptional &&
              !f.dartType.endsWith('?'),
        ),
      );
    }

    writeUnionBaseCopyWith(
      buffer,
      name,
      allFields,
      parsedClass.unionVariants ?? const {},
    );

    // 1. sealed class
    final sealedImpl = parsedClass.isListItem ? ' implements KeyedRow' : '';
    buffer.writeln('sealed class $name$sealedImpl {');
    buffer.writeln('  const $name({');
    for (final f in allFields) {
      if (f.isRequired) {
        buffer.writeln('    required this.${f.name},');
      } else if (f.defaultValue != null) {
        buffer.writeln('    this.${f.name} = ${f.defaultValue},');
      } else {
        buffer.writeln('    this.${f.name},');
      }
    }
    buffer.writeln('  });');
    buffer.writeln();

    for (final f in allFields) {
      buffer.writeln('  final ${f.type} ${f.name};');
    }
    buffer.writeln();
    buffer.writeln('  String get $disc;');
    buffer.writeln();

    // copyWith — the XCopyWith interface + impl are emitted just before
    // this class (see writeUnionBaseCopyWith); this is just the getter.
    buffer.writeln(
      '  ${name}CopyWith<$name> get copyWith => _${name}CopyWithImpl(this);',
    );
    buffer.writeln();

    // toMap
    buffer.writeln('  Map<String, Object?> toMap() => switch (this) {');
    if (parsedClass.unionVariants != null) {
      for (final v in parsedClass.unionVariants!.values) {
        buffer.writeln('    ${v.name} x => x.toMap(),');
      }
    }
    buffer.writeln('  };');
    buffer.writeln();

    writeUnionToJson(buffer, parsedClass);
    writeUnionFromMap(buffer, parsedClass);

    // validate
    buffer.writeln(
      '  FieldErrors<String> validate([FieldKey? scope]) => switch (this) {',
    );
    if (parsedClass.unionVariants != null) {
      for (final v in parsedClass.unionVariants!.values) {
        buffer.writeln('    ${v.name} x => x.validate(scope),');
      }
    }
    buffer.writeln('  };');
    buffer.writeln();

    // validateAsync
    buffer.writeln(
      '  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) => '
      'switch (this) {',
    );
    if (parsedClass.unionVariants != null) {
      for (final v in parsedClass.unionVariants!.values) {
        buffer.writeln('    ${v.name} x => x.validateAsync(scope),');
      }
    }
    buffer.writeln('  };');
    buffer.writeln();

    buffer.writeln('}');
    buffer.writeln();

    // Variant-ref container (library-private)
    final variantsName = getVariantsClassName(name, suffix);
    buffer.writeln('abstract final class $variantsName {');
    if (parsedClass.unionVariants != null) {
      for (final entry in parsedClass.unionVariants!.entries) {
        final variantKey = entry.key;
        final variantClass = entry.value;
        buffer.writeln(
          '  static final $variantKey = '
          'VariantFieldRef<$name, ${variantClass.name}>.type();',
        );
      }
    }
    buffer.writeln('}');
    buffer.writeln();

    // Fields container
    final fieldsName = getFieldsClassName(name, suffix);
    buffer.writeln('abstract final class $fieldsName {');

    for (final f in parsedClass.fields) {
      buffer.writeln(
        '  static StrictFieldRef<$name, ${f.dartType}> get ${f.name} => '
        'StrictFieldRef<$name, ${f.dartType}>.of(',
      );
      buffer.writeln("    key: FieldKey.name('${f.name}'),");
      buffer.writeln('    get: (x) => x.${f.name},');
      buffer.writeln('    set: (x, v) => x.copyWith(${f.name}: v),');
      buffer.writeln('  );');
      buffer.writeln();
    }
    buffer.writeln('}');
    buffer.writeln();

    return buffer.toString();
  }

  String _generateUnionVariantClass(
    ParsedClass parsedClass, {
    List<ParsedClass> allClasses = const [],
    String suffix = 'Schema',
  }) {
    final buffer = StringBuffer();
    final name = parsedClass.name;
    final base = parsedClass.unionBaseClass!;
    final disc = base.unionDiscriminator!;
    final discVal = parsedClass.unionDiscriminatorValue!;
    final schemaName = parsedClass.schemaName;
    final schemaCall = parsedClass.isFunction ? '$schemaName()' : schemaName;

    final allFields = <FieldDef>[];
    if (parsedClass.isListItem) {
      allFields.add(
        FieldDef(
          name: 'clientId',
          type: 'String',
          isRequired: true,
          isClientId: true,
        ),
      );
    }
    for (final f in parsedClass.fields) {
      allFields.add(
        FieldDef(
          name: f.name,
          type: f.dartType,
          defaultValue: f.defaultValue,
          isRequired:
              !f.isNullable &&
              f.defaultValue == null &&
              !f.isOptional &&
              !f.dartType.endsWith('?'),
        ),
      );
    }

    final baseFieldNames = base.fields.map((f) => f.name).toSet();
    if (base.isListItem) baseFieldNames.add('clientId');

    writeCopyWithInterfaceAndImpl(
      buffer,
      name,
      allFields,
      implementsInterface: '${base.name}CopyWith',
    );

    buffer.writeln('class $name extends ${base.name} {');
    buffer.writeln('  const $name({');
    for (final f in allFields) {
      final isSuper = baseFieldNames.contains(f.name);
      final prefix = isSuper ? 'super.' : 'this.';
      if (f.isRequired) {
        buffer.writeln('    required $prefix${f.name},');
      } else if (f.defaultValue != null) {
        buffer.writeln('    $prefix${f.name} = ${f.defaultValue},');
      } else {
        buffer.writeln('    $prefix${f.name},');
      }
    }
    buffer.writeln('  });');
    buffer.writeln();

    for (final f in allFields) {
      if (!baseFieldNames.contains(f.name)) {
        buffer.writeln('  final ${f.type} ${f.name};');
      } else {
        final baseField = base.fields
            .where((bf) => bf.name == f.name)
            .firstOrNull;
        if (baseField != null &&
            baseField.dartType != f.type &&
            baseField.dartType == '${f.type}?') {
          buffer.writeln('  @override');
          buffer.writeln('  ${f.type} get ${f.name} => super.${f.name}!;');
          buffer.writeln();
        }
      }
    }
    if (allFields.any((f) => !baseFieldNames.contains(f.name))) {
      buffer.writeln();
    }

    buffer.writeln('  @override');
    buffer.writeln("  String get $disc => '$discVal';");
    buffer.writeln();

    // Factory create method
    buffer.writeln(
      '  /// Creates a new [$name] instance with auto-generated UUID if needed.',
    );
    buffer.writeln('  factory $name.create({');
    for (final f in allFields) {
      if (f.isClientId) {
        buffer.writeln('    String? clientId,');
      } else {
        final nullableType = f.type.endsWith('?') ? f.type : '${f.type}?';
        buffer.writeln('    $nullableType ${f.name},');
      }
    }
    buffer.writeln('  }) {');
    buffer.writeln('    return $name(');
    for (final f in allFields) {
      if (f.isClientId) {
        buffer.writeln('      clientId: clientId ?? const Uuid().v4(),');
      } else if (f.defaultValue != null) {
        buffer.writeln('      ${f.name}: ${f.name} ?? ${f.defaultValue},');
      } else {
        buffer.writeln('      ${f.name}: ${f.name},');
      }
    }
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln();

    // copyWith — the XCopyWith interface + impl are emitted just before
    // this class (see writeCopyWithInterfaceAndImpl); this is just the
    // (overriding) getter.
    buffer.writeln('  @override');
    buffer.writeln(
      '  ${name}CopyWith<$name> get copyWith => _${name}CopyWithImpl(this);',
    );
    buffer.writeln();

    // toMap method
    buffer.writeln('  @override');
    buffer.writeln('  Map<String, Object?> toMap() => {');
    buffer.writeln("    '$disc': $disc,");
    if (parsedClass.isListItem) {
      buffer.writeln("    'clientId': clientId,");
    }
    for (final f in parsedClass.fields) {
      if (f.isList && f.nestedClass != null) {
        buffer.writeln(
          "    '${f.name}': ${f.name}.map((e) => e.toMap()).toList(),",
        );
      } else if (f.isNestedObject && f.nestedClass != null) {
        buffer.writeln("    '${f.name}': ${f.name}${_access(f)}toMap(),");
      } else {
        buffer.writeln("    '${f.name}': ${f.name},");
      }
    }
    buffer.writeln('  };');
    buffer.writeln();

    writeToJson(buffer, name, parsedClass, discriminator: disc);
    writeFromMap(buffer, name, parsedClass);

    // Validation methods
    if (schemaName.isNotEmpty) {
      _writeValidationValues(buffer, parsedClass);
      buffer.writeln('  @override');
      buffer.writeln(
        '  FieldErrors<String> validate([FieldKey? scope]) => '
        '$schemaCall.validateValues(_validationValues, scope: scope);',
      );
      buffer.writeln();
      buffer.writeln('  @override');
      buffer.writeln(
        '  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) => '
        '$schemaCall.validateValuesAsync(_validationValues, scope: scope);',
      );
      buffer.writeln();
    }

    // operator ==
    writeEquality(buffer, name, allFields);

    // hashCode
    writeHashCode(buffer, allFields);

    buffer.writeln('}');
    buffer.writeln();

    // Fields container
    final fieldsName = getFieldsClassName(name, suffix);
    buffer.writeln('abstract final class $fieldsName {');

    for (final f in parsedClass.fields) {
      buffer.writeln(
        '  static StrictFieldRef<$name, ${f.dartType}> get ${f.name} => '
        'StrictFieldRef<$name, ${f.dartType}>.of(',
      );
      buffer.writeln("    key: FieldKey.name('${f.name}'),");
      buffer.writeln('    get: (x) => x.${f.name},');
      buffer.writeln('    set: (x, v) => x.copyWith(${f.name}: v),');
      buffer.writeln('  );');
      buffer.writeln();
    }
    buffer.writeln('}');
    buffer.writeln();

    return buffer.toString();
  }

  String _generateNormalClass(
    ParsedClass parsedClass, {
    List<ParsedClass> allClasses = const [],
    String suffix = 'Schema',
  }) {
    final buffer = StringBuffer();
    final name = parsedClass.name;
    final schemaName = parsedClass.schemaName;
    final schemaCall = parsedClass.isFunction ? '$schemaName()' : schemaName;

    // Header parameters for Primary Constructor: class Name({ ... })
    final allFields = <FieldDef>[];

    if (parsedClass.isListItem) {
      allFields.add(
        FieldDef(
          name: 'clientId',
          type: 'String',
          isRequired: true,
          isClientId: true,
        ),
      );
    }

    for (final f in parsedClass.fields) {
      allFields.add(
        FieldDef(
          name: f.name,
          type: f.dartType,
          defaultValue: f.defaultValue,
          isRequired:
              !f.isNullable &&
              f.defaultValue == null &&
              !f.isOptional &&
              !f.dartType.endsWith('?'),
        ),
      );
    }

    writeCopyWithInterfaceAndImpl(buffer, name, allFields);

    // 1. Class & Const Constructor declaration
    final classImpl = parsedClass.isListItem ? ' implements KeyedRow' : '';
    buffer.writeln('class $name$classImpl {');
    buffer.writeln('  const $name({');
    for (final f in allFields) {
      if (f.isRequired) {
        buffer.writeln('    required this.${f.name},');
      } else if (f.defaultValue != null) {
        buffer.writeln('    this.${f.name} = ${f.defaultValue},');
      } else {
        buffer.writeln('    this.${f.name},');
      }
    }
    buffer.writeln('  });');
    buffer.writeln();

    // Fields declaration
    for (final f in allFields) {
      buffer.writeln('  final ${f.type} ${f.name};');
    }
    buffer.writeln();

    // 2. Factory create method
    buffer.writeln(
      '  /// Creates a new [$name] instance with auto-generated UUID if needed.',
    );
    buffer.writeln('  factory $name.create({');
    for (final f in allFields) {
      if (f.isClientId) {
        buffer.writeln('    String? clientId,');
      } else {
        final nullableType = f.type.endsWith('?') ? f.type : '${f.type}?';
        buffer.writeln('    $nullableType ${f.name},');
      }
    }
    buffer.writeln('  }) {');
    buffer.writeln('    return $name(');
    for (final f in allFields) {
      if (f.isClientId) {
        buffer.writeln('      clientId: clientId ?? const Uuid().v4(),');
      } else if (f.defaultValue != null) {
        buffer.writeln('      ${f.name}: ${f.name} ?? ${f.defaultValue},');
      } else {
        buffer.writeln('      ${f.name}: ${f.name},');
      }
    }
    buffer.writeln('    );');
    buffer.writeln('  }');
    buffer.writeln();

    // 3. copyWith — the XCopyWith interface + impl are emitted just before
    // this class (see writeCopyWithInterfaceAndImpl); this is just the
    // getter.
    buffer.writeln(
      '  ${name}CopyWith<$name> get copyWith => _${name}CopyWithImpl(this);',
    );
    buffer.writeln();

    // 4. toMap method
    buffer.writeln('  /// Converts this [$name] to a Map representation.');
    buffer.writeln('  Map<String, Object?> toMap() => {');
    if (parsedClass.isListItem) {
      buffer.writeln("    'clientId': clientId,");
    }
    for (final f in parsedClass.fields) {
      if (f.isList && f.nestedClass != null) {
        buffer.writeln(
          "    '${f.name}': ${f.name}.map((e) => e.toMap()).toList(),",
        );
      } else if (f.isNestedObject && f.nestedClass != null) {
        buffer.writeln("    '${f.name}': ${f.name}${_access(f)}toMap(),");
      } else {
        buffer.writeln("    '${f.name}': ${f.name},");
      }
    }
    buffer.writeln('  };');
    buffer.writeln();

    writeToJson(buffer, name, parsedClass);
    writeFromMap(buffer, name, parsedClass);

    // 5. Validation methods (for classes with a schema)
    if (schemaName.isNotEmpty) {
      _writeValidationValues(buffer, parsedClass);
      buffer.writeln(
        '  /// Validates this [$name] against its schema. Pass [scope] (a '
        '`FieldKey`)\n'
        '  /// to re-check only that subtree — see `KeyedFormController.scopeOf`.',
      );
      buffer.writeln(
        '  FieldErrors<String> validate([FieldKey? scope]) => '
        '$schemaCall.validateValues(_validationValues, scope: scope);',
      );
      buffer.writeln();
      buffer.writeln(
        '  /// Asynchronously validates this [$name] against its schema.',
      );
      buffer.writeln(
        '  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) => '
        '$schemaCall.validateValuesAsync(_validationValues, scope: scope);',
      );
      buffer.writeln();
      buffer.writeln(
        '  /// Static validator — assignable straight to '
        '`KeyedFormController.resolver`.',
      );
      buffer.writeln(
        '  static FieldErrors<String> validateData($name schema, '
        '[FieldKey? scope]) => schema.validate(scope);',
      );
      buffer.writeln();
      buffer.writeln('  /// Static async validator for [$name].');
      buffer.writeln(
        '  static Future<FieldErrors<String>> validateDataAsync($name schema, '
        '[FieldKey? scope]) => schema.validateAsync(scope);',
      );
      buffer.writeln();
      writeParse(buffer, name, schemaCall);
      buffer.writeln(
        '  /// The default `KeyedFormController.scopeOf` for [$name] — a write '
        'inside a\n'
        '  /// list row re-validates just that row, otherwise its top-level '
        'field.',
      );
      buffer.writeln(
        '  static FieldKey? scopeOf(FieldKey writtenKey) => '
        'rowScopeOf(writtenKey);',
      );
      buffer.writeln();
    }

    // 6. operator ==
    writeEquality(buffer, name, allFields);

    // 7. hashCode
    writeHashCode(buffer, allFields);

    // End class
    buffer.writeln('}');
    buffer.writeln();

    // 8. Generate Fields container class
    final fieldsName = getFieldsClassName(name, suffix);
    final wrappers = StringBuffer();
    final emittedWrappers = <String>{};
    buffer.writeln('abstract final class $fieldsName {');

    for (final f in parsedClass.fields) {
      // On the root, a non-list nested-object field is reached through its
      // own `<Field>FieldRefs` wrapper (e.g. `TourInfoBuilderFields.info.name`)
      // rather than the raw segment field reference.
      if (!parsedClass.isListItem &&
          f.isNestedObject &&
          f.nestedClass != null) {
        final wrapperName = wrapperClassName(f.name);
        final refined = (f.isNullable || f.isOptional) ? '.whenPresent()' : '';
        buffer.writeln(
          '  /// Field references for the nested `${f.name}` object — '
          '`$fieldsName.${f.name}.<field>`. Also a field reference to the whole '
          '`${f.nestedClass!.name}` for `patch`.',
        );
        buffer.writeln('  static $wrapperName get ${f.name} => $wrapperName(');
        buffer.writeln('    StrictFieldRef<$name, ${f.dartType}>.of(');
        buffer.writeln("      key: FieldKey.name('${f.name}'),");
        buffer.writeln('      get: (x) => x.${f.name},');
        buffer.writeln('      set: (x, v) => x.copyWith(${f.name}: v),');
        buffer.writeln('    )$refined,');
        buffer.writeln('  );');
        buffer.writeln();
        emitObjectWrapper(
          wrappers,
          emittedWrappers,
          name,
          f.nestedClass!,
          wrapperName,
          suffix,
        );
        continue;
      }
      buffer.writeln(
        '  static StrictFieldRef<$name, ${f.dartType}> get ${f.name} => '
        'StrictFieldRef<$name, ${f.dartType}>.of(',
      );
      buffer.writeln("    key: FieldKey.name('${f.name}'),");
      buffer.writeln('    get: (x) => x.${f.name},');
      buffer.writeln('    set: (x, v) => x.copyWith(${f.name}: v),');
      buffer.writeln('  );');
      buffer.writeln();
    }

    if (!parsedClass.isListItem) {
      generateNestedNavigators(
        buffer: buffer,
        wrappers: wrappers,
        emittedWrappers: emittedWrappers,
        rootClassName: name,
        currentClass: parsedClass,
        pathSegs: const [],
        ancestorClasses: const [],
        suffix: suffix,
      );
    }

    buffer.writeln('}');
    buffer.writeln();

    buffer.write(wrappers);

    return buffer.toString();
  }
}
