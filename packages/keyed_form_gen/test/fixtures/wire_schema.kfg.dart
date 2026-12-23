// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint, unused_element, sort_constructors_first, avoid_equals_and_hash_code_on_mutable_classes, specify_nonobvious_property_types

part of 'wire_schema.dart';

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

abstract interface class SignupSchemaCopyWith<T> {
  T call({
    String? email,
    int? age,
    double? rating,
    Plan? plan,
    Plan? backupPlan,
    List<Tag>? tags,
    List<double>? scores,
    Map<String, int>? limits,
    AddressSchema? address,
    List<StopSchema>? stops,
    List<ActivitySchema>? activities,
    PaymentSchema? payment,
    RefundSchema? refund,
  });
}

class _SignupSchemaCopyWithImpl implements SignupSchemaCopyWith<SignupSchema> {
  const _SignupSchemaCopyWithImpl(this._value);
  final SignupSchema _value;

  @override
  SignupSchema call({
    String? email,
    Object? age = _unset,
    double? rating,
    Plan? plan,
    Object? backupPlan = _unset,
    List<Tag>? tags,
    List<double>? scores,
    Map<String, int>? limits,
    AddressSchema? address,
    List<StopSchema>? stops,
    List<ActivitySchema>? activities,
    PaymentSchema? payment,
    Object? refund = _unset,
  }) => SignupSchema(
    email: email ?? _value.email,
    age: identical(age, _unset) ? _value.age : age as int?,
    rating: rating ?? _value.rating,
    plan: plan ?? _value.plan,
    backupPlan: identical(backupPlan, _unset)
        ? _value.backupPlan
        : backupPlan as Plan?,
    tags: tags ?? _value.tags,
    scores: scores ?? _value.scores,
    limits: limits ?? _value.limits,
    address: address ?? _value.address,
    stops: stops ?? _value.stops,
    activities: activities ?? _value.activities,
    payment: payment ?? _value.payment,
    refund: identical(refund, _unset) ? _value.refund : refund as RefundSchema?,
  );
}

class SignupSchema {
  const SignupSchema({
    this.email = '',
    this.age,
    this.rating = 0.0,
    this.plan = Plan.free,
    this.backupPlan,
    this.tags = const [],
    this.scores = const [],
    this.limits = const {},
    this.address = const AddressSchema(),
    this.stops = const [],
    this.activities = const [],
    this.payment = const CardPaymentSchema(),
    this.refund,
  });

  final String email;
  final int? age;
  final double rating;
  final Plan plan;
  final Plan? backupPlan;
  final List<Tag> tags;
  final List<double> scores;
  final Map<String, int> limits;
  final AddressSchema address;
  final List<StopSchema> stops;
  final List<ActivitySchema> activities;
  final PaymentSchema payment;
  final RefundSchema? refund;

  /// Creates a new [SignupSchema] instance with auto-generated UUID if needed.
  factory SignupSchema.create({
    String? email,
    int? age,
    double? rating,
    Plan? plan,
    Plan? backupPlan,
    List<Tag>? tags,
    List<double>? scores,
    Map<String, int>? limits,
    AddressSchema? address,
    List<StopSchema>? stops,
    List<ActivitySchema>? activities,
    PaymentSchema? payment,
    RefundSchema? refund,
  }) {
    return SignupSchema(
      email: email ?? '',
      age: age,
      rating: rating ?? 0.0,
      plan: plan ?? Plan.free,
      backupPlan: backupPlan,
      tags: tags ?? const [],
      scores: scores ?? const [],
      limits: limits ?? const {},
      address: address ?? const AddressSchema(),
      stops: stops ?? const [],
      activities: activities ?? const [],
      payment: payment ?? const CardPaymentSchema(),
      refund: refund,
    );
  }

  SignupSchemaCopyWith<SignupSchema> get copyWith =>
      _SignupSchemaCopyWithImpl(this);

  /// Converts this [SignupSchema] to a Map representation.
  Map<String, Object?> toMap() => {
    'email': email,
    'age': age,
    'rating': rating,
    'plan': plan,
    'backupPlan': backupPlan,
    'tags': tags,
    'scores': scores,
    'limits': limits,
    'address': address.toMap(),
    'stops': stops.map((e) => e.toMap()).toList(),
    'activities': activities.map((e) => e.toMap()).toList(),
    'payment': payment.toMap(),
    'refund': refund?.toMap(),
  };

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  Map<String, Object?> toJson() => {
    'email': email,
    'age': age,
    'rating': rating,
    'plan': plan.name,
    'backupPlan': backupPlan?.name,
    'tags': tags.map((e) => e.name).toList(),
    'scores': scores,
    'limits': limits,
    'address': address.toJson(),
    'stops': stops.map((e) => e.toJson()).toList(),
    'activities': activities.map((e) => e.toJson()).toList(),
    'payment': payment.toJson(),
    'refund': refund?.toJson(),
  };

