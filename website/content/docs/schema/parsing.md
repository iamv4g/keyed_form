---
title: Parsing untrusted input
description: Validate a request body against the same schema the form uses and get a typed model back, or field errors keyed like the form's.
---

A form validates a draft it built itself. A server receives a body it cannot trust: any field can be missing, `null` or of the wrong type. `parse` validates such an input against the schema and returns either a typed model or the errors that stopped it. Because the schema is plain Dart, the Flutter app and a Dart server can share it, so the client and the server never disagree on the rules.

## Parse a request body

Every generated class with a schema has a static `parse`:

```dart
import 'dart:convert';

Future<Response> signUp(Request request) async {
  final body = jsonDecode(await request.readAsString());
  switch (SignupSchema.parse(body)) {
    case KSParseSuccess(:final value):
      await users.create(value.email, value.password);
      return Response(201);
    case KSParseFailure(:final errors):
      return Response(422, body: jsonEncode(errors.toPathMap()));
  }
}
```

`KSParseResult` is sealed: `KSParseSuccess` carries the typed `value`, and `KSParseFailure` carries `FieldErrors` keyed the same way a form's errors are. For a quick check, use `isSuccess`, `valueOrNull` and `errors` instead of a `switch`.

`parseAsync` runs async refinements too, such as a uniqueness check against the database:

```dart
final result = await SignupSchema.parseAsync(body);
```

## Wrong types are field errors

`parse` never throws on bad input. A field whose value cannot be read as its type fails at that field's key, with the validator's message, or `Expected <type>` when the validator has none:

| Input | Error |
|---|---|
| `{'email': 42}` | `email`: `Expected string` |
| `{'address': 'Kyoto'}` | `address`: `Expected object` |
| `{'plan': 'gold'}` | `plan`: `Expected one of free, pro` |
| `'hello'` (not an object) | the root key `''`: `Expected object` |

JSON has fewer types than Dart, so `parse` reads these wire forms:

- An enum arrives by its `name`, such as `'pro'`.
- A `double` field accepts an `int` (`jsonDecode` reads `3` as an `int`), and an `int` field accepts an integral `double` such as `3.0`.
- A list or a nested object decoded as `List<dynamic>` or `Map<String, dynamic>` is read element by element.

## Send the form's value

On the client, send `toJson()`. It is `toMap()` with enums written by `name`, so it survives `jsonEncode` and round-trips through `parse`:

```dart
final response = await http.post(
  signupUrl,
  body: jsonEncode(form.value.toJson()),
);
if (response.statusCode == 422) {
  final errors = Map<String, String>.from(jsonDecode(response.body) as Map);
  form.setServerErrorPaths(errors);
}
```

`toPathMap()` and `setServerErrorPaths` are inverses: the server's errors land on the same fields the user is editing. List rows keep their `clientId` through the round trip, so a row error such as `stops.['row-42'].city` reaches the right row. A row that arrives without a `clientId` gets a new one. See [Server errors](docs/form-state/server-errors) for how the controller merges them.

## Share the schema

Put the schema library and its generated `.kfg.dart` part in a pure-Dart package that both the app and the server depend on. It needs only `keyed_form_schema` at runtime:

```yaml
# packages/shared/pubspec.yaml
dependencies:
  keyed_form_schema: ^0.2.1

dev_dependencies:
  build_runner: ^2.15.0
  keyed_form_gen: ^0.2.5
```

The Flutter app adds `keyed_form_flutter` on top. The server, whether `shelf`, `dart_frog` or a Jaspr server, needs nothing else.

## Without generated classes

`KSObject.parse` takes the input and a function that builds your value from the validated map:

```dart
final result = signupSchema.parse(body, (data) => Signup(
  email: data['email']! as String,
  password: data['password']! as String,
));
```

To check a single value of unknown type, use `validateInput`, which returns a message instead of throwing:

```dart
ks.string().validateInput(42);         // 'Expected string'
ks.enums(Plan.values).validateInput('pro'); // null: valid
```

`validateMap` itself follows the same rules, so you can still validate a decoded map and only read the errors.
