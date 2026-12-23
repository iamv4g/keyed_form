## 0.2.5 (unreleased)

- Generated models can now be read from untrusted input, such as a request
  body on a Dart server. Each class gets `fromMap` and `toJson`, and each
  class with a schema gets a static `parse` / `parseAsync` that returns a
  `KSParseResult`:

  ```dart
  switch (SignupSchema.parse(jsonDecode(body))) {
    case KSParseSuccess(:final value):
      await users.create(value);
    case KSParseFailure(:final errors):
      return Response(422, body: jsonEncode(errors.toPathMap()));
  }
  ```

  `toJson` is `toMap` with enums written by `name`, so
  `jsonEncode(model.toJson())` on the client round-trips through `parse` on
  the server. Rows keep their `clientId`, so field errors use the same keys
  as the form. Generated code now needs `keyed_form_schema` 0.2.1 or later.
  Re-run `build_runner build` to pick it up.

- Fix: an inline nested object field (`'address': ks.object({...})`, not in
  a list) generated a `validate()` that called an undefined `addressSchema`,
  so the generated file did not compile. The nested class now gets its own
  `validate()` / `parse` only when a top-level `addressSchema` variable or
  function exists to call; otherwise it validates through the root, like a
  list row.

- Fix: a discriminated union used as a plain nested field, not a list row
  (`'payment': ks.discriminatedUnion(...)`), generated code that did not
  compile: its variants were treated as rows, and a class with no fields
  got an empty `({})` parameter list. Such a union now has no `clientId`, a
  non-nullable one defaults to its first variant (`.nullable()` to start
  empty), and its field references narrow with `asCard`-style getters like a
  union row.

- Generated `toMap()` no longer writes `?.` on a non-nullable nested object
  (an analyzer warning in the generated file).

## 0.2.4

- New `page_width` builder option: generated `.kfg.dart` files are formatted
  at that width and carry `// dart format width=<page_width>` instead of the
  fixed 80. Set it in `build.yaml` to match the `formatter: page_width` in
  your `analysis_options.yaml`:

  ```yaml
  targets:
    $default:
      builders:
        keyed_form_gen:
          options:
            page_width: 120
  ```

  Without the option nothing changes (80). A value that is not a positive
  integer fails the build. Below Dart 3.7 (short style), `dart format`
  ignores the width marker, so there the option is what keeps generated
  files stable: set it to your `page_width`.

## 0.2.3

- Generated `.kfg.dart` files now start with `// dart format width=80`, the
  marker `source_gen`'s own part formatter writes. Without it, a package whose
  `analysis_options.yaml` sets a `formatter: page_width` other than 80 had
  every generated file reflowed by `dart format`, and then reflowed back by
  the next `build_runner` run. Re-run `build_runner build` once to pick it up.
  `dart format` honors the marker only in the tall style (language version
  3.7 and later).

- Generated code is formatted with the input library's language version
  instead of always the latest one, so a package below Dart 3.7 gets the
  short style its own `dart format` uses.

## 0.2.2

- Allow analyzer 14.

## 0.2.1

- Allow analyzer 13.

## 0.2.0

- `refine(path: ...)` is now checked against the schema's declared fields at
  generation time, including dotted paths into nested objects
  (`'stop.city'`). A path that doesn't resolve to a real field used to be a
  silent no-op — the refinement's error never attached to any field — so it
  now fails the build instead, naming the closest field if one looks like a
  typo.

- Generated list-row accessors (`<Root>Fields.<accessor>(...)`) now take
  named `<field>ClientId` parameters instead of an `<Accessor>Ref` record —
  `TourFields.stop(stopClientId: id)` instead of
  `final ref = (stop: id); TourFields.stop(ref)`. The `<Accessor>Ref`
  typedef is gone. Re-run `build_runner build` and update call sites
  accordingly.

- Generated doc comments no longer say "affine" — the form layer doesn't
  use `keyed_lens` vocabulary, so a row accessor's doc now just says its
  read/write is a no-op when the row doesn't exist.

- Add pub.dev topics for package discoverability.

## 0.1.0

Initial release.

- `build_runner` generator for `@keyedSchema`-annotated libraries: turns each
  `ks.object({...})` schema into an immutable data class (`const` constructor,
  `.create()` factory with auto `clientId`, `copyWith`, `==`, `hashCode`,
  `toMap`).
- A `<Root>Fields` namespace of `keyed_form_core` field references —
  `StrictFieldRef` for scalars, `<Field>FieldRefs` wrappers for nested objects
  and list rows, `.asVariant` narrowers for discriminated unions.
- `validate([scope])` / `validateAsync([scope])` and the `validateData` /
  `validateDataAsync` statics, returning `FieldErrors`. They pass a
  `_validationValues` list (the object's field values in schema order) to
  `KSObject.validateValues`, so no `Map` is built per validation; `toMap()`
  stays the serialization path. Passing a `FieldKey` scope re-checks only that
  subtree. `<Root>.validateData` is assignable straight to
  `KeyedFormController.resolver`, and `<Root>.scopeOf` (delegating to
  `rowScopeOf`) is a ready default `scopeOf`.
- `copyWith` is a typed public interface backed by a private sentinel-based
  implementation so bare `[]` / `{}` literals infer correctly at call sites.