  /// Builds a [SignupSchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory SignupSchema.fromMap(Map<String, Object?> map) => SignupSchema(
    email: map['email'] == null ? '' : map['email'] as String,
    age: map['age'] == null ? null : (map['age'] as num).toInt(),
    rating: map['rating'] == null ? 0.0 : (map['rating'] as num).toDouble(),
    plan: map['plan'] == null ? Plan.free : _ksEnum(Plan.values, map['plan']),
    backupPlan: map['backupPlan'] == null
        ? null
        : _ksEnum(Plan.values, map['backupPlan']),
    tags: map['tags'] == null
        ? const []
        : [for (final e in map['tags'] as List) _ksEnum(Tag.values, e)],
    scores: map['scores'] == null
        ? const []
        : [for (final e in map['scores'] as List) (e as num).toDouble()],
    limits: map['limits'] == null
        ? const {}
        : Map<String, int>.from(map['limits'] as Map),
    address: map['address'] == null
        ? const AddressSchema()
        : AddressSchema.fromMap(_ksMap(map['address'])),
    stops: map['stops'] == null
        ? const []
        : [for (final e in map['stops'] as List) StopSchema.fromMap(_ksMap(e))],
    activities: map['activities'] == null
        ? const []
        : [
            for (final e in map['activities'] as List)
              ActivitySchema.fromMap(_ksMap(e)),
          ],
    payment: map['payment'] == null
        ? const CardPaymentSchema()
        : PaymentSchema.fromMap(_ksMap(map['payment'])),
    refund: map['refund'] == null
        ? null
        : RefundSchema.fromMap(_ksMap(map['refund'])),
  );

  List<Object?> get _validationValues => [
    email,
    age,
    rating,
    plan,
    backupPlan,
    tags,
    scores,
    limits,
    address.toMap(),
    stops.map((e) => e.toMap()).toList(),
    activities.map((e) => e.toMap()).toList(),
    payment.toMap(),
    refund?.toMap(),
  ];

  /// Validates this [SignupSchema] against its schema. Pass [scope] (a `FieldKey`)
  /// to re-check only that subtree — see `KeyedFormController.scopeOf`.
  FieldErrors<String> validate([FieldKey? scope]) =>
      signupSchema.validateValues(_validationValues, scope: scope);

  /// Asynchronously validates this [SignupSchema] against its schema.
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      signupSchema.validateValuesAsync(_validationValues, scope: scope);

  /// Static validator — assignable straight to `KeyedFormController.resolver`.
  static FieldErrors<String> validateData(
    SignupSchema schema, [
    FieldKey? scope,
  ]) => schema.validate(scope);

  /// Static async validator for [SignupSchema].
  static Future<FieldErrors<String>> validateDataAsync(
    SignupSchema schema, [
    FieldKey? scope,
  ]) => schema.validateAsync(scope);

  /// Validates [input], such as a decoded JSON body, against the schema
  /// and builds a [SignupSchema] when it passes. A wrongly typed field is a
  /// field error, never a thrown `TypeError`.
  static KSParseResult<SignupSchema> parse(Object? input) =>
      signupSchema.parse(input, SignupSchema.fromMap);

  /// [parse] with async refinements.
  static Future<KSParseResult<SignupSchema>> parseAsync(Object? input) =>
      signupSchema.parseAsync(input, SignupSchema.fromMap);

  /// The default `KeyedFormController.scopeOf` for [SignupSchema] — a write inside a
  /// list row re-validates just that row, otherwise its top-level field.
  static FieldKey? scopeOf(FieldKey writtenKey) => rowScopeOf(writtenKey);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SignupSchema &&
        email == other.email &&
        age == other.age &&
        rating == other.rating &&
        plan == other.plan &&
        backupPlan == other.backupPlan &&
        _listEquals(tags, other.tags) &&
        _listEquals(scores, other.scores) &&
        _mapEquals(limits, other.limits) &&
        address == other.address &&
        _listEquals(stops, other.stops) &&
        _listEquals(activities, other.activities) &&
        payment == other.payment &&
        refund == other.refund;
  }

  @override
  int get hashCode => Object.hash(
    email,
    age,
    rating,
    plan,
    backupPlan,
    Object.hashAll(tags),
    Object.hashAll(scores),
    _mapHash(limits),
    address,
    Object.hashAll(stops),
    Object.hashAll(activities),
    payment,
    refund,
  );
}

abstract final class SignupFields {
  static StrictFieldRef<SignupSchema, String> get email =>
      StrictFieldRef<SignupSchema, String>.of(
        key: FieldKey.name('email'),
        get: (x) => x.email,
        set: (x, v) => x.copyWith(email: v),
      );

  static StrictFieldRef<SignupSchema, int?> get age =>
      StrictFieldRef<SignupSchema, int?>.of(
        key: FieldKey.name('age'),
        get: (x) => x.age,
        set: (x, v) => x.copyWith(age: v),
      );

