import 'package:keyed_form_core/keyed_form_core.dart';

/// The outcome of parsing an input of unknown type, such as a decoded JSON
/// body, against a schema: either a typed value or the errors that stopped it.
///
/// A generated model's `parse` returns one:
///
/// ```dart
/// switch (SignupSchema.parse(jsonDecode(body))) {
///   case KSParseSuccess(:final value):
///     await users.create(value.email, value.password);
///   case KSParseFailure(:final errors):
///     return Response(422, body: jsonEncode(errors.toPathMap()));
/// }
/// ```
sealed class KSParseResult<T> {
  const KSParseResult();

  /// Whether the input passed the schema.
  bool get isSuccess;

  /// The parsed value, or `null` for a failure.
  T? get valueOrNull;

  /// The validation errors; empty for a success.
  FieldErrors<String> get errors;
}

/// A successful [KSParseResult], carrying the typed [value].
final class KSParseSuccess<T> extends KSParseResult<T> {
  const KSParseSuccess(this.value);

  /// The typed value built from the validated input.
  final T value;

  @override
  bool get isSuccess => true;

  @override
  T? get valueOrNull => value;

  @override
  FieldErrors<String> get errors => const FieldErrors.empty();

  @override
  String toString() => 'KSParseSuccess($value)';
}

/// A failed [KSParseResult], carrying the [errors] keyed by field.
final class KSParseFailure<T> extends KSParseResult<T> {
  const KSParseFailure(this.errors);

  @override
  final FieldErrors<String> errors;

  @override
  bool get isSuccess => false;

  @override
  T? get valueOrNull => null;

  @override
  String toString() => 'KSParseFailure(${errors.toPathMap()})';
}
