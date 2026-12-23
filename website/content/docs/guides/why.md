---
title: Why keyed_form
description: "zod + react-hook-form for Dart: one schema as your form's business layer, a pure-Dart controller, and a thin Flutter binding."
---

If you have built forms in Next.js with **zod + react-hook-form**, you know the shape: the schema *is* the business rule, the form library only decides *when* to show what the schema says, and the UI stays thin. keyed_form brings that model to Dart.

- **The schema is the business layer.** `ks.object({...})` holds the rules and the error messages in one place. The data class, the typed field references and the validator are generated from it.
- **The controller is plain Dart.** `KeyedFormController` owns the draft, the errors and the touched, dirty and submitted state. It runs and is tested without a widget tree.
- **The binding is thin.** `keyed_form_flutter` connects one field to one widget and binds state, not presentation. Your design system stays yours.

## The same form, twice

A login form with zod + react-hook-form:

```tsx
const loginSchema = z.object({
  email: z.string().min(1, 'Enter your email').email('That does not look like an email'),
  password: z.string().min(8, 'At least 8 characters'),
});
type Login = z.infer<typeof loginSchema>;

const { register, handleSubmit, formState: { errors } } = useForm<Login>({
  resolver: zodResolver(loginSchema),
  mode: 'onTouched',
});

<form onSubmit={handleSubmit(onSignIn)}>
  <input {...register('email')} />
  {errors.email && <p>{errors.email.message}</p>}
  {/* password … */}
  <button type="submit">Sign in</button>
</form>
```

The same form with keyed_form. First the schema, which plays zod's role:

```dart
@keyedSchema
library;

import 'package:keyed_form_schema/keyed_form_schema.dart';

part 'login_schema.kfg.dart';

final _loginSchema = ks.object({
  'email': ks.string(error: .text('Enter your email'))
      .email(error: .text('That does not look like an email')),
  'password': ks.string(error: .text('Enter your password'))
      .min(8, error: .text('At least 8 characters')),
});
```

`dart run build_runner build -d` generates `LoginSchema` (the `z.infer` type), `LoginFields` (typed field references) and `LoginSchema.validateData` (the resolver). Then the form, which plays react-hook-form's role:

```dart
final form = KeyedFormController<LoginSchema>(
  initialValue: LoginSchema.create(),
  mode: KeyedFormMode.onTouched,
  resolver: LoginSchema.validateData,
);

KeyedForm<LoginSchema>(
  controller: form,
  child: Column(children: [
    KeyedFormField.text<LoginSchema>(
      field: LoginFields.email,
      builder: (context, state, controller) => TextField(
        controller: controller,
        decoration: InputDecoration(labelText: 'Email', errorText: state.errorText),
      ),
    ),
    // password …
    Builder(
      builder: (context) => FilledButton(
        onPressed: () => form.handleSubmit(context, onSignIn),
        child: const Text('Sign in'),
      ),
    ),
  ]),
)
```

The [Quickstart](docs/guides/quickstart) walks through the complete, runnable version.

## Concept map

| zod + react-hook-form | keyed_form |
|---|---|
| `z.object({...})` | `ks.object({...})` in a `@keyedSchema` library |
| `z.infer<typeof schema>` | The generated data class, such as `LoginSchema` |
| `register('email')` | `KeyedFormField(field: LoginFields.email)` |
| `'items.0.name'` path strings | Generated `FieldRef`s; list rows addressed by a stable `clientId` |
| `zodResolver(schema)` | `resolver: LoginSchema.validateData` |
| `mode: 'onTouched'` | `mode: KeyedFormMode.onTouched` |
| `handleSubmit(onValid, onInvalid)` | `form.handleSubmit(context, onValid, onInvalid: …)` |
| `formState.isDirty`, `touchedFields` | `form.isDirty` and per-field state |
| `schema.safeParse(body)` on the server | `LoginSchema.parse(body)` returning a `KSParseResult` |
| `setError('email', …)` after a 422 | `form.setServerErrorPaths({...})` |
| `useFieldArray` | `KeyedFieldList` plus the list operations on the controller |
| `z.discriminatedUnion` | `ks` discriminated unions with `VariantFieldRef` |