  static StrictFieldRef<SignupSchema, double> get rating =>
      StrictFieldRef<SignupSchema, double>.of(
        key: FieldKey.name('rating'),
        get: (x) => x.rating,
        set: (x, v) => x.copyWith(rating: v),
      );

  static StrictFieldRef<SignupSchema, Plan> get plan =>
      StrictFieldRef<SignupSchema, Plan>.of(
        key: FieldKey.name('plan'),
        get: (x) => x.plan,
        set: (x, v) => x.copyWith(plan: v),
      );

  static StrictFieldRef<SignupSchema, Plan?> get backupPlan =>
      StrictFieldRef<SignupSchema, Plan?>.of(
        key: FieldKey.name('backupPlan'),
        get: (x) => x.backupPlan,
        set: (x, v) => x.copyWith(backupPlan: v),
      );

  static StrictFieldRef<SignupSchema, List<Tag>> get tags =>
      StrictFieldRef<SignupSchema, List<Tag>>.of(
        key: FieldKey.name('tags'),
        get: (x) => x.tags,
        set: (x, v) => x.copyWith(tags: v),
      );

  static StrictFieldRef<SignupSchema, List<double>> get scores =>
      StrictFieldRef<SignupSchema, List<double>>.of(
        key: FieldKey.name('scores'),
        get: (x) => x.scores,
        set: (x, v) => x.copyWith(scores: v),
      );

  static StrictFieldRef<SignupSchema, Map<String, int>> get limits =>
      StrictFieldRef<SignupSchema, Map<String, int>>.of(
        key: FieldKey.name('limits'),
        get: (x) => x.limits,
        set: (x, v) => x.copyWith(limits: v),
      );

  /// Field references for the nested `address` object — `SignupFields.address.<field>`. Also a field reference to the whole `AddressSchema` for `patch`.
  static AddressFieldRefs get address => AddressFieldRefs(
    StrictFieldRef<SignupSchema, AddressSchema>.of(
      key: FieldKey.name('address'),
      get: (x) => x.address,
      set: (x, v) => x.copyWith(address: v),
    ),
  );

  static StrictFieldRef<SignupSchema, List<StopSchema>> get stops =>
      StrictFieldRef<SignupSchema, List<StopSchema>>.of(
        key: FieldKey.name('stops'),
        get: (x) => x.stops,
        set: (x, v) => x.copyWith(stops: v),
      );

  static StrictFieldRef<SignupSchema, List<ActivitySchema>> get activities =>
      StrictFieldRef<SignupSchema, List<ActivitySchema>>.of(
        key: FieldKey.name('activities'),
        get: (x) => x.activities,
        set: (x, v) => x.copyWith(activities: v),
      );

  /// Field references for the nested `payment` object — `SignupFields.payment.<field>`. Also a field reference to the whole `PaymentSchema` for `patch`.
  static PaymentFieldRefs get payment => PaymentFieldRefs(
    StrictFieldRef<SignupSchema, PaymentSchema>.of(
      key: FieldKey.name('payment'),
      get: (x) => x.payment,
      set: (x, v) => x.copyWith(payment: v),
    ),
  );

  /// Field references for the nested `refund` object — `SignupFields.refund.<field>`. Also a field reference to the whole `RefundSchema` for `patch`.
  static RefundFieldRefs get refund => RefundFieldRefs(
    StrictFieldRef<SignupSchema, RefundSchema?>.of(
      key: FieldKey.name('refund'),
      get: (x) => x.refund,
      set: (x, v) => x.copyWith(refund: v),
    ).whenPresent(),
  );

  /// Field references for the `stops` row identified by `stopClientId`.
  /// Reads null / writes are a no-op if that row no longer exists.
  static StopFieldRefs stop({required String stopClientId}) =>
      StopFieldRefs(stops.at(stopClientId, (x) => x.clientId == stopClientId));

  /// Field references for the `activities` row identified by `activityClientId`.
  /// Reads null / writes are a no-op if that row no longer exists.
  static ActivityFieldRefs activity({required String activityClientId}) =>
      ActivityFieldRefs(
        activities.at(activityClientId, (x) => x.clientId == activityClientId),
      );
}

/// Field references for a [AddressSchema] within [SignupSchema].
final class AddressFieldRefs
    extends DelegatingFieldRef<SignupSchema, AddressSchema> {
  AddressFieldRefs(super.inner);

  /// `FieldRef` to `AddressFields.city`.
  FieldRef<SignupSchema, String> get city => inner.then(AddressFields.city);
}

/// Field references for a [PaymentSchema] within [SignupSchema].
final class PaymentFieldRefs
    extends DelegatingFieldRef<SignupSchema, PaymentSchema> {
  PaymentFieldRefs(super.inner);

  /// Narrows to the `card` variant ([CardPaymentSchema]) — null / no-op when this PaymentSchema is a different variant.
  CardPaymentFieldRefs get asCard =>
      CardPaymentFieldRefs(inner.narrow(_PaymentVariants.card));

  /// Narrows to the `cash` variant ([CashPaymentSchema]) — null / no-op when this PaymentSchema is a different variant.
  CashPaymentFieldRefs get asCash =>
      CashPaymentFieldRefs(inner.narrow(_PaymentVariants.cash));
}

