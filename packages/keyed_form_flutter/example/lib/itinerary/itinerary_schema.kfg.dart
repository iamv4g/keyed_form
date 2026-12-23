// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, unused_element, sort_constructors_first, avoid_equals_and_hash_code_on_mutable_classes, specify_nonobvious_property_types

part of 'itinerary_schema.dart';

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

abstract interface class ItinerarySchemaCopyWith<T> {
  T call({List<DaySchema>? days});
}

class _ItinerarySchemaCopyWithImpl
    implements ItinerarySchemaCopyWith<ItinerarySchema> {
  const _ItinerarySchemaCopyWithImpl(this._value);
  final ItinerarySchema _value;

  @override
  ItinerarySchema call({List<DaySchema>? days}) =>
      ItinerarySchema(days: days ?? _value.days);
}

class ItinerarySchema {
  const ItinerarySchema({this.days = const []});

  final List<DaySchema> days;

  /// Creates a new [ItinerarySchema] instance with auto-generated UUID if needed.
  factory ItinerarySchema.create({List<DaySchema>? days}) {
    return ItinerarySchema(days: days ?? const []);
  }

  ItinerarySchemaCopyWith<ItinerarySchema> get copyWith =>
      _ItinerarySchemaCopyWithImpl(this);

  /// Converts this [ItinerarySchema] to a Map representation.
  Map<String, Object?> toMap() => {'days': days.map((e) => e.toMap()).toList()};

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  Map<String, Object?> toJson() => {
    'days': days.map((e) => e.toJson()).toList(),
  };

  /// Builds a [ItinerarySchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory ItinerarySchema.fromMap(Map<String, Object?> map) => ItinerarySchema(
    days: map['days'] == null
        ? const []
        : [for (final e in map['days'] as List) DaySchema.fromMap(_ksMap(e))],
  );

  List<Object?> get _validationValues => [days.map((e) => e.toMap()).toList()];

  /// Validates this [ItinerarySchema] against its schema. Pass [scope] (a `FieldKey`)
  /// to re-check only that subtree — see `KeyedFormController.scopeOf`.
  FieldErrors<String> validate([FieldKey? scope]) =>
      _itinerarySchema.validateValues(_validationValues, scope: scope);

  /// Asynchronously validates this [ItinerarySchema] against its schema.
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      _itinerarySchema.validateValuesAsync(_validationValues, scope: scope);

  /// Static validator — assignable straight to `KeyedFormController.resolver`.
  static FieldErrors<String> validateData(
    ItinerarySchema schema, [
    FieldKey? scope,
  ]) => schema.validate(scope);

  /// Static async validator for [ItinerarySchema].
  static Future<FieldErrors<String>> validateDataAsync(
    ItinerarySchema schema, [
    FieldKey? scope,
  ]) => schema.validateAsync(scope);

  /// Validates [input], such as a decoded JSON body, against the schema
  /// and builds a [ItinerarySchema] when it passes. A wrongly typed field is a
  /// field error, never a thrown `TypeError`.
  static KSParseResult<ItinerarySchema> parse(Object? input) =>
      _itinerarySchema.parse(input, ItinerarySchema.fromMap);

  /// [parse] with async refinements.
  static Future<KSParseResult<ItinerarySchema>> parseAsync(Object? input) =>
      _itinerarySchema.parseAsync(input, ItinerarySchema.fromMap);

  /// The default `KeyedFormController.scopeOf` for [ItinerarySchema] — a write inside a
  /// list row re-validates just that row, otherwise its top-level field.
  static FieldKey? scopeOf(FieldKey writtenKey) => rowScopeOf(writtenKey);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ItinerarySchema && _listEquals(days, other.days);
  }

  @override
  int get hashCode => Object.hashAll(days);
}

abstract final class ItineraryFields {
  static StrictFieldRef<ItinerarySchema, List<DaySchema>> get days =>
      StrictFieldRef<ItinerarySchema, List<DaySchema>>.of(
        key: FieldKey.name('days'),
        get: (x) => x.days,
        set: (x, v) => x.copyWith(days: v),
      );

  /// Field references for the `days` row identified by `dayClientId`.
  /// Reads null / writes are a no-op if that row no longer exists.
  static DayFieldRefs day({required String dayClientId}) =>
      DayFieldRefs(days.at(dayClientId, (x) => x.clientId == dayClientId));

