# moi-forms

Use [moi-forms 0.4.0](https://github.com/moi-meta/moi-forms/tree/v0.4.0) with [moi 0.85](https://github.com/moi-meta/moi/blob/v0.85.0/docs/sdk-upgrades.md). The catalog also admits 1.0.0-rc.1, 1.0.0-rc.2 and stable 1.0.x. For an older SDK, keep [0.3.0](https://github.com/moi-meta/moi-forms/tree/v0.3.0) and its original pins.

Validate fields, track edits and route submission errors in immutable forms.

This Scheme package uses public moi libraries. It adds no native plugin or permissions.

**Targets** Windows x64, Linux x64, macOS ARM64 and x64, Android ARM64 and x86-64

The [editor metadata](moi-editor.json) ships with this version. Run `moi deps .` in your project to load it in VS Code and Zed. For an older SDK, keep the [previous release](https://github.com/moi-meta/moi-forms/releases/tag/v0.2.0).

## Use in a project

Run from the directory containing `moi.json`.

```sh
moi add moi-forms@0.4.0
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

For the host checks, use [moi 0.61.0 or later](https://github.com/moi-meta/moi/blob/main/docs/testing.md#testing-an-app). Run `scheme --libdirs "src;../moi/scheme" --script tests/check.ss` from this repository beside a moi checkout. On Unix use a colon between directories. Build a deterministic archive with `moi publish . --output out`. The [MIT license](LICENSE) covers this package.
