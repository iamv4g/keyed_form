import '../error.dart';
import '../issue.dart';
import 'validator.dart';

/// Validator for Map fields, optionally validating key and value constraints.
class KSMap<K, V> extends KSValidator<Map<K, V>?> {
  const KSMap({
    this.keyValidator,
    this.valueValidator,
    this.isOptional = false,
    this.isNullable = false,
    this.defaultValue,
    this.error,
  });

  /// Optional validator applied to every key in the Map.
  final KSValidator<K>? keyValidator;

  /// Optional validator applied to every value in the Map.
  final KSValidator<V>? valueValidator;

  @override
  final KSError? error;

  @override
  String get expectedType => 'map';

  /// Accepts a map whose every key and value can be read as `K` and `V`
  /// (through [keyValidator] and [valueValidator] when set), such as a decoded
  /// JSON object, and returns a `Map<K, V>` of the converted entries.
  @override
  (Map<K, V>?,)? coerce(Object? input) {
    if (input == null) return (null,);
    if (input is Map<K, V>) return (input,);
    if (input is! Map) return null;
    final out = <K, V>{};
    for (final entry in input.entries) {
      final key = _coerceAs<K>(keyValidator, entry.key);
      final value = _coerceAs<V>(valueValidator, entry.value);
      if (key == null || value == null) return null;
      out[key.$1] = value.$1;
    }
    return (out,);
  }

  static (X,)? _coerceAs<X>(KSValidator<X>? validator, Object? input) {
    if (validator != null) return validator.coerce(input);
    return input is X ? (input,) : null;
  }

  @override
  final bool isOptional;

  @override
  final bool isNullable;

  @override
  final Map<K, V>? defaultValue;

  /// Allows the field to be omitted without failing.
  KSMap<K, V> optional() => KSMap<K, V>(
    keyValidator: keyValidator,
    valueValidator: valueValidator,
    isOptional: true,
    isNullable: isNullable,
    defaultValue: defaultValue,
    error: error,
  );

  /// Allows the field to be `null` without failing.
  KSMap<K, V> nullable() => KSMap<K, V>(
    keyValidator: keyValidator,
    valueValidator: valueValidator,
    isOptional: isOptional,
    isNullable: true,
    defaultValue: defaultValue,
    error: error,
  );

  /// Substitutes [value] when the input is `null` before validating.
  KSMap<K, V> defaultTo(Map<K, V> value) => KSMap<K, V>(
    keyValidator: keyValidator,
    valueValidator: valueValidator,
    isOptional: isOptional,
    isNullable: isNullable,
    defaultValue: value,
    error: error,
  );

  @override
  KSIssue? validateIssue(Map<K, V>? value) {
    final val = value ?? defaultValue;
    if (val == null) {
      if (isOptional || isNullable) return null;
      return KSInvalidTypeIssue(
        expected: 'map',
        input: null,
        message: 'Required',
      );
    }

    if (keyValidator != null || valueValidator != null) {
      for (final entry in val.entries) {
        if (keyValidator != null) {
          final issue = keyValidator!.validateIssue(entry.key);
          if (issue != null) {
            return issue;
          }
        }
        if (valueValidator != null) {
          final issue = valueValidator!.validateIssue(entry.value);
          if (issue != null) {
            return issue;
          }
        }
      }
    }
    return null;
  }

  @override
  String? validate(Map<K, V>? value) {
    final val = value ?? defaultValue;
    if (val == null) {
      if (isOptional || isNullable) return null;
      return resolveIssue(
        KSInvalidTypeIssue(expected: 'map', input: null, message: 'Required'),
        validatorError: error,
      );
    }

    if (keyValidator != null || valueValidator != null) {
      for (final entry in val.entries) {
        if (keyValidator != null) {
          final err = keyValidator!.validate(entry.key);
          if (err != null) return err;
        }
        if (valueValidator != null) {
          final err = valueValidator!.validate(entry.value);
          if (err != null) return err;
        }
      }
    }
    return null;
  }
}
