import 'package:keyed_form_schema/keyed_form_schema.dart';
import 'package:test/test.dart';

void main() {
  group('scalar list items', () {
    final schema = ks.object({
      'tags': ks.list(ks.string().min(3, error: .text('Too short'))),
      'scores': ks.list(ks.int().max(10)),
    });
    final tags = FieldKey.name('tags');

    test('each item is checked against its own rules, keyed by position', () {
      final errors = schema.validateMap({
        'tags': ['art', 'ok', 'food', 'x'],
        'scores': [3, 11],
      });
      expect(errors.length, 3);
      expect(errors.byKey(tags + .id(1)), 'Too short');
      expect(errors.byKey(tags + .id(3)), 'Too short');
      expect(errors.byKey(FieldKey.name('scores') + .id(1)), isNotNull);
    });

    test('the typed validateValues path checks items too', () {
      final errors = schema.validateValues([
        ['ok'],
        <int>[],
      ]);
      expect(errors.byKey(tags + .id(0)), 'Too short');
    });

    test('a scope on one item checks only that item', () {
      final errors = schema.validateMap({
        'tags': ['ok', 'no'],
        'scores': <int>[],
      }, scope: tags + .id(1));
      expect(errors.keys, [tags + .id(1)]);
    });

    test('a wrongly typed list reports the list, not each item', () {
      final errors = schema.validateMap({
        'tags': ['ok', 1],
        'scores': <int>[],
      });
      expect(errors.toPathMap(), {'tags': 'Expected list'});
    });

    test('the async path checks items and runs their async rules', () async {
      final asyncSchema = ks.object({
        'names': ks.list(
          ks.string().refine((v) async => v != 'taken', error: .text('Taken')),
        ),
      });
      final errors = await asyncSchema.validateMapAsync({
        'names': ['free', 'taken'],
      });
      expect(errors.byKey(FieldKey.name('names') + .id(1)), 'Taken');
    });
  });

  group('validateMapAsync on unions', () {
    KSDiscriminatedUnion<Object> payment() => ks.discriminatedUnion('method', {
      'card': ks.object({
        'number': ks.string().refine(
          (v) async => v != '0000',
          error: .text('Card declined'),
        ),
      }),
      'cash': ks.object({}),
    });

    test('runs async refinements in a nested union field', () async {
      final schema = ks.object({'payment': payment()});
      final errors = await schema.validateMapAsync({
        'payment': {'method': 'card', 'number': '0000'},
      });
      expect(
        errors.byKey(FieldKey.name('payment') + .name('number')),
        'Card declined',
      );
    });

    test('runs async refinements in union list rows', () async {
      final schema = ks.object({'payments': ks.list(payment())});
      final errors = await schema.validateMapAsync({
        'payments': [
          {'clientId': 'p1', 'method': 'card', 'number': '0000'},
        ],
      });
      expect(
        errors.byKey(FieldKey.name('payments') + .id('p1') + .name('number')),
        'Card declined',
      );
    });
  });
}
