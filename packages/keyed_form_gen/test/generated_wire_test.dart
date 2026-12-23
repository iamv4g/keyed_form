import 'dart:convert';

import 'package:keyed_form_schema/keyed_form_schema.dart';
import 'package:test/test.dart';

import 'fixtures/wire_schema.dart';

SignupSchema _signup() => SignupSchema.create(
  email: 'a@b.co',
  age: 30,
  rating: 4.5,
  plan: Plan.pro,
  backupPlan: Plan.free,
  tags: [Tag.art, Tag.food],
  scores: [1, 2.5],
  limits: {'daily': 3},
  address: const AddressSchema(city: 'Kyoto'),
  stops: [StopSchema.create(city: 'Nara')],
  activities: [
    MealActivitySchema.create(restaurant: 'Ippudo'),
    VisitActivitySchema.create(place: 'Kinkaku-ji'),
  ],
  payment: const CardPaymentSchema(last4: '4242'),
  refund: const VoucherRefundSchema(code: 'SPRING'),
);

/// What a client sends and a server receives: `toJson`, encoded and decoded.
Object? _wire(SignupSchema value) => jsonDecode(jsonEncode(value.toJson()));

void main() {
  group('toJson', () {
    test('writes enums by name and nests toJson', () {
      final json = _signup().toJson();
      expect(json['plan'], 'pro');
      expect(json['backupPlan'], 'free');
      expect(json['tags'], ['art', 'food']);
      expect(json['address'], {'city': 'Kyoto'});
      expect((json['activities']! as List).first, containsPair('kind', 'meal'));
      expect(() => jsonEncode(json), returnsNormally);
    });

    test('toMap still carries the enum values themselves', () {
      expect(_signup().toMap()['plan'], Plan.pro);
    });
  });

  group('parse', () {
    test('round-trips a model through JSON', () {
      final original = _signup();
      final result = SignupSchema.parse(_wire(original));
      expect(result, isA<KSParseSuccess<SignupSchema>>());
      expect(result.valueOrNull, original);
    });

    test('keeps row identity and union variants', () {
      final original = _signup();
      final parsed = SignupSchema.parse(_wire(original)).valueOrNull!;
      expect(parsed.stops.single.clientId, original.stops.single.clientId);
      expect(parsed.activities.first, isA<MealActivitySchema>());
      expect(parsed.activities.last, isA<VisitActivitySchema>());
    });

    test('reads numeric wire forms', () {
      final body = _wire(_signup())! as Map<String, Object?>;
      final parsed = SignupSchema.parse({
        ...body,
        'age': 30.0,
        'rating': 4,
        'scores': [1, 2],
      }).valueOrNull!;
      expect(parsed.age, 30);
      expect(parsed.rating, 4.0);
      expect(parsed.scores, [1.0, 2.0]);
    });

    test('fills defaults and a missing row id', () {
      final parsed = SignupSchema.parse({
        'email': 'a@b.co',
        'age': 20,
        'tags': <Object?>[],
        'scores': <Object?>[],
        'limits': <String, Object?>{},
        'address': {'city': 'Kyoto'},
        'stops': [
          {'city': 'Nara'},
        ],
        'activities': <Object?>[],
        'payment': {'method': 'cash'},
      }).valueOrNull!;
      expect(parsed.plan, Plan.free);
      expect(parsed.rating, 0.0);
      expect(parsed.backupPlan, isNull);
      expect(parsed.payment, isA<CashPaymentSchema>());
      expect(parsed.refund, isNull);
      expect(Uuid.isValidUUID(fromString: parsed.stops.single.clientId), true);
    });

    test('reports wrongly typed fields as field errors', () {
      final body = _wire(_signup())! as Map<String, Object?>;
      final result = SignupSchema.parse({
        ...body,
        'email': 42,
        'plan': 'gold',
        'tags': ['art', 'music'],
        'address': 'Kyoto',
      });
      expect(result, isA<KSParseFailure<SignupSchema>>());
      expect(result.errors.toPathMap(), {
        'email': 'Enter your email',
        'plan': 'Expected one of free, pro',
        'tags': 'Expected list',
        'address': 'Expected object',
      });
    });

    test('reports rule failures with the same keys a form uses', () {
      final body = _wire(_signup())! as Map<String, Object?>;
      final stopId = _signup().stops.single.clientId;
      final result = SignupSchema.parse({
        ...body,
        'age': 12,
        'stops': [
          {'clientId': stopId, 'city': 'N'},
        ],
      });
      final errors = result.errors;
      expect(errors(SignupFields.age), isNotNull);
      expect(
        errors.byKey(FieldKey.name('stops') + .id(stopId) + .name('city')),
        isNotNull,
      );
    });

    test('rejects an unknown union variant', () {
      final body = _wire(_signup())! as Map<String, Object?>;
      final result = SignupSchema.parse({
        ...body,
        'activities': [
          {'clientId': 'a1', 'kind': 'flight'},
        ],
      });
      expect(result.isSuccess, isFalse);
    });

    test('fails at the root for a body that is not an object', () {
      expect(SignupSchema.parse('nope').errors.toPathMap(), {
        '': 'Expected object',
      });
    });

    test('parseAsync agrees with parse', () async {
      final original = _signup();
      final result = await SignupSchema.parseAsync(_wire(original));
      expect(result.valueOrNull, original);
    });
  });

  group('a union as a nested field', () {
    test('defaults to its first variant', () {
      expect(SignupSchema.create().payment, const CardPaymentSchema());
      expect(SignupSchema.create().refund, isNull);
    });

    test('round-trips each variant through JSON', () {
      final cash = _signup().copyWith(
        payment: const CashPaymentSchema(),
        refund: const BankRefundSchema(iban: 'DE0012345'),
      );
      expect(cash.toJson()['payment'], {'method': 'cash'});
      final parsed = SignupSchema.parse(_wire(cash)).valueOrNull!;
      expect(parsed.payment, const CashPaymentSchema());
      expect(parsed.refund, const BankRefundSchema(iban: 'DE0012345'));
    });

    test('reports a variant field error under the field key', () {
      final body = _wire(_signup())! as Map<String, Object?>;
      final result = SignupSchema.parse({
        ...body,
        'payment': {'method': 'card', 'last4': '42'},
      });
      expect(result.errors.toPathMap(), {
        'payment.last4': 'Must be at least 4 characters',
      });
      expect(result.errors(SignupFields.payment.asCard.last4), isNotNull);
    });

    test('rejects an unknown variant at the discriminator', () {
      final body = _wire(_signup())! as Map<String, Object?>;
      final result = SignupSchema.parse({
        ...body,
        'payment': {'method': 'crypto'},
      });
      expect(result.errors.keys.single, FieldKey.parse('payment.method'));
    });

    test('narrows field references to one variant', () {
      final card = SignupFields.payment.asCard.last4;
      final signup = _signup();
      expect(card.getOrNull(signup), '4242');
      expect(
        card.set(signup, '1111').payment,
        const CardPaymentSchema(last4: '1111'),
      );
      final cash = signup.copyWith(payment: const CashPaymentSchema());
      expect(card.getOrNull(cash), isNull);
    });

    test('the root validate() checks the active variant', () {
      final signup = _signup().copyWith(payment: const CardPaymentSchema());
      expect(signup.validate()(SignupFields.payment.asCard.last4), 'Required');
    });
  });
}
