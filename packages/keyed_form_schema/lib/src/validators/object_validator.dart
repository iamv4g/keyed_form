import 'dart:async';

import 'package:keyed_form_core/keyed_form_core.dart';

import '../error.dart';
import '../issue.dart';
import '../parse_result.dart';
import 'list_validator.dart';
import 'map_input.dart';
import 'union_validator.dart';
import 'validator.dart';

/// A cross-field check attached with [KSObject.refine]: `test` receives the
/// whole data map, `path` / `key` place the resulting error on a field
/// (defaulting to the object root), `when` gates it, `abort` stops later
/// refinements, and `params` flows into the [KSCustomIssue].
typedef ObjectRefinement = ({
  FutureOr<bool> Function(Map<String, Object?> data) test,
  KSError? error,
  String? path,
  FieldKey? key,
  bool Function(Map<String, Object?> data)? when,
  bool abort,
  Map<String, Object?>? params,
});

/// Object validator representing a structured form schema.
class KSObject extends KSValidator<Map<String, Object?>?> {
  KSObject(
    this.fields, {
    this.className,
    List<ObjectRefinement>? refinements,
    this.isOptional = false,
    this.isNullable = false,
    this.error,
  }) : refinements = refinements ?? [];

  /// Explicit name for the generated data class, or `null` to derive it from
  /// the schema variable / field name.
  final String? className;

  /// The field validators, keyed by field name.
  final Map<String, KSValidator<Object?>> fields;

  /// Cross-field checks added with [refine], run after per-field validation.
  final List<ObjectRefinement> refinements;

  /// [fields] as a fixed list, so validation does not re-materialise the
  /// `entries` iterable on every call. A [KSObject] is built once (via
  /// `ks.object(...)`) and reused for every keystroke.
  late final List<MapEntry<String, KSValidator<Object?>>> _fieldList = fields
      .entries
      .toList(growable: false);

  /// The per-field [FieldKey]s relative to this object's root, computed once.
  /// A `FieldKey` is immutable; without this the same N keys are rebuilt on
  /// every validation.
  late final Map<String, FieldKey> _fieldKeys = {
    for (final name in fields.keys) name: FieldKey.name(name),
  };

  /// [rootPrefix] + the cached key for [fieldName], skipping the concat for
  /// the common top-level (root prefix) case.
  FieldKey _fieldKey(FieldKey rootPrefix, String fieldName) => rootPrefix.isRoot
      ? _fieldKeys[fieldName]!
      : rootPrefix + _fieldKeys[fieldName]!;

  /// Zips positional [orderedValues] back to a `{name: value}` map — only for
  /// the refinement callbacks, which want the whole object.
  Map<String, Object?> _orderedMap(List<Object?> orderedValues) {
    final out = <String, Object?>{};
    for (var i = 0; i < _fieldList.length; i++) {
      out[_fieldList[i].key] = orderedValues[i];
    }
    return out;
  }

  // --- scoped validation --------------------------------------------------
  // A scoped call (`scope != null`) re-validates only the subtree at that
  // absolute key and must return errors *only* under it (asserted by the
  // controller). See `keyed_form/lib/src/keyed_form_resolver.dart`.

  /// Validation for [candidate] is wanted under [scope] when the two keys lie
  /// on one path — either contains the other. `scope == null` wants everything.
  static bool _inScope(FieldKey? scope, FieldKey candidate) =>
      scope == null || scope.contains(candidate) || candidate.contains(scope);

  /// Scope to hand to a nested validator: `null` (validate all of it) once
  /// [candidate] sits fully inside [scope]; otherwise [scope] unchanged so it
  /// keeps narrowing as the recursion descends.
  static FieldKey? _narrow(FieldKey? scope, FieldKey candidate) =>
      (scope == null || scope.contains(candidate)) ? null : scope;

  /// The absolute key a refinement's error lands on, relative to [rootPrefix].
  static FieldKey _refineKey(FieldKey rootPrefix, ObjectRefinement ref) =>
      ref.key != null
      ? rootPrefix + ref.key!
      : (ref.path != null ? rootPrefix + FieldKey.name(ref.path!) : rootPrefix);

  @override
  final bool isOptional;

  @override
  final bool isNullable;

  @override
  final KSError? error;

