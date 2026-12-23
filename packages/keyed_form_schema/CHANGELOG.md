## 0.2.1 (unreleased)

- Untrusted input no longer throws. `validateMap` / `validateMapAsync` on a
  decoded JSON body report a wrongly typed field as an invalid-type error at
  that field's key (`Expected string`, `Expected object`, …) instead of
  throwing a `TypeError`. Before, `{'email': 42}` against `ks.string()` threw.
- `KSValidator.validateInput` / `validateInputAsync` validate a value of
  unknown type, and `coerce` reads the wire forms JSON produces: an enum by
  its `name`, a `double` from an `int`, an `int` from an integral `double`,
  and `List<dynamic>` / `Map<String, dynamic>` element by element.
  `expectedType` names the type in the message.
- `KSObject.parse` / `parseAsync` validate an input and build a typed value
  from it, returning a `KSParseResult` (`KSParseSuccess` or
  `KSParseFailure`). `keyed_form_gen` 0.2.5 generates a `parse` on each model
  that calls it.
- Fix: the items of a list of scalars were never checked against their own
  rules. `ks.list(ks.string().min(3))` accepted `['ab']`. Each item is now
  validated, and its error is keyed by position (`tags.[1]`). A scope on one
  item checks only that item.
- Fix: `validateMapAsync` validated a discriminated union (a nested union
  field or union list rows) through the synchronous path, so an async
  refinement inside a variant threw `KSAsyncValidationError` instead of
  running. It now awaits the union's `validateMapAsync`.
- Depend on `keyed_form_core ^0.2.1`.

## 0.2.0

- Add pub.dev topics for package discoverability.
- Depend on `keyed_form_core ^0.2.0`.

## 0.1.0

Initial release.

- Fluent schema DSL: `ks.object`, `ks.string`, `ks.int`, `ks.double`,
  `ks.num`, `ks.boolean`, `ks.enums`, `ks.list`, `ks.map`,
  `ks.discriminatedUnion`.
- `validateMap` / `validateMapAsync` — validate a raw `Map` (e.g. a decoded
  JSON body), yielding `FieldKey`-addressed `FieldErrors`.
- `validateValues` / `validateValuesAsync` — validate from a positional list
  of field values in schema field order, allocating no map. This is what the
  `keyed_form_gen` `validate()` calls on every keystroke; `KSObject` caches
  its per-field `FieldKey`s and field list so a validation run does no
  per-field key/iterator allocation.
- All four entry points take an optional `scope` (a `FieldKey`): only fields /
  rows on its path are checked, and a refinement runs only when its target
  key is at or under `scope`. Every returned key is then at or under `scope`
  — the contract `KeyedFormController` splices scoped results with.
- Cross-field `.refine(...)` with sync / async predicates (the refinement
  callbacks still receive the whole map, rebuilt lazily only when one runs).
- i18n-friendly lazy message resolution (`error: .text(...)` /
  `error: .builder(...)`).