  /// The `activities` list on the `day` row identified by `dayClientId`.
  static FieldRef<ItinerarySchema, List<ActivitySchema>> dayActivities({
    required String dayClientId,
  }) => day(dayClientId: dayClientId).asFieldRef.then(DayFields.activities);

  /// Field references for the `activities` row identified by `activityClientId`.
  /// Reads null / writes are a no-op if that row no longer exists.
  static ActivityFieldRefs activity({
    required String dayClientId,
    required String activityClientId,
  }) => ActivityFieldRefs(
    dayActivities(
      dayClientId: dayClientId,
    ).at(activityClientId, (x) => x.clientId == activityClientId),
  );
}

/// Field references for a [DaySchema] within [ItinerarySchema].
final class DayFieldRefs
    extends DelegatingFieldRef<ItinerarySchema, DaySchema> {
  DayFieldRefs(super.inner);

  /// `FieldRef` to `DayFields.label`.
  FieldRef<ItinerarySchema, String> get label => inner.then(DayFields.label);
}

/// Field references for a [ActivitySchema] within [ItinerarySchema].
final class ActivityFieldRefs
    extends DelegatingFieldRef<ItinerarySchema, ActivitySchema> {
  ActivityFieldRefs(super.inner);

  /// Narrows to the `sightseeing` variant ([SightseeingActivitySchema]) — null / no-op when this ActivitySchema is a different variant.
  SightseeingActivityFieldRefs get asSightseeing =>
      SightseeingActivityFieldRefs(inner.narrow(_ActivityVariants.sightseeing));

  /// Narrows to the `meal` variant ([MealActivitySchema]) — null / no-op when this ActivitySchema is a different variant.
  MealActivityFieldRefs get asMeal =>
      MealActivityFieldRefs(inner.narrow(_ActivityVariants.meal));
}

/// Field references for a [SightseeingActivitySchema] within [ItinerarySchema].
final class SightseeingActivityFieldRefs
    extends DelegatingFieldRef<ItinerarySchema, SightseeingActivitySchema> {
  SightseeingActivityFieldRefs(super.inner);

  /// `FieldRef` to `SightseeingActivityFields.place`.
  FieldRef<ItinerarySchema, String> get place =>
      inner.then(SightseeingActivityFields.place);
}

/// Field references for a [MealActivitySchema] within [ItinerarySchema].
final class MealActivityFieldRefs
    extends DelegatingFieldRef<ItinerarySchema, MealActivitySchema> {
  MealActivityFieldRefs(super.inner);

  /// `FieldRef` to `MealActivityFields.restaurant`.
  FieldRef<ItinerarySchema, String> get restaurant =>
      inner.then(MealActivityFields.restaurant);
}

abstract interface class DaySchemaCopyWith<T> {
  T call({String? clientId, String? label, List<ActivitySchema>? activities});
}

class _DaySchemaCopyWithImpl implements DaySchemaCopyWith<DaySchema> {
  const _DaySchemaCopyWithImpl(this._value);
  final DaySchema _value;

  @override
  DaySchema call({
    String? clientId,
    String? label,
    List<ActivitySchema>? activities,
  }) => DaySchema(
    clientId: clientId ?? _value.clientId,
    label: label ?? _value.label,
    activities: activities ?? _value.activities,
  );
}

class DaySchema implements KeyedRow {
  const DaySchema({
    required this.clientId,
    this.label = '',
    this.activities = const [],
  });

  final String clientId;
  final String label;
  final List<ActivitySchema> activities;

  /// Creates a new [DaySchema] instance with auto-generated UUID if needed.
  factory DaySchema.create({
    String? clientId,
    String? label,
    List<ActivitySchema>? activities,
  }) {
    return DaySchema(
      clientId: clientId ?? const Uuid().v4(),
      label: label ?? '',
      activities: activities ?? const [],
    );
  }

  DaySchemaCopyWith<DaySchema> get copyWith => _DaySchemaCopyWithImpl(this);

  /// Converts this [DaySchema] to a Map representation.
  Map<String, Object?> toMap() => {
    'clientId': clientId,
    'label': label,
    'activities': activities.map((e) => e.toMap()).toList(),
  };

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  Map<String, Object?> toJson() => {
    'clientId': clientId,
    'label': label,
    'activities': activities.map((e) => e.toJson()).toList(),
  };