  @override
  String get expectedType => 'object';

  /// Accepts a map whose keys are all strings, such as a decoded JSON object.
  @override
  (Map<String, Object?>?,)? coerce(Object? input) {
    if (input == null) return (null,);
    final map = asStringKeyedMap(input);
    return map == null ? null : (map,);
  }

  /// Returns a copy with the given fields replaced.
  KSObject copyWith({
    String? className,
    Map<String, KSValidator<Object?>>? fields,
    List<ObjectRefinement>? refinements,
    bool? isOptional,
    bool? isNullable,
    KSError? error,
  }) {
    return KSObject(
      fields ?? this.fields,
      className: className ?? this.className,
      refinements: refinements ?? List.from(this.refinements),
      isOptional: isOptional ?? this.isOptional,
      isNullable: isNullable ?? this.isNullable,
      error: error ?? this.error,
    );
  }

  /// Allows the whole object to be omitted without failing.
  KSObject optional() => copyWith(isOptional: true);

  /// Allows the whole object to be `null` without failing.
  KSObject nullable() => copyWith(isNullable: true);

  /// Adds a cross-field check [test] (sync or async) over the whole data map.
  /// See [ObjectRefinement] for the parameter roles.
  KSObject refine(
    FutureOr<bool> Function(Map<String, Object?> data) test, {
    KSError? error,
    String? path,
    FieldKey? key,
    bool Function(Map<String, Object?> data)? when,
    bool abort = false,
    Map<String, Object?>? params,
  }) {
    final next = List<ObjectRefinement>.from(refinements)
      ..add((
        test: test,
        error: error,
        path: path,
        key: key,
        when: when,
        abort: abort,
        params: params,
      ));
    return copyWith(refinements: next);
  }

  /// Validates a present object whose field values are supplied positionally,
  /// **in this object's declared field order** ([fields] iteration order) —
  /// for the generated `validate()`, which passes a list literal instead of
  /// building a `Map` (no per-key hashing, O(1) access). Nested objects /
  /// lists must already be mapped by the caller (as `toMap()` would).
  /// Refinements still receive a map, rebuilt lazily only if one runs.
  /// Validates [input], an input of unknown type such as a decoded JSON body,
  /// and builds a typed value from it with [build] when it passes.
  ///
  /// An input that is not a string-keyed map fails with an invalid-type error
  /// at the root key. A field of the wrong type fails at that field's key
  /// instead of throwing. [build] runs only on input that passed, so it may
  /// read each field as the type its validator accepts. A generated model's
  /// `parse` calls this with its `fromMap`.
  KSParseResult<R> parse<R>(
    Object? input,
    R Function(Map<String, Object?> data) build,
  ) {
    final data = asStringKeyedMap(input);
    if (data == null) return KSParseFailure(_rootTypeErrors(input));
    final errors = validateMap(data);
    if (errors.isNotEmpty) return KSParseFailure(errors);
    return KSParseSuccess(build(data));
  }

  /// The asynchronous form of [parse]: runs async refinements through
  /// [validateMapAsync].
  Future<KSParseResult<R>> parseAsync<R>(
    Object? input,
    R Function(Map<String, Object?> data) build,
  ) async {
    final data = asStringKeyedMap(input);
    if (data == null) return KSParseFailure(_rootTypeErrors(input));
    final errors = await validateMapAsync(data);
    if (errors.isNotEmpty) return KSParseFailure(errors);
    return KSParseSuccess(build(data));
  }

  FieldErrors<String> _rootTypeErrors(Object? input) =>
      FieldErrors({FieldKey.root: invalidTypeMessage(input)});

  FieldErrors<String> validateValues(
    List<Object?> orderedValues, {
    FieldKey? prefix,
    FieldKey? scope,
  }) {
    assert(
      orderedValues.length == _fieldList.length,
      'validateValues expects ${_fieldList.length} values in field order, '
      'got ${orderedValues.length}',
    );
    return validateMap(
      null,
      prefix: prefix,
      orderedValues: orderedValues,
      scope: scope,
    );
  }