/// Field references for a [CardPaymentSchema] within [SignupSchema].
final class CardPaymentFieldRefs
    extends DelegatingFieldRef<SignupSchema, CardPaymentSchema> {
  CardPaymentFieldRefs(super.inner);

  /// `FieldRef` to `CardPaymentFields.last4`.
  FieldRef<SignupSchema, String> get last4 =>
      inner.then(CardPaymentFields.last4);
}

/// Field references for a [CashPaymentSchema] within [SignupSchema].
final class CashPaymentFieldRefs
    extends DelegatingFieldRef<SignupSchema, CashPaymentSchema> {
  CashPaymentFieldRefs(super.inner);
}

/// Field references for a [RefundSchema] within [SignupSchema].
final class RefundFieldRefs
    extends DelegatingFieldRef<SignupSchema, RefundSchema> {
  RefundFieldRefs(super.inner);

  /// Narrows to the `bank` variant ([BankRefundSchema]) — null / no-op when this RefundSchema is a different variant.
  BankRefundFieldRefs get asBank =>
      BankRefundFieldRefs(inner.narrow(_RefundVariants.bank));

  /// Narrows to the `voucher` variant ([VoucherRefundSchema]) — null / no-op when this RefundSchema is a different variant.
  VoucherRefundFieldRefs get asVoucher =>
      VoucherRefundFieldRefs(inner.narrow(_RefundVariants.voucher));
}

/// Field references for a [BankRefundSchema] within [SignupSchema].
final class BankRefundFieldRefs
    extends DelegatingFieldRef<SignupSchema, BankRefundSchema> {
  BankRefundFieldRefs(super.inner);

  /// `FieldRef` to `BankRefundFields.iban`.
  FieldRef<SignupSchema, String> get iban => inner.then(BankRefundFields.iban);
}

/// Field references for a [VoucherRefundSchema] within [SignupSchema].
final class VoucherRefundFieldRefs
    extends DelegatingFieldRef<SignupSchema, VoucherRefundSchema> {
  VoucherRefundFieldRefs(super.inner);

  /// `FieldRef` to `VoucherRefundFields.code`.
  FieldRef<SignupSchema, String> get code =>
      inner.then(VoucherRefundFields.code);
}

/// Field references for a [StopSchema] within [SignupSchema].
final class StopFieldRefs extends DelegatingFieldRef<SignupSchema, StopSchema> {
  StopFieldRefs(super.inner);

  /// `FieldRef` to `StopFields.city`.
  FieldRef<SignupSchema, String> get city => inner.then(StopFields.city);
}

/// Field references for a [ActivitySchema] within [SignupSchema].
final class ActivityFieldRefs
    extends DelegatingFieldRef<SignupSchema, ActivitySchema> {
  ActivityFieldRefs(super.inner);

  /// Narrows to the `meal` variant ([MealActivitySchema]) — null / no-op when this ActivitySchema is a different variant.
  MealActivityFieldRefs get asMeal =>
      MealActivityFieldRefs(inner.narrow(_ActivityVariants.meal));

  /// Narrows to the `visit` variant ([VisitActivitySchema]) — null / no-op when this ActivitySchema is a different variant.
  VisitActivityFieldRefs get asVisit =>
      VisitActivityFieldRefs(inner.narrow(_ActivityVariants.visit));
}

/// Field references for a [MealActivitySchema] within [SignupSchema].
final class MealActivityFieldRefs
    extends DelegatingFieldRef<SignupSchema, MealActivitySchema> {
  MealActivityFieldRefs(super.inner);

  /// `FieldRef` to `MealActivityFields.restaurant`.
  FieldRef<SignupSchema, String> get restaurant =>
      inner.then(MealActivityFields.restaurant);
}

/// Field references for a [VisitActivitySchema] within [SignupSchema].
final class VisitActivityFieldRefs
    extends DelegatingFieldRef<SignupSchema, VisitActivitySchema> {
  VisitActivityFieldRefs(super.inner);

  /// `FieldRef` to `VisitActivityFields.place`.
  FieldRef<SignupSchema, String> get place =>
      inner.then(VisitActivityFields.place);
}

abstract interface class AddressSchemaCopyWith<T> {
  T call({String? city});
}

class _AddressSchemaCopyWithImpl
    implements AddressSchemaCopyWith<AddressSchema> {
  const _AddressSchemaCopyWithImpl(this._value);
  final AddressSchema _value;

  @override
  AddressSchema call({String? city}) =>
      AddressSchema(city: city ?? _value.city);
}

class AddressSchema {
  const AddressSchema({this.city = ''});

  final String city;

