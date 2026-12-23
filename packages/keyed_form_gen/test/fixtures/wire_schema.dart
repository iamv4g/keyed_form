@keyedSchema
library;

import 'package:keyed_form_schema/keyed_form_schema.dart';

part 'wire_schema.kfg.dart';

enum Plan { free, pro }

enum Tag { food, art }

/// Covers every wire form `fromMap` / `toJson` convert: enums (scalar,
/// nullable, list), int / double numbers, a nested object, a nested list of
/// rows, a list of union rows, and a map.
final signupSchema = ks.object({
  'email': ks.string(error: .text('Enter your email')).email(),
  'age': ks.int().min(18),
  'rating': ks.double().defaultTo(0.0),
  'plan': ks.enums(Plan.values).defaultTo(Plan.free),
  'backupPlan': ks.enums(Plan.values).optional(),
  'tags': ks.list(ks.enums(Tag.values)),
  'scores': ks.list(ks.double()),
  'limits': ks.map(ks.string(), ks.int()),
  'address': ks.object({'city': ks.string().min(2)}),
  'stops': ks.list(
    ks.object(className: 'StopSchema', {'city': ks.string().min(2)}),
  ),
  'activities': ks.list(
    ks.discriminatedUnion('kind', {
      'meal': ks.object({'restaurant': ks.string().min(1)}),
      'visit': ks.object({'place': ks.string().min(1)}),
    }, className: 'ActivitySchema'),
  ),
  // A union as a plain nested field (not a list row): no clientId, and a
  // variant ('cash') with no fields of its own.
  'payment': ks.discriminatedUnion('method', {
    'card': ks.object({'last4': ks.string().min(4)}),
    'cash': ks.object({}),
  }, className: 'PaymentSchema'),
  'refund': ks.discriminatedUnion('via', {
    'bank': ks.object({'iban': ks.string().min(5)}),
    'voucher': ks.object({'code': ks.string().min(3)}),
  }, className: 'RefundSchema').nullable(),
});