  /// Synchronously validates [data] and returns [FieldErrors] keyed by [FieldKey].
  ///
  /// When [orderedValues] is given, fields are read from it positionally and
  /// [data] is only the (optional) refinement map — see [validateValues].
  ///
  /// [scope] (an absolute key) restricts the walk to that subtree — only
  /// fields / rows on its path are checked, and a refinement runs only when
  /// its target key is at or under [scope]. Every returned key is then at or
  /// under [scope].
  FieldErrors<String> validateMap(
    Map<String, Object?>? data, {
    FieldKey? prefix,
    List<Object?>? orderedValues,
    FieldKey? scope,
  }) {
    final rootPrefix = prefix ?? FieldKey.root;
    if (data == null && orderedValues == null) {
      if (isOptional || isNullable) return const FieldErrors.empty();
      final issue = const KSInvalidTypeIssue(
        expected: 'object',
        input: null,
        message: 'Required',
      );
      final msg = resolveIssue(issue, validatorError: error) ?? 'Required';
      return FieldErrors({rootPrefix: msg});
    }

    final errors = <FieldKey, String>{};

    // 1. Validate each field
    for (var i = 0; i < _fieldList.length; i++) {
      final entry = _fieldList[i];
      final fieldName = entry.key;
      final validator = entry.value;
      final fieldValue = orderedValues != null
          ? orderedValues[i]
          : data![fieldName];
      final fieldKey = _fieldKey(rootPrefix, fieldName);
      if (!_inScope(scope, fieldKey)) continue;
      final fieldScope = _narrow(scope, fieldKey);

      if (validator is KSObject) {
        final nestedMap = asStringKeyedMap(fieldValue);
        if (nestedMap == null && fieldValue != null) {
          if (scope == null || scope.contains(fieldKey)) {
            errors[fieldKey] = validator.invalidTypeMessage(fieldValue);
          }
          continue;
        }
        final nestedErrors = validator.validateMap(
          nestedMap,
          prefix: fieldKey,
          scope: fieldScope,
        );
        for (final k in nestedErrors.keys) {
          final err = nestedErrors.byKey(k);
          if (err != null) errors[k] = err;
        }
      } else if (validator is KSDiscriminatedUnion) {
        final nestedMap = asStringKeyedMap(fieldValue);
        if (nestedMap == null && fieldValue != null) {
          if (scope == null || scope.contains(fieldKey)) {
            errors[fieldKey] = validator.invalidTypeMessage(fieldValue);
          }
          continue;
        }
        final nestedErrors = validator.validateMap(
          nestedMap,
          prefix: fieldKey,
          scope: fieldScope,
        );
        for (final k in nestedErrors.keys) {
          final err = nestedErrors.byKey(k);
          if (err != null) errors[k] = err;
        }
      } else if (validator is KSList) {
        final listError = validator.validateInput(fieldValue);
        if (listError != null && (scope == null || scope.contains(fieldKey))) {
          errors[fieldKey] = listError;
        }
        if (fieldValue is List) {
          final elemValidator = validator.elementValidator;
          if (elemValidator is KSObject ||
              elemValidator is KSDiscriminatedUnion) {
            for (var j = 0; j < fieldValue.length; j++) {
              final item = fieldValue[j];
              final typedItem = asStringKeyedMap(item);
              if (typedItem == null) continue;
              final idVal = typedItem['clientId'] ?? typedItem['id'] ?? j;
              final itemKey = fieldKey + .id(idVal);
              if (!_inScope(scope, itemKey)) continue;
              final itemScope = _narrow(scope, itemKey);
              final itemErrors = elemValidator is KSObject
                  ? elemValidator.validateMap(
                      typedItem,
                      prefix: itemKey,
                      scope: itemScope,
                    )
                  : (elemValidator as KSDiscriminatedUnion).validateMap(
                      typedItem,
                      prefix: itemKey,
                      scope: itemScope,
                    );
              for (final k in itemErrors.keys) {
                final err = itemErrors.byKey(k);
                if (err != null) errors[k] = err;
              }
            }
          } else {
            // Scalar items: each one's own rules, keyed by position.
            final items = validator.coerce(fieldValue)?.$1;
            if (items != null) {
              for (var j = 0; j < items.length; j++) {
                final itemKey = fieldKey + .id(j);
                if (scope != null && !scope.contains(itemKey)) continue;
                final itemError = elemValidator.validate(items[j]);
                if (itemError != null) errors[itemKey] = itemError;
              }
            }
          }
        }
      } else {
        final error = validator.validateInput(fieldValue);
        if (error != null) {
          errors[fieldKey] = error;
        }
      }
    }

    // 2. Run object refinements — they take the whole map, so materialise one
    // (from [orderedValues]) only if a refinement will actually run: skip any
    // whose target key is outside [scope].
    var isAborted = false;
    final anyRefinement = refinements.any(
      (r) => scope == null || scope.contains(_refineKey(rootPrefix, r)),
    );
    final refineData = !anyRefinement
        ? const <String, Object?>{}
        : (data ?? _orderedMap(orderedValues!));
    for (final ref in refinements) {
      if (isAborted) break;
      if (scope != null && !scope.contains(_refineKey(rootPrefix, ref))) {
        continue;
      }
      if (ref.when != null && !ref.when!(refineData)) continue;

      final testResult = ref.test(refineData);
      if (testResult is Future) {
        throw const KSAsyncValidationError();
      }

      if (!testResult) {
        final targetKey = ref.key != null
            ? rootPrefix + ref.key!
            : (ref.path != null ? rootPrefix + .name(ref.path!) : rootPrefix);
        const defaultMsg = 'Invalid';
        final issue = KSCustomIssue(
          path: ref.path != null ? [ref.path!] : const [],
          params: ref.params,
          message: defaultMsg,
        );
        errors[targetKey] =
            resolveIssue(issue, ruleError: ref.error) ?? defaultMsg;
        if (ref.abort) {
          isAborted = true;
        }
      }
    }

    return FieldErrors(errors);
  }

