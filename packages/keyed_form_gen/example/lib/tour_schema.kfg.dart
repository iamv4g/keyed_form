// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, unused_element, sort_constructors_first, avoid_equals_and_hash_code_on_mutable_classes, specify_nonobvious_property_types

part of 'tour_schema.dart';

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

abstract interface class TourSchemaCopyWith<T> {
  T call({String? title, List<StopSchema>? stops});
}

class _TourSchemaCopyWithImpl implements TourSchemaCopyWith<TourSchema> {
  const _TourSchemaCopyWithImpl(this._value);
  final TourSchema _value;

  @override
  TourSchema call({String? title, List<StopSchema>? stops}) =>
      TourSchema(title: title ?? _value.title, stops: stops ?? _value.stops);
}

class TourSchema {
  const TourSchema({this.title = '', this.stops = const []});

  final String title;
  final List<StopSchema> stops;

  /// Creates a new [TourSchema] instance with auto-generated UUID if needed.
  factory TourSchema.create({String? title, List<StopSchema>? stops}) {
    return TourSchema(title: title ?? '', stops: stops ?? const []);
  }

  TourSchemaCopyWith<TourSchema> get copyWith => _TourSchemaCopyWithImpl(this);

  /// Converts this [TourSchema] to a Map representation.
  Map<String, Object?> toMap() => {
    'title': title,
    'stops': stops.map((e) => e.toMap()).toList(),
  };

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  Map<String, Object?> toJson() => {
    'title': title,
    'stops': stops.map((e) => e.toJson()).toList(),
  };

  /// Builds a [TourSchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory TourSchema.fromMap(Map<String, Object?> map) => TourSchema(
    title: map['title'] == null ? '' : map['title'] as String,
    stops: map['stops'] == null
        ? const []
        : [for (final e in map['stops'] as List) StopSchema.fromMap(_ksMap(e))],
  );

  List<Object?> get _validationValues => [
    title,
    stops.map((e) => e.toMap()).toList(),
  ];

  /// Validates this [TourSchema] against its schema. Pass [scope] (a `FieldKey`)
  /// to re-check only that subtree — see `KeyedFormController.scopeOf`.
  FieldErrors<String> validate([FieldKey? scope]) =>
      _tourSchema.validateValues(_validationValues, scope: scope);

  /// Asynchronously validates this [TourSchema] against its schema.
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      _tourSchema.validateValuesAsync(_validationValues, scope: scope);

  /// Static validator — assignable straight to `KeyedFormController.resolver`.
  static FieldErrors<String> validateData(
    TourSchema schema, [
    FieldKey? scope,
  ]) => schema.validate(scope);

  /// Static async validator for [TourSchema].
  static Future<FieldErrors<String>> validateDataAsync(
    TourSchema schema, [
    FieldKey? scope,
  ]) => schema.validateAsync(scope);

  /// Validates [input], such as a decoded JSON body, against the schema
  /// and builds a [TourSchema] when it passes. A wrongly typed field is a
  /// field error, never a thrown `TypeError`.
  static KSParseResult<TourSchema> parse(Object? input) =>
      _tourSchema.parse(input, TourSchema.fromMap);

  /// [parse] with async refinements.
  static Future<KSParseResult<TourSchema>> parseAsync(Object? input) =>
      _tourSchema.parseAsync(input, TourSchema.fromMap);

  /// The default `KeyedFormController.scopeOf` for [TourSchema] — a write inside a
  /// list row re-validates just that row, otherwise its top-level field.
  static FieldKey? scopeOf(FieldKey writtenKey) => rowScopeOf(writtenKey);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TourSchema &&
        title == other.title &&
        _listEquals(stops, other.stops);
  }

  @override
  int get hashCode => Object.hash(title, Object.hashAll(stops));
}

abstract final class TourFields {
  static StrictFieldRef<TourSchema, String> get title =>
      StrictFieldRef<TourSchema, String>.of(
        key: FieldKey.name('title'),
        get: (x) => x.title,
        set: (x, v) => x.copyWith(title: v),
      );

