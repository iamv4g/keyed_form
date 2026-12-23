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
  T call({
    String? title,
    List<HotelSchema>? hotels,
    List<int>? confirmedDays,
    Map<String, int>? dayNotes,
    String? ownerNote,
  });
}

class _TourSchemaCopyWithImpl implements TourSchemaCopyWith<TourSchema> {
  const _TourSchemaCopyWithImpl(this._value);
  final TourSchema _value;

  @override
  TourSchema call({
    String? title,
    List<HotelSchema>? hotels,
    List<int>? confirmedDays,
    Map<String, int>? dayNotes,
    Object? ownerNote = _unset,
  }) => TourSchema(
    title: title ?? _value.title,
    hotels: hotels ?? _value.hotels,
    confirmedDays: confirmedDays ?? _value.confirmedDays,
    dayNotes: dayNotes ?? _value.dayNotes,
    ownerNote: identical(ownerNote, _unset)
        ? _value.ownerNote
        : ownerNote as String?,
  );
}

class TourSchema {
  const TourSchema({
    this.title = '',
    this.hotels = const [],
    this.confirmedDays = const [],
    this.dayNotes = const {},
    this.ownerNote,
  });

  final String title;
  final List<HotelSchema> hotels;
  final List<int> confirmedDays;
  final Map<String, int> dayNotes;
  final String? ownerNote;

  /// Creates a new [TourSchema] instance with auto-generated UUID if needed.
  factory TourSchema.create({
    String? title,
    List<HotelSchema>? hotels,
    List<int>? confirmedDays,
    Map<String, int>? dayNotes,
    String? ownerNote,
  }) {
    return TourSchema(
      title: title ?? '',
      hotels: hotels ?? const [],
      confirmedDays: confirmedDays ?? const [],
      dayNotes: dayNotes ?? const {},
      ownerNote: ownerNote,
    );
  }

  TourSchemaCopyWith<TourSchema> get copyWith => _TourSchemaCopyWithImpl(this);

  /// Converts this [TourSchema] to a Map representation.
  Map<String, Object?> toMap() => {
    'title': title,
    'hotels': hotels.map((e) => e.toMap()).toList(),
    'confirmedDays': confirmedDays,
    'dayNotes': dayNotes,
    'ownerNote': ownerNote,
  };

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  Map<String, Object?> toJson() => {
    'title': title,
    'hotels': hotels.map((e) => e.toJson()).toList(),
    'confirmedDays': confirmedDays,
    'dayNotes': dayNotes,
    'ownerNote': ownerNote,
  };

  /// Builds a [TourSchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory TourSchema.fromMap(Map<String, Object?> map) => TourSchema(
    title: map['title'] == null ? '' : map['title'] as String,
    hotels: map['hotels'] == null
        ? const []
        : [
            for (final e in map['hotels'] as List)
              HotelSchema.fromMap(_ksMap(e)),
          ],
    confirmedDays: map['confirmedDays'] == null
        ? const []
        : [for (final e in map['confirmedDays'] as List) (e as num).toInt()],
    dayNotes: map['dayNotes'] == null
        ? const {}
        : Map<String, int>.from(map['dayNotes'] as Map),
    ownerNote: map['ownerNote'] as String?,
  );

  List<Object?> get _validationValues => [
    title,
    hotels.map((e) => e.toMap()).toList(),
    confirmedDays,
    dayNotes,
    ownerNote,
  ];

  /// Validates this [TourSchema] against its schema. Pass [scope] (a `FieldKey`)
  /// to re-check only that subtree — see `KeyedFormController.scopeOf`.
  FieldErrors<String> validate([FieldKey? scope]) =>
      tourSchema.validateValues(_validationValues, scope: scope);

  /// Asynchronously validates this [TourSchema] against its schema.
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      tourSchema.validateValuesAsync(_validationValues, scope: scope);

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
      tourSchema.parse(input, TourSchema.fromMap);

  /// [parse] with async refinements.
  static Future<KSParseResult<TourSchema>> parseAsync(Object? input) =>
      tourSchema.parseAsync(input, TourSchema.fromMap);

  /// The default `KeyedFormController.scopeOf` for [TourSchema] — a write inside a
  /// list row re-validates just that row, otherwise its top-level field.
  static FieldKey? scopeOf(FieldKey writtenKey) => rowScopeOf(writtenKey);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TourSchema &&
        title == other.title &&
        _listEquals(hotels, other.hotels) &&
        _listEquals(confirmedDays, other.confirmedDays) &&
        _mapEquals(dayNotes, other.dayNotes) &&
        ownerNote == other.ownerNote;
  }

  @override
  int get hashCode => Object.hash(
    title,
    Object.hashAll(hotels),
    Object.hashAll(confirmedDays),
    _mapHash(dayNotes),
    ownerNote,
  );
}

abstract final class TourFields {
  static StrictFieldRef<TourSchema, String> get title =>
      StrictFieldRef<TourSchema, String>.of(
        key: FieldKey.name('title'),
        get: (x) => x.title,
        set: (x, v) => x.copyWith(title: v),
      );

  static StrictFieldRef<TourSchema, List<HotelSchema>> get hotels =>
      StrictFieldRef<TourSchema, List<HotelSchema>>.of(
        key: FieldKey.name('hotels'),
        get: (x) => x.hotels,
        set: (x, v) => x.copyWith(hotels: v),
      );

  static StrictFieldRef<TourSchema, List<int>> get confirmedDays =>
      StrictFieldRef<TourSchema, List<int>>.of(
        key: FieldKey.name('confirmedDays'),
        get: (x) => x.confirmedDays,
        set: (x, v) => x.copyWith(confirmedDays: v),
      );