  /// Creates a new [AddressSchema] instance with auto-generated UUID if needed.
  factory AddressSchema.create({String? city}) {
    return AddressSchema(city: city ?? '');
  }

  AddressSchemaCopyWith<AddressSchema> get copyWith =>
      _AddressSchemaCopyWithImpl(this);

  /// Converts this [AddressSchema] to a Map representation.
  Map<String, Object?> toMap() => {'city': city};

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  Map<String, Object?> toJson() => {'city': city};

  /// Builds a [AddressSchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory AddressSchema.fromMap(Map<String, Object?> map) =>
      AddressSchema(city: map['city'] == null ? '' : map['city'] as String);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddressSchema && city == other.city;
  }

  @override
  int get hashCode => city.hashCode;
}

abstract final class AddressFields {
  static StrictFieldRef<AddressSchema, String> get city =>
      StrictFieldRef<AddressSchema, String>.of(
        key: FieldKey.name('city'),
        get: (x) => x.city,
        set: (x, v) => x.copyWith(city: v),
      );
}

abstract interface class StopSchemaCopyWith<T> {
  T call({String? clientId, String? city});
}

class _StopSchemaCopyWithImpl implements StopSchemaCopyWith<StopSchema> {
  const _StopSchemaCopyWithImpl(this._value);
  final StopSchema _value;

  @override
  StopSchema call({String? clientId, String? city}) => StopSchema(
    clientId: clientId ?? _value.clientId,
    city: city ?? _value.city,
  );
}

class StopSchema implements KeyedRow {
  const StopSchema({required this.clientId, this.city = ''});

  final String clientId;
  final String city;

  /// Creates a new [StopSchema] instance with auto-generated UUID if needed.
  factory StopSchema.create({String? clientId, String? city}) {
    return StopSchema(
      clientId: clientId ?? const Uuid().v4(),
      city: city ?? '',
    );
  }

  StopSchemaCopyWith<StopSchema> get copyWith => _StopSchemaCopyWithImpl(this);

  /// Converts this [StopSchema] to a Map representation.
  Map<String, Object?> toMap() => {'clientId': clientId, 'city': city};

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  Map<String, Object?> toJson() => {'clientId': clientId, 'city': city};

  /// Builds a [StopSchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory StopSchema.fromMap(Map<String, Object?> map) => StopSchema(
    clientId: (map['clientId'] as String?) ?? const Uuid().v4(),
    city: map['city'] == null ? '' : map['city'] as String,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StopSchema &&
        clientId == other.clientId &&
        city == other.city;
  }

  @override
  int get hashCode => Object.hash(clientId, city);
}

abstract final class StopFields {
  static StrictFieldRef<StopSchema, String> get city =>
      StrictFieldRef<StopSchema, String>.of(
        key: FieldKey.name('city'),
        get: (x) => x.city,
        set: (x, v) => x.copyWith(city: v),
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
    MealActivitySchema x => x.copyWith(clientId: clientId ?? x.clientId),
    VisitActivitySchema x => x.copyWith(clientId: clientId ?? x.clientId),
  };
}

sealed class ActivitySchema implements KeyedRow {
  const ActivitySchema({required this.clientId});

  final String clientId;

  String get kind;

  ActivitySchemaCopyWith<ActivitySchema> get copyWith =>
      _ActivitySchemaCopyWithImpl(this);

  Map<String, Object?> toMap() => switch (this) {
    MealActivitySchema x => x.toMap(),
    VisitActivitySchema x => x.toMap(),
  };

  /// [toMap] in JSON-safe form: enums are written by `name`.
  Map<String, Object?> toJson() => switch (this) {
    MealActivitySchema x => x.toJson(),
    VisitActivitySchema x => x.toJson(),
  };

  /// Builds the [ActivitySchema] variant that `map['kind']` names. The map must
  /// already satisfy the schema: use `parse` for untrusted input.
  factory ActivitySchema.fromMap(Map<String, Object?> map) =>
      switch (map['kind']?.toString()) {
        'meal' => MealActivitySchema.fromMap(map),
        'visit' => VisitActivitySchema.fromMap(map),
        final other => throw ArgumentError.value(
          other,
          'kind',
          'No ActivitySchema variant',
        ),
      };

  FieldErrors<String> validate([FieldKey? scope]) => switch (this) {
    MealActivitySchema x => x.validate(scope),
    VisitActivitySchema x => x.validate(scope),
  };

  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      switch (this) {
        MealActivitySchema x => x.validateAsync(scope),
        VisitActivitySchema x => x.validateAsync(scope),
      };
}

abstract final class _ActivityVariants {
  static final meal =
      VariantFieldRef<ActivitySchema, MealActivitySchema>.type();
  static final visit =
      VariantFieldRef<ActivitySchema, VisitActivitySchema>.type();
}

abstract final class ActivityFields {}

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
      signupSchema.validateValues(_validationValues, scope: scope);

  @override
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      signupSchema.validateValuesAsync(_validationValues, scope: scope);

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

