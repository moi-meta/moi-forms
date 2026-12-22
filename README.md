# moi-forms

**0.6.0** for moi 2.0.0-beta.1 · [API reference](https://moi-meta.github.io/moi/v2.0.0-beta.1/#moi-forms@0.6.0) · [Registry](https://moi-meta.github.io/moi-registry/?package=moi-forms@0.6.0) · [For moi 1.1](https://github.com/moi-meta/moi-forms/tree/v0.5.0)

Validate fields, track edits and route submission errors in immutable forms.

This Scheme package uses public moi libraries. It adds no native plugin or permissions.

**Targets** Windows x64, Linux x64, macOS ARM64 and x64, Android ARM64 and x86-64

The [editor metadata](moi-editor.json) ships with this version. Run `moi deps .` in your project to load it in VS Code and Zed.

## Use in a project

Run from the directory containing `moi.json`.

```sh
moi add moi-forms@0.6.0
```

Use `forms/validate-fields` to give each input a key, a value and at least one rule. The macro evaluates expressions once from left to right and calls `forms/errors`. Keys are literal identifiers and must be unique. Each failing field contributes its first error, in declaration order.

```scheme
(import moi-forms:forms)

(defn issues [name code]
  (forms/validate-fields
    [name name (forms/required "Enter your name")]
    [code code (forms/max-length 6 "Use six characters or fewer")]))
```

```scheme
(import
  moi-forms:forms
  (open moi/test))

(defn title-error [title]
  (forms/validate title
    (forms/required "Enter a title")
    (forms/max-length 180 "Title too long")))

(test "Validate a title"
  (expect (title-error "  ") => "Enter a title")
  (expect (title-error "Buy milk") => #f))
```

Rules are functions returning an error value or `#f`. `validate` stops at the first issue. `required` rejects whitespace, `max-length` counts Scheme characters, `optional` skips blanks, and `satisfies` accepts a predicate and a message. Use `trim` explicitly when surrounding whitespace is insignificant.

Pass `errors` a list of `(list field-key value rule ...)` to get an ordered association list of issues. `(submit fields valid invalid)` calls the zero-argument success procedure or passes that list to the failure procedure. `(dirty? original current)` compares immutable snapshots. Keep the values, touched flags and chosen error presentation in your model.

See [Daybreak](https://github.com/moi-meta/moi/tree/main/examples/daybreak) for a working example.

## Development

For the host checks, use [moi 2.0.0-beta.1](https://github.com/moi-meta/moi/blob/v2.0.0-beta.1/docs/testing.md#testing-an-app). Run `scheme --libdirs "src;../moi/scheme" --script tests/check.ss` from this repository beside a moi checkout. On Unix use a colon between directories. Build a deterministic archive with `moi publish . --output out`. The [MIT license](LICENSE) covers this package.

## Public API

Select a call for its parameters, return value, examples and source. For local help use `moi api list moi-forms`.

### `moi-forms`

`(import moi-forms:forms)`

| Call | Purpose |
| --- | --- |
| [`(forms/dirty? original current)`](https://moi-meta.github.io/moi/v2.0.0-beta.1/#moi-forms@0.6.0/dirty%3F) | Compare the initial and current data with equal?. |
| [`(forms/errors fields)`](https://moi-meta.github.io/moi/v2.0.0-beta.1/#moi-forms@0.6.0/errors) | Check a list of (key value rule ...) field descriptions. |
| [`(forms/max-length limit message)`](https://moi-meta.github.io/moi/v2.0.0-beta.1/#moi-forms@0.6.0/max-length) | Limit a string to a nonnegative number of characters. |
| [`(forms/optional rule)`](https://moi-meta.github.io/moi/v2.0.0-beta.1/#moi-forms@0.6.0/optional) | Skip a rule for blank strings. |
| [`(forms/required message)`](https://moi-meta.github.io/moi/v2.0.0-beta.1/#moi-forms@0.6.0/required) | Reject empty and whitespace-only strings with a message. |
| [`(forms/satisfies predicate message)`](https://moi-meta.github.io/moi/v2.0.0-beta.1/#moi-forms@0.6.0/satisfies) | Apply a predicate and report a message on failure. |
| [`(forms/submit fields valid invalid)`](https://moi-meta.github.io/moi/v2.0.0-beta.1/#moi-forms@0.6.0/submit) | Validate the fields, then call valid with no arguments or invalid with the errors. |
| [`(forms/trim text)`](https://moi-meta.github.io/moi/v2.0.0-beta.1/#moi-forms@0.6.0/trim) | Remove surrounding whitespace. |
| [`(forms/validate value rules ...)`](https://moi-meta.github.io/moi/v2.0.0-beta.1/#moi-forms@0.6.0/validate) | Apply rules in order to a value. |
| [`(forms/validate-fields [key value rule ...] fields ...)`](https://moi-meta.github.io/moi/v2.0.0-beta.1/#moi-forms@0.6.0/validate-fields) | Check one or more fields in declaration order. Each identifier becomes a unique symbolic key. Each value and rule expression runs once. |