  static StrictFieldRef<TourSchema, List<StopSchema>> get stops =>
      StrictFieldRef<TourSchema, List<StopSchema>>.of(
        key: FieldKey.name('stops'),
        get: (x) => x.stops,
        set: (x, v) => x.copyWith(stops: v),
      );

  /// Field references for the `stops` row identified by `stopClientId`.
  /// Reads null / writes are a no-op if that row no longer exists.
  static StopFieldRefs stop({required String stopClientId}) =>
      StopFieldRefs(stops.at(stopClientId, (x) => x.clientId == stopClientId));
}

/// Field references for a [StopSchema] within [TourSchema].
final class StopFieldRefs extends DelegatingFieldRef<TourSchema, StopSchema> {
  StopFieldRefs(super.inner);

  /// `FieldRef` to `StopFields.city`.
  FieldRef<TourSchema, String> get city => inner.then(StopFields.city);

  /// `FieldRef` to `StopFields.nights`.
  FieldRef<TourSchema, int> get nights => inner.then(StopFields.nights);

  /// `FieldRef` to `StopFields.note`.
  FieldRef<TourSchema, String?> get note => inner.then(StopFields.note);
}

abstract interface class StopSchemaCopyWith<T> {
  T call({String? clientId, String? city, int? nights, String? note});
}

class _StopSchemaCopyWithImpl implements StopSchemaCopyWith<StopSchema> {
  const _StopSchemaCopyWithImpl(this._value);
  final StopSchema _value;

  @override
  StopSchema call({
    String? clientId,
    String? city,
    int? nights,
    Object? note = _unset,
  }) => StopSchema(
    clientId: clientId ?? _value.clientId,
    city: city ?? _value.city,
    nights: nights ?? _value.nights,
    note: identical(note, _unset) ? _value.note : note as String?,
  );
}

class StopSchema implements KeyedRow {
  const StopSchema({
    required this.clientId,
    this.city = '',
    this.nights = 1,
    this.note,
  });

  final String clientId;
  final String city;
  final int nights;
  final String? note;

  /// Creates a new [StopSchema] instance with auto-generated UUID if needed.
  factory StopSchema.create({
    String? clientId,
    String? city,
    int? nights,
    String? note,
  }) {
    return StopSchema(
      clientId: clientId ?? const Uuid().v4(),
      city: city ?? '',
      nights: nights ?? 1,
      note: note,
    );
  }

  StopSchemaCopyWith<StopSchema> get copyWith => _StopSchemaCopyWithImpl(this);

  /// Converts this [StopSchema] to a Map representation.
  Map<String, Object?> toMap() => {
    'clientId': clientId,
    'city': city,
    'nights': nights,
    'note': note,
  };

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  Map<String, Object?> toJson() => {
    'clientId': clientId,
    'city': city,
    'nights': nights,
    'note': note,
  };

  /// Builds a [StopSchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory StopSchema.fromMap(Map<String, Object?> map) => StopSchema(
    clientId: (map['clientId'] as String?) ?? const Uuid().v4(),
    city: map['city'] == null ? '' : map['city'] as String,
    nights: map['nights'] == null ? 1 : (map['nights'] as num).toInt(),
    note: map['note'] as String?,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StopSchema &&
        clientId == other.clientId &&
        city == other.city &&
        nights == other.nights &&
        note == other.note;
  }

  @override
  int get hashCode => Object.hash(clientId, city, nights, note);
}

abstract final class StopFields {
  static StrictFieldRef<StopSchema, String> get city =>
      StrictFieldRef<StopSchema, String>.of(
        key: FieldKey.name('city'),
        get: (x) => x.city,
        set: (x, v) => x.copyWith(city: v),
      );

  static StrictFieldRef<StopSchema, int> get nights =>
      StrictFieldRef<StopSchema, int>.of(
        key: FieldKey.name('nights'),
        get: (x) => x.nights,
        set: (x, v) => x.copyWith(nights: v),
      );

  static StrictFieldRef<StopSchema, String?> get note =>
      StrictFieldRef<StopSchema, String?>.of(
        key: FieldKey.name('note'),
        get: (x) => x.note,
        set: (x, v) => x.copyWith(note: v),
      );
}