abstract interface class VisitActivitySchemaCopyWith<T>
    implements ActivitySchemaCopyWith<T> {
  T call({String? clientId, String? place});
}

class _VisitActivitySchemaCopyWithImpl
    implements VisitActivitySchemaCopyWith<VisitActivitySchema> {
  const _VisitActivitySchemaCopyWithImpl(this._value);
  final VisitActivitySchema _value;

  @override
  VisitActivitySchema call({String? clientId, String? place}) =>
      VisitActivitySchema(
        clientId: clientId ?? _value.clientId,
        place: place ?? _value.place,
      );
}

class VisitActivitySchema extends ActivitySchema {
  const VisitActivitySchema({required super.clientId, this.place = ''});

  final String place;

  @override
  String get kind => 'visit';

  /// Creates a new [VisitActivitySchema] instance with auto-generated UUID if needed.
  factory VisitActivitySchema.create({String? clientId, String? place}) {
    return VisitActivitySchema(
      clientId: clientId ?? const Uuid().v4(),
      place: place ?? '',
    );
  }

  @override
  VisitActivitySchemaCopyWith<VisitActivitySchema> get copyWith =>
      _VisitActivitySchemaCopyWithImpl(this);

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

  /// Builds a [VisitActivitySchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory VisitActivitySchema.fromMap(Map<String, Object?> map) =>
      VisitActivitySchema(
        clientId: (map['clientId'] as String?) ?? const Uuid().v4(),
        place: map['place'] == null ? '' : map['place'] as String,
      );

  List<Object?> get _validationValues => [place];

  @override
  FieldErrors<String> validate([FieldKey? scope]) =>
      signupSchema.validateValues(_validationValues, scope: scope);

  @override
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      signupSchema.validateValuesAsync(_validationValues, scope: scope);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VisitActivitySchema &&
        clientId == other.clientId &&
        place == other.place;
  }

  @override
  int get hashCode => Object.hash(clientId, place);
}

abstract final class VisitActivityFields {
  static StrictFieldRef<VisitActivitySchema, String> get place =>
      StrictFieldRef<VisitActivitySchema, String>.of(
        key: FieldKey.name('place'),
        get: (x) => x.place,
        set: (x, v) => x.copyWith(place: v),
      );
}

abstract interface class PaymentSchemaCopyWith<T> {
  T call();
}

class _PaymentSchemaCopyWithImpl
    implements PaymentSchemaCopyWith<PaymentSchema> {
  const _PaymentSchemaCopyWithImpl(this._value);
  final PaymentSchema _value;

  @override
  PaymentSchema call() => switch (_value) {
    CardPaymentSchema x => x.copyWith(),
    CashPaymentSchema x => x.copyWith(),
  };
}

sealed class PaymentSchema {
  const PaymentSchema();

  String get method;

  PaymentSchemaCopyWith<PaymentSchema> get copyWith =>
      _PaymentSchemaCopyWithImpl(this);

  Map<String, Object?> toMap() => switch (this) {
    CardPaymentSchema x => x.toMap(),
    CashPaymentSchema x => x.toMap(),
  };

  /// [toMap] in JSON-safe form: enums are written by `name`.
  Map<String, Object?> toJson() => switch (this) {
    CardPaymentSchema x => x.toJson(),
    CashPaymentSchema x => x.toJson(),
  };

  /// Builds the [PaymentSchema] variant that `map['method']` names. The map must
  /// already satisfy the schema: use `parse` for untrusted input.
  factory PaymentSchema.fromMap(Map<String, Object?> map) =>
      switch (map['method']?.toString()) {
        'card' => CardPaymentSchema.fromMap(map),
        'cash' => CashPaymentSchema.fromMap(map),
        final other => throw ArgumentError.value(
          other,
          'method',
          'No PaymentSchema variant',
        ),
      };

  FieldErrors<String> validate([FieldKey? scope]) => switch (this) {
    CardPaymentSchema x => x.validate(scope),
    CashPaymentSchema x => x.validate(scope),
  };

  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      switch (this) {
        CardPaymentSchema x => x.validateAsync(scope),
        CashPaymentSchema x => x.validateAsync(scope),
      };
}

abstract final class _PaymentVariants {
  static final card = VariantFieldRef<PaymentSchema, CardPaymentSchema>.type();
  static final cash = VariantFieldRef<PaymentSchema, CashPaymentSchema>.type();
}

abstract final class PaymentFields {}

abstract interface class CardPaymentSchemaCopyWith<T>
    implements PaymentSchemaCopyWith<T> {
  T call({String? last4});
}

class _CardPaymentSchemaCopyWithImpl
    implements CardPaymentSchemaCopyWith<CardPaymentSchema> {
  const _CardPaymentSchemaCopyWithImpl(this._value);
  final CardPaymentSchema _value;

  @override
  CardPaymentSchema call({String? last4}) =>
      CardPaymentSchema(last4: last4 ?? _value.last4);
}