  /// [validateValues] for [validateMapAsync].
  Future<FieldErrors<String>> validateValuesAsync(
    List<Object?> orderedValues, {
    FieldKey? prefix,
    FieldKey? scope,
  }) {
    assert(orderedValues.length == _fieldList.length);
    return validateMapAsync(
      null,
      prefix: prefix,
      orderedValues: orderedValues,
      scope: scope,
    );
  }

  /// Asynchronously validates [data] and returns [FieldErrors] keyed by [FieldKey].
  /// See [validateMap] for what [scope] does.
  Future<FieldErrors<String>> validateMapAsync(
    Map<String, Object?>? data, {
    FieldKey? prefix,
    List<Object?>? orderedValues,
    FieldKey? scope,
  }) async {
    final rootPrefix = prefix ?? FieldKey.root;
    if (data == null && orderedValues == null) {
      if (isOptional || isNullable) return const FieldErrors.empty();
      final issue = const KSInvalidTypeIssue(
        expected: 'object',
        input: null,
        message: 'Required',
      );
      final msg = resolveIssue(issue, validatorError: error) ?? 'Required';
      return FieldErrors({rootPrefix: msg});
    }

    final errors = <FieldKey, String>{};

    // 1. Validate each field
    for (var i = 0; i < _fieldList.length; i++) {
      final entry = _fieldList[i];
      final fieldName = entry.key;
      final validator = entry.value;
      final fieldValue = orderedValues != null
          ? orderedValues[i]
          : data![fieldName];
      final fieldKey = _fieldKey(rootPrefix, fieldName);
      if (!_inScope(scope, fieldKey)) continue;
      final fieldScope = _narrow(scope, fieldKey);

      if (validator is KSObject) {
        final nestedMap = asStringKeyedMap(fieldValue);
        if (nestedMap == null && fieldValue != null) {
          if (scope == null || scope.contains(fieldKey)) {
            errors[fieldKey] = validator.invalidTypeMessage(fieldValue);
          }
          continue;
        }
        final nestedErrors = await validator.validateMapAsync(
          nestedMap,
          prefix: fieldKey,
          scope: fieldScope,
        );
        for (final k in nestedErrors.keys) {
          final err = nestedErrors.byKey(k);
          if (err != null) errors[k] = err;
        }
      } else if (validator is KSDiscriminatedUnion) {
        final nestedMap = asStringKeyedMap(fieldValue);
        if (nestedMap == null && fieldValue != null) {
          if (scope == null || scope.contains(fieldKey)) {
            errors[fieldKey] = validator.invalidTypeMessage(fieldValue);
          }
          continue;
        }
        final nestedErrors = await validator.validateMapAsync(
          nestedMap,
          prefix: fieldKey,
          scope: fieldScope,
        );
        for (final k in nestedErrors.keys) {
          final err = nestedErrors.byKey(k);
          if (err != null) errors[k] = err;
        }
      } else if (validator is KSList) {
        final listError = await validator.validateInputAsync(fieldValue);
        if (listError != null && (scope == null || scope.contains(fieldKey))) {
          errors[fieldKey] = listError;
        }
        if (fieldValue is List) {
          final elemValidator = validator.elementValidator;
          if (elemValidator is KSObject ||
              elemValidator is KSDiscriminatedUnion) {
            for (var j = 0; j < fieldValue.length; j++) {
              final item = fieldValue[j];
              final typedItem = asStringKeyedMap(item);
              if (typedItem == null) continue;
              final idVal = typedItem['clientId'] ?? typedItem['id'] ?? j;
              final itemKey = fieldKey + .id(idVal);
              if (!_inScope(scope, itemKey)) continue;
              final itemScope = _narrow(scope, itemKey);
              final itemErrors = elemValidator is KSObject
                  ? await elemValidator.validateMapAsync(
                      typedItem,
                      prefix: itemKey,
                      scope: itemScope,
                    )
                  : await (elemValidator as KSDiscriminatedUnion)
                        .validateMapAsync(
                          typedItem,
                          prefix: itemKey,
                          scope: itemScope,
                        );
              for (final k in itemErrors.keys) {
                final err = itemErrors.byKey(k);
                if (err != null) errors[k] = err;
              }
            }
          } else {
            // Scalar items: each one's own rules, keyed by position.
            final items = validator.coerce(fieldValue)?.$1;
            if (items != null) {
              for (var j = 0; j < items.length; j++) {
                final itemKey = fieldKey + .id(j);
                if (scope != null && !scope.contains(itemKey)) continue;
                final itemError = await elemValidator.validateAsync(items[j]);
                if (itemError != null) errors[itemKey] = itemError;
              }
            }
          }
        }
      } else {
        final error = await validator.validateInputAsync(fieldValue);
        if (error != null) {
          errors[fieldKey] = error;
        }
      }
    }

    // 2. Run object refinements — materialise a map from [orderedValues] only
    // if a refinement will actually run (skip any whose target is outside
    // [scope]).
    var isAborted = false;
    final anyRefinement = refinements.any(
      (r) => scope == null || scope.contains(_refineKey(rootPrefix, r)),
    );
    final refineData = !anyRefinement
        ? const <String, Object?>{}
        : (data ?? _orderedMap(orderedValues!));
    for (final ref in refinements) {
      if (isAborted) break;
      if (scope != null && !scope.contains(_refineKey(rootPrefix, ref))) {
        continue;
      }
      if (ref.when != null && !ref.when!(refineData)) continue;

      final isValid = await ref.test(refineData);
      if (!isValid) {
        final targetKey = ref.key != null
            ? rootPrefix + ref.key!
            : (ref.path != null ? rootPrefix + .name(ref.path!) : rootPrefix);
        const defaultMsg = 'Invalid';
        final issue = KSCustomIssue(
          path: ref.path != null ? [ref.path!] : const [],
          params: ref.params,
          message: defaultMsg,
        );
        errors[targetKey] =
            resolveIssue(issue, ruleError: ref.error) ?? defaultMsg;
        if (ref.abort) {
          isAborted = true;
        }
      }
    }

    return FieldErrors(errors);
  }

  @override
  KSIssue? validateIssue(Map<String, Object?>? value) {
    if (value == null) {
      if (isOptional || isNullable) return null;
      return const KSInvalidTypeIssue(
        expected: 'object',
        input: null,
        message: 'Required',
      );
    }
    final errors = validateMap(value);
    if (errors.isNotEmpty) {
      return const KSCustomIssue(message: 'Invalid data');
    }
    return null;
  }

  @override
  String? validate(Map<String, Object?>? value) {
    final errors = validateMap(value);
    return errors.isEmpty ? null : 'Invalid data';
  }

  @override
  Future<String?> validateAsync(Map<String, Object?>? value) async {
    final errors = await validateMapAsync(value);
    return errors.isEmpty ? null : 'Invalid data';
  }
}
