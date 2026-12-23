// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, unused_element, sort_constructors_first, avoid_equals_and_hash_code_on_mutable_classes, specify_nonobvious_property_types

part of 'login_schema.dart';

bool _listEquals<T>(List<T>? a, List<T>? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null) return false;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _mapEquals<K, V>(Map<K, V>? a, Map<K, V>? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null) return false;
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}

int _mapHash(Map<Object?, Object?>? map) {
  if (map == null) return 0;
  var hash = 0;
  for (final entry in map.entries) {
    hash ^= Object.hash(entry.key, entry.value);
  }
  return hash;
}

const _unset = Object();

Map<String, Object?> _ksMap(Object? value) => value is Map<String, Object?>
    ? value
    : Map<String, Object?>.from(value! as Map);

E _ksEnum<E extends Enum>(List<E> values, Object? value) =>
    value is E ? value : values.byName(value! as String);

abstract interface class LoginSchemaCopyWith<T> {
  T call({String? email, String? password});
}

class _LoginSchemaCopyWithImpl implements LoginSchemaCopyWith<LoginSchema> {
  const _LoginSchemaCopyWithImpl(this._value);
  final LoginSchema _value;

  @override
  LoginSchema call({String? email, String? password}) => LoginSchema(
    email: email ?? _value.email,
    password: password ?? _value.password,
  );
}

class LoginSchema {
  const LoginSchema({this.email = '', this.password = ''});

  final String email;
  final String password;

  /// Creates a new [LoginSchema] instance with auto-generated UUID if needed.
  factory LoginSchema.create({String? email, String? password}) {
    return LoginSchema(email: email ?? '', password: password ?? '');
  }

  LoginSchemaCopyWith<LoginSchema> get copyWith =>
      _LoginSchemaCopyWithImpl(this);

  /// Converts this [LoginSchema] to a Map representation.
  Map<String, Object?> toMap() => {'email': email, 'password': password};

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  Map<String, Object?> toJson() => {'email': email, 'password': password};

  /// Builds a [LoginSchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory LoginSchema.fromMap(Map<String, Object?> map) => LoginSchema(
    email: map['email'] == null ? '' : map['email'] as String,
    password: map['password'] == null ? '' : map['password'] as String,
  );

  List<Object?> get _validationValues => [email, password];

  /// Validates this [LoginSchema] against its schema. Pass [scope] (a `FieldKey`)
  /// to re-check only that subtree — see `KeyedFormController.scopeOf`.
  FieldErrors<String> validate([FieldKey? scope]) =>
      _loginSchema.validateValues(_validationValues, scope: scope);

  /// Asynchronously validates this [LoginSchema] against its schema.
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      _loginSchema.validateValuesAsync(_validationValues, scope: scope);

  /// Static validator — assignable straight to `KeyedFormController.resolver`.
  static FieldErrors<String> validateData(
    LoginSchema schema, [
    FieldKey? scope,
  ]) => schema.validate(scope);

  /// Static async validator for [LoginSchema].
  static Future<FieldErrors<String>> validateDataAsync(
    LoginSchema schema, [
    FieldKey? scope,
  ]) => schema.validateAsync(scope);

  /// Validates [input], such as a decoded JSON body, against the schema
  /// and builds a [LoginSchema] when it passes. A wrongly typed field is a
  /// field error, never a thrown `TypeError`.
  static KSParseResult<LoginSchema> parse(Object? input) =>
      _loginSchema.parse(input, LoginSchema.fromMap);

  /// [parse] with async refinements.
  static Future<KSParseResult<LoginSchema>> parseAsync(Object? input) =>
      _loginSchema.parseAsync(input, LoginSchema.fromMap);

  /// The default `KeyedFormController.scopeOf` for [LoginSchema] — a write inside a
  /// list row re-validates just that row, otherwise its top-level field.
  static FieldKey? scopeOf(FieldKey writtenKey) => rowScopeOf(writtenKey);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LoginSchema &&
        email == other.email &&
        password == other.password;
  }

  @override
  int get hashCode => Object.hash(email, password);
}

abstract final class LoginFields {
  static StrictFieldRef<LoginSchema, String> get email =>
      StrictFieldRef<LoginSchema, String>.of(
        key: FieldKey.name('email'),
        get: (x) => x.email,
        set: (x, v) => x.copyWith(email: v),
      );

  static StrictFieldRef<LoginSchema, String> get password =>
      StrictFieldRef<LoginSchema, String>.of(
        key: FieldKey.name('password'),
        get: (x) => x.password,
        set: (x, v) => x.copyWith(password: v),
      );
}