class CardPaymentSchema extends PaymentSchema {
  const CardPaymentSchema({this.last4 = ''});

  final String last4;

  @override
  String get method => 'card';

  /// Creates a new [CardPaymentSchema] instance with auto-generated UUID if needed.
  factory CardPaymentSchema.create({String? last4}) {
    return CardPaymentSchema(last4: last4 ?? '');
  }

  @override
  CardPaymentSchemaCopyWith<CardPaymentSchema> get copyWith =>
      _CardPaymentSchemaCopyWithImpl(this);

  @override
  Map<String, Object?> toMap() => {'method': method, 'last4': last4};

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  @override
  Map<String, Object?> toJson() => {'method': method, 'last4': last4};

  /// Builds a [CardPaymentSchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory CardPaymentSchema.fromMap(Map<String, Object?> map) =>
      CardPaymentSchema(
        last4: map['last4'] == null ? '' : map['last4'] as String,
      );

  List<Object?> get _validationValues => [last4];

  @override
  FieldErrors<String> validate([FieldKey? scope]) =>
      signupSchema.validateValues(_validationValues, scope: scope);

  @override
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      signupSchema.validateValuesAsync(_validationValues, scope: scope);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CardPaymentSchema && last4 == other.last4;
  }

  @override
  int get hashCode => last4.hashCode;
}

abstract final class CardPaymentFields {
  static StrictFieldRef<CardPaymentSchema, String> get last4 =>
      StrictFieldRef<CardPaymentSchema, String>.of(
        key: FieldKey.name('last4'),
        get: (x) => x.last4,
        set: (x, v) => x.copyWith(last4: v),
      );
}

abstract interface class CashPaymentSchemaCopyWith<T>
    implements PaymentSchemaCopyWith<T> {
  T call();
}

class _CashPaymentSchemaCopyWithImpl
    implements CashPaymentSchemaCopyWith<CashPaymentSchema> {
  const _CashPaymentSchemaCopyWithImpl(this._value);
  final CashPaymentSchema _value;

  @override
  CashPaymentSchema call() => CashPaymentSchema();
}

class CashPaymentSchema extends PaymentSchema {
  const CashPaymentSchema();

  @override
  String get method => 'cash';

  /// Creates a new [CashPaymentSchema] instance with auto-generated UUID if needed.
  factory CashPaymentSchema.create() {
    return CashPaymentSchema();
  }

  @override
  CashPaymentSchemaCopyWith<CashPaymentSchema> get copyWith =>
      _CashPaymentSchemaCopyWithImpl(this);

  @override
  Map<String, Object?> toMap() => {'method': method};

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  @override
  Map<String, Object?> toJson() => {'method': method};

  /// Builds a [CashPaymentSchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory CashPaymentSchema.fromMap(Map<String, Object?> map) =>
      CashPaymentSchema();

  List<Object?> get _validationValues => [];

  @override
  FieldErrors<String> validate([FieldKey? scope]) =>
      signupSchema.validateValues(_validationValues, scope: scope);

  @override
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      signupSchema.validateValuesAsync(_validationValues, scope: scope);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CashPaymentSchema && true;
  }

  @override
  int get hashCode => 0;
}

abstract final class CashPaymentFields {}

abstract interface class RefundSchemaCopyWith<T> {
  T call();
}

class _RefundSchemaCopyWithImpl implements RefundSchemaCopyWith<RefundSchema> {
  const _RefundSchemaCopyWithImpl(this._value);
  final RefundSchema _value;

  @override
  RefundSchema call() => switch (_value) {
    BankRefundSchema x => x.copyWith(),
    VoucherRefundSchema x => x.copyWith(),
  };
}

sealed class RefundSchema {
  const RefundSchema();

  String get via;

  RefundSchemaCopyWith<RefundSchema> get copyWith =>
      _RefundSchemaCopyWithImpl(this);

  Map<String, Object?> toMap() => switch (this) {
    BankRefundSchema x => x.toMap(),
    VoucherRefundSchema x => x.toMap(),
  };

  /// [toMap] in JSON-safe form: enums are written by `name`.
  Map<String, Object?> toJson() => switch (this) {
    BankRefundSchema x => x.toJson(),
    VoucherRefundSchema x => x.toJson(),
  };

  /// Builds the [RefundSchema] variant that `map['via']` names. The map must
  /// already satisfy the schema: use `parse` for untrusted input.
  factory RefundSchema.fromMap(Map<String, Object?> map) =>
      switch (map['via']?.toString()) {
        'bank' => BankRefundSchema.fromMap(map),
        'voucher' => VoucherRefundSchema.fromMap(map),
        final other => throw ArgumentError.value(
          other,
          'via',
          'No RefundSchema variant',
        ),
      };

  FieldErrors<String> validate([FieldKey? scope]) => switch (this) {
    BankRefundSchema x => x.validate(scope),
    VoucherRefundSchema x => x.validate(scope),
  };

  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      switch (this) {
        BankRefundSchema x => x.validateAsync(scope),
        VoucherRefundSchema x => x.validateAsync(scope),
      };
}

