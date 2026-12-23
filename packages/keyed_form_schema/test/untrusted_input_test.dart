import 'dart:convert';

import 'package:keyed_form_schema/keyed_form_schema.dart';
import 'package:test/test.dart';

enum Plan { free, pro }

FieldKey _k(String path) => FieldKey.parse(path);

void main() {
  final schema = ks.object({
    'email': ks.string().email(),
    'age': ks.int().min(18),
    'score': ks.double(),
    'plan': ks.enums(Plan.values),
    'newsletter': ks.boolean(),
    'tags': ks.list(ks.string()),
    'limits': ks.map(ks.string(), ks.int()),
    'address': ks.object({'city': ks.string().min(2)}),
    'stops': ks.list(
      ks.object({'clientId': ks.string(), 'city': ks.string().min(2)}),
    ),
  });

  Map<String, Object?> valid() => {
    'email': 'a@b.co',
    'age': 30,
    'score': 1.5,
    'plan': 'pro',
    'newsletter': true,
    'tags': ['x'],
    'limits': {'daily': 3},
    'address': {'city': 'Kyoto'},
    'stops': [
      {'clientId': 'r1', 'city': 'Nara'},
    ],
  };

  group('validateInput', () {
    test('reports a wrong type as an invalid-type message', () {
      expect(ks.string().validateInput(42), 'Expected string');
      expect(ks.boolean().validateInput('yes'), 'Expected boolean');
      expect(ks.int().validateInput('3'), 'Expected int');
      expect(ks.list(ks.string()).validateInput('x'), 'Expected list');
      expect(ks.object({}).validateInput([1]), 'Expected object');
    });

    test('null still means Required', () {
      expect(ks.string().validateInput(null), 'Required');
    });

    test('a custom validator error also covers the invalid type', () {
      expect(
        ks.string(error: .text('Enter your email')).validateInput(42),
        'Enter your email',
      );
    });

    test('reads numeric wire forms', () {
      expect(ks.int().validateInput(3.0), isNull);
      expect(ks.int().validateInput(3.5), 'Expected int');
      expect(ks.double().validateInput(3), isNull);
      expect(ks.number().validateInput(3), isNull);
    });

    test('reads an enum by name', () {
      expect(ks.enums(Plan.values).validateInput('pro'), isNull);
      expect(ks.enums(Plan.values).validateInput(Plan.pro), isNull);
      expect(
        ks.enums(Plan.values).validateInput('gold'),
        'Expected one of free, pro',
      );
    });

    test('reads a dynamic list element by element', () {
      expect(ks.list(ks.string()).validateInput(<dynamic>['a', 'b']), isNull);
      expect(
        ks.list(ks.string()).validateInput(<dynamic>['a', 1]),
        'Expected list',
      );
      expect(ks.list(ks.double()).coerce(<dynamic>[1, 2.5])!.$1, [1.0, 2.5]);
    });

    test('reads a dynamic map entry by entry', () {
      final map = ks.map(ks.string(), ks.int());
      expect(map.validateInput(<dynamic, dynamic>{'a': 1}), isNull);
      expect(map.validateInput(<dynamic, dynamic>{'a': 'one'}), 'Expected map');
    });
  });

  group('validateMap on decoded JSON', () {
    test('accepts a valid body', () {
      final body = jsonDecode(jsonEncode(valid())) as Map<String, Object?>;
      expect(schema.validateMap(body).isEmpty, isTrue);
    });

    test('reports each wrongly typed field instead of throwing', () {
      final errors = schema.validateMap({
        ...valid(),
        'email': 42,
        'age': 'thirty',
        'plan': 'gold',
        'tags': [1],
        'address': 'Kyoto',
        'stops': 'none',
      });
      expect(errors.toPathMap(), {
        'email': 'Expected string',
        'age': 'Expected int',
        'plan': 'Expected one of free, pro',
        'tags': 'Expected list',
        'address': 'Expected object',
        'stops': 'Expected list',
      });
    });

    test('a list of rows with a non-object item fails at the list', () {
      final errors = schema.validateMap({
        ...valid(),
        'stops': [
          {'clientId': 'r1', 'city': 'Nara'},
          7,
        ],
      });
      expect(errors.toPathMap(), {'stops': 'Expected list'});
    });

    test('the async path guards types the same way', () async {
      final errors = await schema.validateMapAsync({...valid(), 'email': 42});
      expect(errors.toPathMap(), {'email': 'Expected string'});
    });

    test('an invalid-type error in a scoped call stays inside the scope', () {
      final errors = schema.validateMap({
        ...valid(),
        'address': 'Kyoto',
        'email': 42,
      }, scope: _k('address'));
      expect(errors.toPathMap(), {'address': 'Expected object'});
    });
  });

  group('parse', () {
    String build(Map<String, Object?> data) => data['email']! as String;

    test('builds the value from a valid input', () {
      final result = schema.parse(valid(), build);
      expect(result, isA<KSParseSuccess<String>>());
      expect(result.valueOrNull, 'a@b.co');
      expect(result.isSuccess, isTrue);
      expect(result.errors.isEmpty, isTrue);
    });

    test('returns the field errors without building', () {
      var built = false;
      final result = schema.parse({...valid(), 'age': 12}, (data) {
        built = true;
        return data;
      });
      expect(built, isFalse);
      expect(result, isA<KSParseFailure<Map<String, Object?>>>());
      expect(result.errors.toPathMap(), {'age': 'Must be at least 18'});
    });

    test('fails at the root for an input that is not an object', () {
      expect(schema.parse('nope', build).errors.toPathMap(), {
        '': 'Expected object',
      });
      expect(schema.parse(null, build).errors.toPathMap(), {'': 'Required'});
      expect(schema.parse({1: 'x'}, build).isSuccess, isFalse);
    });

    test('parseAsync runs async refinements', () async {
      final asyncSchema = ks
          .object({'name': ks.string()})
          .refine((data) async => data['name'] != 'taken', path: 'name');
      final result = await asyncSchema.parseAsync({'name': 'taken'}, (d) => d);
      expect(result.errors.toPathMap(), {'name': 'Invalid'});
      final ok = await asyncSchema.parseAsync({'name': 'free'}, (d) => d);
      expect(ok.isSuccess, isTrue);
    });
  });

  group('FieldErrors.toPathMap', () {
    test('round-trips through FieldKey.parse', () {
      final key = FieldKey.name('stops') + .id('row-42') + .name('city');
      final paths = FieldErrors({key: 'Required'}).toPathMap();
      expect(FieldKey.parse(paths.keys.single), key);
    });
  });
}