  static StrictFieldRef<TourSchema, Map<String, int>> get dayNotes =>
      StrictFieldRef<TourSchema, Map<String, int>>.of(
        key: FieldKey.name('dayNotes'),
        get: (x) => x.dayNotes,
        set: (x, v) => x.copyWith(dayNotes: v),
      );

  static StrictFieldRef<TourSchema, String?> get ownerNote =>
      StrictFieldRef<TourSchema, String?>.of(
        key: FieldKey.name('ownerNote'),
        get: (x) => x.ownerNote,
        set: (x, v) => x.copyWith(ownerNote: v),
      );

  /// Field references for the `hotels` row identified by `hotelClientId`.
  /// Reads null / writes are a no-op if that row no longer exists.
  static HotelFieldRefs hotel({required String hotelClientId}) =>
      HotelFieldRefs(
        hotels.at(hotelClientId, (x) => x.clientId == hotelClientId),
      );
}

/// Field references for a [HotelSchema] within [TourSchema].
final class HotelFieldRefs extends DelegatingFieldRef<TourSchema, HotelSchema> {
  HotelFieldRefs(super.inner);

  /// `FieldRef` to `HotelFields.hotelName`.
  FieldRef<TourSchema, String> get hotelName =>
      inner.then(HotelFields.hotelName);

  /// `FieldRef` to `HotelFields.hotelPrice`.
  FieldRef<TourSchema, String?> get hotelPrice =>
      inner.then(HotelFields.hotelPrice);

  /// `FieldRef` to `HotelFields.prefectureId`.
  FieldRef<TourSchema, int?> get prefectureId =>
      inner.then(HotelFields.prefectureId);
}

abstract interface class HotelSchemaCopyWith<T> {
  T call({
    String? clientId,
    String? hotelName,
    String? hotelPrice,
    int? prefectureId,
  });
}

class _HotelSchemaCopyWithImpl implements HotelSchemaCopyWith<HotelSchema> {
  const _HotelSchemaCopyWithImpl(this._value);
  final HotelSchema _value;

  @override
  HotelSchema call({
    String? clientId,
    String? hotelName,
    Object? hotelPrice = _unset,
    Object? prefectureId = _unset,
  }) => HotelSchema(
    clientId: clientId ?? _value.clientId,
    hotelName: hotelName ?? _value.hotelName,
    hotelPrice: identical(hotelPrice, _unset)
        ? _value.hotelPrice
        : hotelPrice as String?,
    prefectureId: identical(prefectureId, _unset)
        ? _value.prefectureId
        : prefectureId as int?,
  );
}

class HotelSchema implements KeyedRow {
  const HotelSchema({
    required this.clientId,
    this.hotelName = '',
    this.hotelPrice,
    this.prefectureId,
  });

  final String clientId;
  final String hotelName;
  final String? hotelPrice;
  final int? prefectureId;

  /// Creates a new [HotelSchema] instance with auto-generated UUID if needed.
  factory HotelSchema.create({
    String? clientId,
    String? hotelName,
    String? hotelPrice,
    int? prefectureId,
  }) {
    return HotelSchema(
      clientId: clientId ?? const Uuid().v4(),
      hotelName: hotelName ?? '',
      hotelPrice: hotelPrice,
      prefectureId: prefectureId,
    );
  }

  HotelSchemaCopyWith<HotelSchema> get copyWith =>
      _HotelSchemaCopyWithImpl(this);

  /// Converts this [HotelSchema] to a Map representation.
  Map<String, Object?> toMap() => {
    'clientId': clientId,
    'hotelName': hotelName,
    'hotelPrice': hotelPrice,
    'prefectureId': prefectureId,
  };

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  Map<String, Object?> toJson() => {
    'clientId': clientId,
    'hotelName': hotelName,
    'hotelPrice': hotelPrice,
    'prefectureId': prefectureId,
  };

  /// Builds a [HotelSchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory HotelSchema.fromMap(Map<String, Object?> map) => HotelSchema(
    clientId: (map['clientId'] as String?) ?? const Uuid().v4(),
    hotelName: map['hotelName'] == null ? '' : map['hotelName'] as String,
    hotelPrice: map['hotelPrice'] as String?,
    prefectureId: map['prefectureId'] == null
        ? null
        : (map['prefectureId'] as num).toInt(),
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HotelSchema &&
        clientId == other.clientId &&
        hotelName == other.hotelName &&
        hotelPrice == other.hotelPrice &&
        prefectureId == other.prefectureId;
  }

  @override
  int get hashCode =>
      Object.hash(clientId, hotelName, hotelPrice, prefectureId);
}

abstract final class HotelFields {
  static StrictFieldRef<HotelSchema, String> get hotelName =>
      StrictFieldRef<HotelSchema, String>.of(
        key: FieldKey.name('hotelName'),
        get: (x) => x.hotelName,
        set: (x, v) => x.copyWith(hotelName: v),
      );

  static StrictFieldRef<HotelSchema, String?> get hotelPrice =>
      StrictFieldRef<HotelSchema, String?>.of(
        key: FieldKey.name('hotelPrice'),
        get: (x) => x.hotelPrice,
        set: (x, v) => x.copyWith(hotelPrice: v),
      );

  static StrictFieldRef<HotelSchema, int?> get prefectureId =>
      StrictFieldRef<HotelSchema, int?>.of(
        key: FieldKey.name('prefectureId'),
        get: (x) => x.prefectureId,
        set: (x, v) => x.copyWith(prefectureId: v),
      );
}