## What Dart changes

TypeScript can infer a type from a schema value. Dart cannot, so keyed_form generates the type instead. The generated `.kfg.dart` file is ordinary source: commit it, read it and step through it in a debugger. In return, a field reference is a plain getter that carries the field's value type: a typo or a renamed field is a compile error, and writing an `int` into a `String` field does not type-check.

## Built for the forms that hurt

A login form is easy in any library. keyed_form is designed around what goes wrong in large ones:

- **Dynamic lists with stable identity.** Rows are keyed by `clientId`, not by index, so reordering never swaps values or errors. See [Dynamic lists](docs/guides/dynamic-lists).
- **Discriminated unions.** One field switches the shape of a subtree, with typed references for each variant. See [Discriminated unions](docs/schema/unions).
- **Async validation that tells "invalid" apart from "could not check".** A failed availability check is not the same as a taken username. See [Async validation](docs/form-state/async-validation).
- **Submit and scroll to the first error,** with a recipe for rows a lazy list has not built yet. See [Submit and scroll to error](docs/flutter/scroll-to-first-error).
- **Text input that keeps the caret and the IME composing region stable** while the value round-trips through the controller. See [Text fields and bindings](docs/flutter/text-binding).
- **Rebuilds scoped to one field.** An edit rebuilds the widgets that read that field, not the whole form. See [Selective rebuilds](docs/flutter/reactivity) and the [Benchmarks](docs/guides/benchmarks).

## Same rules on the server

In Next.js, a server action calls `schema.safeParse(formData)` with the same zod schema the form uses. keyed_form does the same with a generated `parse`:

```dart
switch (LoginSchema.parse(jsonDecode(body))) {
  case KSParseSuccess(:final value):
    return signIn(value.email, value.password);
  case KSParseFailure(:final errors):
    return Response(422, body: jsonEncode(errors.toPathMap()));
}
```

A wrongly typed field is a field error, never a crash. The errors use the form's own keys, so the client puts them back with `form.setServerErrorPaths(...)`. Put the schema in a pure-Dart package and both sides share one set of rules. See [Parsing untrusted input](docs/schema/parsing).

## Not tied to Flutter

The schema, the generated models and the controller are pure Dart. The live demos on this site are `KeyedFormController` running in [Jaspr](https://jaspr.site) in your browser, with no Flutter involved. The same form logic can be unit-tested with `dart test`, without pumping a widget. See [How it works](docs/guides/how-it-works) and [Testing](docs/guides/testing).

## How it compares

Each of these libraries is a solid choice for the problem it targets:

| | Where state lives | How a field is addressed | Schema-first | Runs without Flutter |
|---|---|---|---|---|
| `flutter_form_builder` | Widget `State` under `FormBuilder` | `name: 'email'` string | No: validators attached per widget | No |
| `reactive_forms` | `FormGroup` / `FormControl` objects | `formControlName: 'email'` string; typed via `reactive_forms_generator` | No: the model and the controls are separate | No |
| `formz` | Your own state object (often a bloc) | One `FormzInput` class per field | No: rules live in each input class | Yes, model only |
| `keyed_form` | `KeyedFormController` over an immutable draft | Generated, typed `FieldRef` | Yes, and the same schema parses request bodies on a server | Yes: schema and controller |

## When it is not the right fit

- **A small, one-off form.** Flutter's built-in `Form` and `TextFormField` are enough.
- **You want ready-made field widgets.** keyed_form is headless. `flutter_form_builder` ships a catalog of inputs.
- **You cannot add a build step.** Typed models and field references come from `build_runner`. Hand-written references work, but they are verbose.
- **You need a frozen API today.** The packages are still 0.x.

Ready to try it? Start with [Installation](docs/guides/installation), then the [Quickstart](docs/guides/quickstart).
