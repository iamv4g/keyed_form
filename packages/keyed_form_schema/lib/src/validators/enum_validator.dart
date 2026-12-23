import 'dart:async';

import '../error.dart';
import '../issue.dart';
import 'validator.dart';

/// A single built-in enum check: returns the [KSIssue] the value failed (with
/// an optional per-rule [KSError] override), or `null` when it passed.
typedef EnumIssueRule<E extends Enum> =
    (KSIssue issue, KSError? ruleError)? Function(E? value);

/// A user-supplied predicate attached with [KSEnum.refine]; see [KSEnum.refine]
/// for the field roles.
typedef EnumRefinement<E extends Enum> = ({
  FutureOr<bool> Function(E? value) test,
  KSError? error,
  bool Function(E? value)? when,
  bool abort,
  Map<String, Object?>? params,
});

/// Enum validator for Keyed Schema.
class KSEnum<E extends Enum> extends KSValidator<E?> {
  KSEnum(
    this.values, {
    List<EnumIssueRule<E>>? rules,
    List<EnumRefinement<E>>? refinements,
    this.isOptional = false,
    this.isNullable = false,
    this.defaultValue,
    this.error,
  }) : _rules = rules ?? [],
       refinements = refinements ?? [];

  /// The enum constants accepted as valid; anything else fails validation.
  final List<E> values;
  final List<EnumIssueRule<E>> _rules;
  final List<EnumRefinement<E>> refinements;

  @override
  final bool isOptional;

  @override
  final bool isNullable;

  @override
  final E? defaultValue;

  @override
  final KSError? error;

  @override
  String get expectedType => 'one of ${values.map((v) => v.name).join(', ')}';

  /// Accepts a constant of [values], or its `name` (the wire form of an enum
  /// in JSON).
  @override
  (E?,)? coerce(Object? input) {
    if (input == null) return (null,);
    if (input is E) return (input,);
    if (input is String) {
      for (final value in values) {
        if (value.name == input) return (value,);
      }
    }
    return null;
  }

  /// Returns a copy with the given fields replaced.
  KSEnum<E> copyWith({
    List<E>? values,
    List<EnumIssueRule<E>>? rules,
    List<EnumRefinement<E>>? refinements,
    bool? isOptional,
    bool? isNullable,
    E? defaultValue,
    KSError? error,
  }) {
    return KSEnum<E>(
      values ?? this.values,
      rules: rules ?? List.from(_rules),
      refinements: refinements ?? List.from(this.refinements),
      isOptional: isOptional ?? this.isOptional,
      isNullable: isNullable ?? this.isNullable,
      defaultValue: defaultValue ?? this.defaultValue,
      error: error ?? this.error,
    );
  }

  /// Allows the field to be omitted without failing.
  KSEnum<E> optional() => copyWith(isOptional: true);

  /// Allows the field to be `null` without failing.
  KSEnum<E> nullable() => copyWith(isNullable: true);

  /// Substitutes [value] when the input is `null` before validating.
  KSEnum<E> defaultTo(E value) => copyWith(defaultValue: value);

  /// Adds a custom check [test] (sync or async), failing with [error] when it
  /// returns `false`. [when] gates it, [abort] skips later refinements on
  /// failure, and [params] flows into the resulting [KSCustomIssue].
  KSEnum<E> refine(
    FutureOr<bool> Function(E? value) test, {
    KSError? error,
    bool Function(E? value)? when,
    bool abort = false,
    Map<String, Object?>? params,
  }) {
    final next = List<EnumRefinement<E>>.from(refinements)
      ..add((
        test: test,
        error: error,
        when: when,
        abort: abort,
        params: params,
      ));
    return copyWith(refinements: next);
  }

  @override
  KSIssue? validateIssue(E? value) {
    final val = value ?? defaultValue;
    if (val == null) {
      if (isOptional || isNullable) return null;
      return KSInvalidTypeIssue(
        expected: 'enum',
        input: null,
        message: 'Required',
      );
    }
    for (final rule in _rules) {
      final res = rule(val);
      if (res != null) return res.$1;
    }
    if (!values.contains(val)) {
      return KSInvalidValueIssue(
        values: values,
        input: val,
        message: 'Invalid selection',
      );
    }
    var isAborted = false;
    for (final ref in refinements) {
      if (isAborted) break;
      if (ref.when != null && !ref.when!(val)) continue;
      final testResult = ref.test(val);
      if (testResult is Future) {
        throw const KSAsyncValidationError();
      }
      if (!testResult) {
        if (ref.abort) isAborted = true;
        return KSCustomIssue(
          input: val,
          params: ref.params,
          message: 'Invalid',
        );
      }
    }
    return null;
  }

  @override
  String? validate(E? value) {
    final val = value ?? defaultValue;
    if (val == null) {
      if (isOptional || isNullable) return null;
      return resolveIssue(
        KSInvalidTypeIssue(expected: 'enum', input: null, message: 'Required'),
        validatorError: error,
      );
    }
    for (final rule in _rules) {
      final res = rule(val);
      if (res != null) {
        return resolveIssue(res.$1, ruleError: res.$2, validatorError: error);
      }
    }
    if (!values.contains(val)) {
      return resolveIssue(
        KSInvalidValueIssue(
          values: values,
          input: val,
          message: 'Invalid selection',
        ),
        validatorError: error,
      );
    }
    var isAborted = false;
    for (final ref in refinements) {
      if (isAborted) break;
      if (ref.when != null && !ref.when!(val)) continue;
      final testResult = ref.test(val);
      if (testResult is Future) {
        throw const KSAsyncValidationError();
      }
      if (!testResult) {
        const defaultMsg = 'Invalid';
        final issue = KSCustomIssue(
          input: val,
          params: ref.params,
          message: defaultMsg,
        );
        final err =
            resolveIssue(issue, ruleError: ref.error, validatorError: error) ??
            defaultMsg;
        if (ref.abort) isAborted = true;
        return err;
      }
    }
    return null;
  }

  @override
  Future<KSIssue?> validateIssueAsync(E? value) async {
    final syncIssue = validateIssue(value);
    if (syncIssue != null) return syncIssue;

    final val = value ?? defaultValue;
    if (val == null) {
      if (isOptional || isNullable) return null;
      return null;
    }

    var isAborted = false;
    for (final ref in refinements) {
      if (isAborted) break;
      if (ref.when != null && !ref.when!(val)) continue;
      final isValid = await ref.test(val);
      if (!isValid) {
        if (ref.abort) isAborted = true;
        return KSCustomIssue(
          input: val,
          params: ref.params,
          message: 'Invalid',
        );
      }
    }
    return null;
  }

  @override
  Future<String?> validateAsync(E? value) async {
    final syncError = validate(value);
    if (syncError != null) return syncError;

    final val = value ?? defaultValue;
    if (val == null) {
      if (isOptional || isNullable) return null;
      return null;
    }

    var isAborted = false;
    for (final ref in refinements) {
      if (isAborted) break;
      if (ref.when != null && !ref.when!(val)) continue;
      final isValid = await ref.test(val);
      if (!isValid) {
        const defaultMsg = 'Invalid';
        final issue = KSCustomIssue(
          input: val,
          params: ref.params,
          message: defaultMsg,
        );
        final err =
            resolveIssue(issue, ruleError: ref.error, validatorError: error) ??
            defaultMsg;
        if (ref.abort) isAborted = true;
        return err;
      }
    }
    return null;
  }
}