  /// Builds a [DaySchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory DaySchema.fromMap(Map<String, Object?> map) => DaySchema(
    clientId: (map['clientId'] as String?) ?? const Uuid().v4(),
    label: map['label'] == null ? '' : map['label'] as String,
    activities: map['activities'] == null
        ? const []
        : [
            for (final e in map['activities'] as List)
              ActivitySchema.fromMap(_ksMap(e)),
          ],
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DaySchema &&
        clientId == other.clientId &&
        label == other.label &&
        _listEquals(activities, other.activities);
  }

  @override
  int get hashCode => Object.hash(clientId, label, Object.hashAll(activities));
}

abstract final class DayFields {
  static StrictFieldRef<DaySchema, String> get label =>
      StrictFieldRef<DaySchema, String>.of(
        key: FieldKey.name('label'),
        get: (x) => x.label,
        set: (x, v) => x.copyWith(label: v),
      );

  static StrictFieldRef<DaySchema, List<ActivitySchema>> get activities =>
      StrictFieldRef<DaySchema, List<ActivitySchema>>.of(
        key: FieldKey.name('activities'),
        get: (x) => x.activities,
        set: (x, v) => x.copyWith(activities: v),
      );
}

abstract interface class ActivitySchemaCopyWith<T> {
  T call({String? clientId});
}

class _ActivitySchemaCopyWithImpl
    implements ActivitySchemaCopyWith<ActivitySchema> {
  const _ActivitySchemaCopyWithImpl(this._value);
  final ActivitySchema _value;

  @override
  ActivitySchema call({String? clientId}) => switch (_value) {
    SightseeingActivitySchema x => x.copyWith(clientId: clientId ?? x.clientId),
    MealActivitySchema x => x.copyWith(clientId: clientId ?? x.clientId),
  };
}

sealed class ActivitySchema implements KeyedRow {
  const ActivitySchema({required this.clientId});

  final String clientId;

  String get kind;

  ActivitySchemaCopyWith<ActivitySchema> get copyWith =>
      _ActivitySchemaCopyWithImpl(this);

  Map<String, Object?> toMap() => switch (this) {
    SightseeingActivitySchema x => x.toMap(),
    MealActivitySchema x => x.toMap(),
  };

  /// [toMap] in JSON-safe form: enums are written by `name`.
  Map<String, Object?> toJson() => switch (this) {
    SightseeingActivitySchema x => x.toJson(),
    MealActivitySchema x => x.toJson(),
  };

  /// Builds the [ActivitySchema] variant that `map['kind']` names. The map must
  /// already satisfy the schema: use `parse` for untrusted input.
  factory ActivitySchema.fromMap(Map<String, Object?> map) =>
      switch (map['kind']?.toString()) {
        'sightseeing' => SightseeingActivitySchema.fromMap(map),
        'meal' => MealActivitySchema.fromMap(map),
        final other => throw ArgumentError.value(
          other,
          'kind',
          'No ActivitySchema variant',
        ),
      };

  FieldErrors<String> validate([FieldKey? scope]) => switch (this) {
    SightseeingActivitySchema x => x.validate(scope),
    MealActivitySchema x => x.validate(scope),
  };

  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      switch (this) {
        SightseeingActivitySchema x => x.validateAsync(scope),
        MealActivitySchema x => x.validateAsync(scope),
      };
}

abstract final class _ActivityVariants {
  static final sightseeing =
      VariantFieldRef<ActivitySchema, SightseeingActivitySchema>.type();
  static final meal =
      VariantFieldRef<ActivitySchema, MealActivitySchema>.type();
}

abstract final class ActivityFields {}

abstract interface class SightseeingActivitySchemaCopyWith<T>
    implements ActivitySchemaCopyWith<T> {
  T call({String? clientId, String? place});
}

class _SightseeingActivitySchemaCopyWithImpl
    implements SightseeingActivitySchemaCopyWith<SightseeingActivitySchema> {
  const _SightseeingActivitySchemaCopyWithImpl(this._value);
  final SightseeingActivitySchema _value;

  @override
  SightseeingActivitySchema call({String? clientId, String? place}) =>
      SightseeingActivitySchema(
        clientId: clientId ?? _value.clientId,
        place: place ?? _value.place,
      );
}

class SightseeingActivitySchema extends ActivitySchema {
  const SightseeingActivitySchema({required super.clientId, this.place = ''});

  final String place;

  @override
  String get kind => 'sightseeing';

