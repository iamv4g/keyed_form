## 0.2.1 (unreleased)

- `FieldErrors.toPathMap()` returns the errors keyed by `FieldKey.toPath`,
  the inverse of `KeyedFormController.setServerErrorPaths`. A Dart server can
  return it in a 422 response and the client form puts each message back on
  its field.

## 0.2.0

- Add pub.dev topics for package discoverability.
- Depend on `keyed_lens ^0.2.0`.
- Rename the union reference to `VariantFieldRef`; regenerate generated union
  schemas when upgrading.

## 0.1.0

Initial release.

- `FieldRef` / `StrictFieldRef` / `VariantRef` — field-reference `extension
  type`s over the `keyed_lens` optics, so IDE hover/autocomplete shows the
  field-reference vocabulary instead of the underlying optic types.
- `DelegatingFieldRef` — base class the generated `<X>FieldRefs` wrappers
  extend.
- `.whenPresent()` / `.narrow()` / `.at()` extensions on `FieldRef`.
- `FieldErrors<E>` — a `FieldKey`-keyed sidecar map, looked up by field
  reference.
- `rowScopeOf` — the default `KeyedFormController.scopeOf`: a write inside a
  by-id list row re-validates just that row, otherwise its top-level field.
- `@keyedSchema` / `KeyedSchema` — the annotation `keyed_form_gen` reads.