abstract final class _RefundVariants {
  static final bank = VariantFieldRef<RefundSchema, BankRefundSchema>.type();
  static final voucher =
      VariantFieldRef<RefundSchema, VoucherRefundSchema>.type();
}

abstract final class RefundFields {}

abstract interface class BankRefundSchemaCopyWith<T>
    implements RefundSchemaCopyWith<T> {
  T call({String? iban});
}

class _BankRefundSchemaCopyWithImpl
    implements BankRefundSchemaCopyWith<BankRefundSchema> {
  const _BankRefundSchemaCopyWithImpl(this._value);
  final BankRefundSchema _value;

  @override
  BankRefundSchema call({String? iban}) =>
      BankRefundSchema(iban: iban ?? _value.iban);
}

class BankRefundSchema extends RefundSchema {
  const BankRefundSchema({this.iban = ''});

  final String iban;

  @override
  String get via => 'bank';

  /// Creates a new [BankRefundSchema] instance with auto-generated UUID if needed.
  factory BankRefundSchema.create({String? iban}) {
    return BankRefundSchema(iban: iban ?? '');
  }

  @override
  BankRefundSchemaCopyWith<BankRefundSchema> get copyWith =>
      _BankRefundSchemaCopyWithImpl(this);

  @override
  Map<String, Object?> toMap() => {'via': via, 'iban': iban};

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  @override
  Map<String, Object?> toJson() => {'via': via, 'iban': iban};

  /// Builds a [BankRefundSchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory BankRefundSchema.fromMap(Map<String, Object?> map) =>
      BankRefundSchema(iban: map['iban'] == null ? '' : map['iban'] as String);

  List<Object?> get _validationValues => [iban];

  @override
  FieldErrors<String> validate([FieldKey? scope]) =>
      signupSchema.validateValues(_validationValues, scope: scope);

  @override
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      signupSchema.validateValuesAsync(_validationValues, scope: scope);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BankRefundSchema && iban == other.iban;
  }

  @override
  int get hashCode => iban.hashCode;
}

abstract final class BankRefundFields {
  static StrictFieldRef<BankRefundSchema, String> get iban =>
      StrictFieldRef<BankRefundSchema, String>.of(
        key: FieldKey.name('iban'),
        get: (x) => x.iban,
        set: (x, v) => x.copyWith(iban: v),
      );
}

abstract interface class VoucherRefundSchemaCopyWith<T>
    implements RefundSchemaCopyWith<T> {
  T call({String? code});
}

class _VoucherRefundSchemaCopyWithImpl
    implements VoucherRefundSchemaCopyWith<VoucherRefundSchema> {
  const _VoucherRefundSchemaCopyWithImpl(this._value);
  final VoucherRefundSchema _value;

  @override
  VoucherRefundSchema call({String? code}) =>
      VoucherRefundSchema(code: code ?? _value.code);
}

class VoucherRefundSchema extends RefundSchema {
  const VoucherRefundSchema({this.code = ''});

  final String code;

  @override
  String get via => 'voucher';

  /// Creates a new [VoucherRefundSchema] instance with auto-generated UUID if needed.
  factory VoucherRefundSchema.create({String? code}) {
    return VoucherRefundSchema(code: code ?? '');
  }

  @override
  VoucherRefundSchemaCopyWith<VoucherRefundSchema> get copyWith =>
      _VoucherRefundSchemaCopyWithImpl(this);

  @override
  Map<String, Object?> toMap() => {'via': via, 'code': code};

  /// [toMap] in JSON-safe form: enums are written by `name`. The inverse
  /// of `fromMap` and `parse`.
  @override
  Map<String, Object?> toJson() => {'via': via, 'code': code};

  /// Builds a [VoucherRefundSchema] from [map], its `toMap()` or `toJson()` form.
  /// [map] must already satisfy the schema: use `parse` for untrusted
  /// input.
  factory VoucherRefundSchema.fromMap(Map<String, Object?> map) =>
      VoucherRefundSchema(
        code: map['code'] == null ? '' : map['code'] as String,
      );

  List<Object?> get _validationValues => [code];

  @override
  FieldErrors<String> validate([FieldKey? scope]) =>
      signupSchema.validateValues(_validationValues, scope: scope);

  @override
  Future<FieldErrors<String>> validateAsync([FieldKey? scope]) =>
      signupSchema.validateValuesAsync(_validationValues, scope: scope);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VoucherRefundSchema && code == other.code;
  }

  @override
  int get hashCode => code.hashCode;
}

abstract final class VoucherRefundFields {
  static StrictFieldRef<VoucherRefundSchema, String> get code =>
      StrictFieldRef<VoucherRefundSchema, String>.of(
        key: FieldKey.name('code'),
        get: (x) => x.code,
        set: (x, v) => x.copyWith(code: v),
      );
}
