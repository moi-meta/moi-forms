# moi-forms

Validate fields, track edits and route submission errors in immutable forms.

Requires moi 0.34.0 or later in 0.x. Supports Windows x64, Android ARM64 and Android x86_64. Uses public moi libraries with no native plugins, permissions or external dependencies.

```sh
moi add moi-forms@0.1.0
```

```scheme
(import (prefix (moi-forms) form/))
(form/validate title (form/required "Enter a title") (form/max-length 180 "Title too long"))
```

Rules are functions returning an error value or `#f`. `validate` stops at the first issue. `required` rejects whitespace, `max-length` counts Scheme characters, `optional` skips blanks, and `satisfies` accepts a predicate and a message. Use `trim` explicitly when surrounding whitespace is insignificant.

Pass `errors` a list of `(list field-key value rule ...)` to get an ordered association list of issues. `(submit fields valid invalid)` calls the zero-argument success procedure or passes that list to the failure procedure. `(dirty? original current)` compares immutable snapshots. Keep the values, touched flags and chosen error presentation in your model.

## Development

Run the host checks with `scheme --libdirs "src;../moi/scheme" --script tests/check.ss` from this repository beside a moi checkout. On Unix use a colon between directories. Build a deterministic archive with `moi publish . --output out`. The [MIT license](LICENSE) covers this package.