  /// Creates a new [SightseeingActivitySchema] instance with auto-generated UUID if needed.
  factory SightseeingActivitySchema.create({String? clientId, String? place}) {
    return SightseeingActivitySchema(
      clientId: clientId ?? const Uuid().v4(),
      place: place ?? '',
    );
  }

  @override
  SightseeingActivitySchemaCopyWith<SightseeingActivitySchema> get copyWith =>
      _SightseeingActivitySchemaCopyWithImpl(this);

  @override
  Map<String, Object?> toMap() => {
    'kind': kind,
    'clientId': clientId,
    'place': place,
  };

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'clientId': clientId,
    'place': place,
  };

  /// Builds a [SightseeingActivitySchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory SightseeingActivitySchema.fromMap(Map<String, Object?> map) =>
      SightseeingActivitySchema(
        clientId: (map['clientId'] as String?) ?? const Uuid().v4(),
        place: map['place'] == null ? '' : map['place'] as String,
      );

  List<Object?> get _validationValues => [place];

  @override
  FieldErrors<String> validate([FieldKey? scope]) =>
      _itinerarySchema.validateValues(_validationValues, scope: scope);

  @override
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      _itinerarySchema.validateValuesAsync(_validationValues, scope: scope);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SightseeingActivitySchema &&
        clientId == other.clientId &&
        place == other.place;
  }

  @override
  int get hashCode => Object.hash(clientId, place);
}

abstract final class SightseeingActivityFields {
  static StrictFieldRef<SightseeingActivitySchema, String> get place =>
      StrictFieldRef<SightseeingActivitySchema, String>.of(
        key: FieldKey.name('place'),
        get: (x) => x.place,
        set: (x, v) => x.copyWith(place: v),
      );
}

abstract interface class MealActivitySchemaCopyWith<T>
    implements ActivitySchemaCopyWith<T> {
  T call({String? clientId, String? restaurant});
}

class _MealActivitySchemaCopyWithImpl
    implements MealActivitySchemaCopyWith<MealActivitySchema> {
  const _MealActivitySchemaCopyWithImpl(this._value);
  final MealActivitySchema _value;

  @override
  MealActivitySchema call({String? clientId, String? restaurant}) =>
      MealActivitySchema(
        clientId: clientId ?? _value.clientId,
        restaurant: restaurant ?? _value.restaurant,
      );
}

class MealActivitySchema extends ActivitySchema {
  const MealActivitySchema({required super.clientId, this.restaurant = ''});

  final String restaurant;

  @override
  String get kind => 'meal';

  /// Creates a new [MealActivitySchema] instance with auto-generated UUID if needed.
  factory MealActivitySchema.create({String? clientId, String? restaurant}) {
    return MealActivitySchema(
      clientId: clientId ?? const Uuid().v4(),
      restaurant: restaurant ?? '',
    );
  }

  @override
  MealActivitySchemaCopyWith<MealActivitySchema> get copyWith =>
      _MealActivitySchemaCopyWithImpl(this);

  @override
  Map<String, Object?> toMap() => {
    'kind': kind,
    'clientId': clientId,
    'restaurant': restaurant,
  };

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  @override
  Map<String, Object?> toJson() => {
    'kind': kind,
    'clientId': clientId,
    'restaurant': restaurant,
  };

  /// Builds a [MealActivitySchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory MealActivitySchema.fromMap(Map<String, Object?> map) =>
      MealActivitySchema(
        clientId: (map['clientId'] as String?) ?? const Uuid().v4(),
        restaurant: map['restaurant'] == null
            ? ''
            : map['restaurant'] as String,
      );

  List<Object?> get _validationValues => [restaurant];

  @override
  FieldErrors<String> validate([FieldKey? scope]) =>
      _itinerarySchema.validateValues(_validationValues, scope: scope);

  @override
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      _itinerarySchema.validateValuesAsync(_validationValues, scope: scope);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MealActivitySchema &&
        clientId == other.clientId &&
        restaurant == other.restaurant;
  }

  @override
  int get hashCode => Object.hash(clientId, restaurant);
}

abstract final class MealActivityFields {
  static StrictFieldRef<MealActivitySchema, String> get restaurant =>
      StrictFieldRef<MealActivitySchema, String>.of(
        key: FieldKey.name('restaurant'),
        get: (x) => x.restaurant,
        set: (x, v) => x.copyWith(restaurant: v),
      );
}
